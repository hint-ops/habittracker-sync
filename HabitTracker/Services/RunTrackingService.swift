import Foundation
import CoreLocation
import CoreMotion
import Combine
import SwiftUI
import HealthKit

/// ランニング中の位置情報・ペース・距離・スプリットをリアルタイム計測
@MainActor
final class RunTrackingService: NSObject, ObservableObject {

    // MARK: - Published
    enum State { case idle, running, paused, finished }
    @Published var state: State = .idle
    @Published var activityType: RunActivityType = .running

    @Published var startDate: Date?
    @Published var elapsedTime: TimeInterval = 0
    @Published var totalDistance: Double = 0          // meters
    @Published var currentSpeed: Double = 0           // m/s (from latest locations, smoothed)
    @Published var currentPaceSecPerKm: Double = 0    // sec/km
    @Published var avgPaceSecPerKm: Double = 0        // sec/km
    @Published var elevationGain: Double = 0
    @Published var elevationLoss: Double = 0
    @Published var estimatedCalories: Double = 0
    @Published var steps: Int = 0
    @Published var cadenceStepsPerMinute: Double = 0
    @Published var heartRate: Double = 0
    @Published var splits: [RunSplit] = []
    @Published var route: [RouteCoordinate] = []
    @Published var latestLocation: CLLocation?
    @Published var gpsSignalStrength: GPSSignal = .unknown
    @Published var isAutoPaused: Bool = false

    enum GPSSignal { case unknown, poor, fair, good
        var color: Color { switch self { case .unknown: return .gray; case .poor: return .red; case .fair: return .yellow; case .good: return .green } }
        var label: String { switch self { case .unknown: return "待機中"; case .poor: return "弱い"; case .fair: return "普通"; case .good: return "良好" } }
    }

    // MARK: - Private
    private let locationManager = CLLocationManager()
    private let pedometer = CMPedometer()
    private let altimeter = CMAltimeter()
    private var timer: Timer?
    private var pauseStart: Date?
    private var totalPausedInterval: TimeInterval = 0

    /// cumulative distance at start of current split
    private var currentSplitStartDistance: Double = 0
    private var currentSplitStartTime: TimeInterval = 0
    private var currentSplitElevationStart: Double = 0
    private var currentSplitHeartRates: [Double] = []
    private var allHeartRates: [Double] = []

    /// Last good location used for distance calculation
    private var lastLocation: CLLocation?
    /// Weight in kg (default 60) — used for MET calorie estimation
    private var userWeightKg: Double = 60

    /// Target distance per split (meters)
    private let splitDistance: Double = 1000

    // Auto-pause thresholds
    private let autoPauseSpeedThreshold: Double = 0.4 // m/s
    private var belowThresholdSince: Date?

    /// UIBackgroundModes に "location" が含まれているか
    static let backgroundLocationEnabled: Bool = {
        guard let modes = Bundle.main.object(forInfoDictionaryKey: "UIBackgroundModes") as? [String] else { return false }
        return modes.contains("location")
    }()

    // HealthKit observers
    private let healthStore = HKHealthStore()
    private var hrQuery: HKAnchoredObjectQuery?

    // Gait Analyzer (vertical accelerometer peak-based analysis)
    let gaitAnalyzer = GaitAnalyzer()

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        locationManager.activityType = .fitness
        locationManager.distanceFilter = 3.0
        locationManager.pausesLocationUpdatesAutomatically = false
        if #available(iOS 14.0, *) {
            // iOS default
        }
    }

    // MARK: - Permissions

    func requestPermissions() {
        // Location
        locationManager.requestWhenInUseAuthorization()
        // Motion (will prompt on first pedometer query)
        // HealthKit is requested via HealthKitManager
    }

    var locationAuthStatus: CLAuthorizationStatus {
        locationManager.authorizationStatus
    }

    // MARK: - Session Control

    func start(activityType: RunActivityType = .running, userWeightKg: Double = 60) {
        reset()
        self.activityType = activityType
        self.userWeightKg = userWeightKg
        startDate = Date()
        state = .running
        currentSplitStartTime = 0
        currentSplitStartDistance = 0

        // Only enable background updates if UIBackgroundModes includes "location"
        // Personal team / missing capability would otherwise crash with NSInternalInconsistencyException
        if Self.backgroundLocationEnabled {
            let auth = locationManager.authorizationStatus
            if auth == .authorizedAlways || auth == .authorizedWhenInUse {
                locationManager.allowsBackgroundLocationUpdates = true
                locationManager.showsBackgroundLocationIndicator = true
            }
        }
        locationManager.startUpdatingLocation()

        startPedometer()
        startAltimeter()
        startHeartRateStreaming()
        gaitAnalyzer.start()
        startTimer()
    }

    func pause() {
        guard state == .running else { return }
        state = .paused
        pauseStart = Date()
        locationManager.stopUpdatingLocation()
    }

    func resume() {
        guard state == .paused else { return }
        if let ps = pauseStart {
            totalPausedInterval += Date().timeIntervalSince(ps)
        }
        pauseStart = nil
        state = .running
        locationManager.startUpdatingLocation()
    }

    /// 完了 → RunSession を返す（保存は呼び出し側）
    func finish() -> RunSession {
        if state == .paused, let ps = pauseStart {
            totalPausedInterval += Date().timeIntervalSince(ps)
            pauseStart = nil
        }
        state = .finished
        timer?.invalidate(); timer = nil
        locationManager.stopUpdatingLocation()
        locationManager.allowsBackgroundLocationUpdates = false
        pedometer.stopUpdates()
        altimeter.stopRelativeAltitudeUpdates()
        stopHeartRateStreaming()
        gaitAnalyzer.stop()

        // Finalize last partial split
        if totalDistance > currentSplitStartDistance + 50 {
            let partialSplit = RunSplit(
                index: splits.count + 1,
                distance: totalDistance - currentSplitStartDistance,
                duration: elapsedTime - currentSplitStartTime,
                avgHeartRate: currentSplitHeartRates.isEmpty ? nil : currentSplitHeartRates.reduce(0, +) / Double(currentSplitHeartRates.count),
                elevationGain: max(0, elevationGain - currentSplitElevationStart)
            )
            splits.append(partialSplit)
        }

        let session = RunSession(
            startDate: startDate ?? Date(),
            endDate: Date(),
            duration: elapsedTime,
            totalDistance: totalDistance,
            elevationGain: elevationGain,
            elevationLoss: elevationLoss,
            calories: estimatedCalories,
            avgHeartRate: allHeartRates.isEmpty ? 0 : allHeartRates.reduce(0, +) / Double(allHeartRates.count),
            maxHeartRate: allHeartRates.max() ?? 0,
            steps: steps,
            activityTypeRaw: activityType.rawValue
        )
        session.setRoute(route)
        session.setSplits(splits)
        // Persist gait analytics summary
        session.leftAvgImpactG = gaitAnalyzer.leftAvgImpactG
        session.rightAvgImpactG = gaitAnalyzer.rightAvgImpactG
        session.gaitAsymmetryIndex = gaitAnalyzer.asymmetryIndex
        return session
    }

    func cancel() {
        state = .finished
        timer?.invalidate(); timer = nil
        locationManager.stopUpdatingLocation()
        locationManager.allowsBackgroundLocationUpdates = false
        pedometer.stopUpdates()
        altimeter.stopRelativeAltitudeUpdates()
        stopHeartRateStreaming()
        gaitAnalyzer.stop()
        reset()
    }

    private func reset() {
        state = .idle
        elapsedTime = 0
        totalDistance = 0
        currentSpeed = 0
        currentPaceSecPerKm = 0
        avgPaceSecPerKm = 0
        elevationGain = 0
        elevationLoss = 0
        estimatedCalories = 0
        steps = 0
        cadenceStepsPerMinute = 0
        heartRate = 0
        splits = []
        route = []
        lastLocation = nil
        startDate = nil
        pauseStart = nil
        totalPausedInterval = 0
        currentSplitStartDistance = 0
        currentSplitStartTime = 0
        currentSplitElevationStart = 0
        currentSplitHeartRates = []
        allHeartRates = []
        isAutoPaused = false
        gpsSignalStrength = .unknown
    }

    // MARK: - Timer

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    private func tick() {
        guard let start = startDate else { return }
        if state == .running {
            elapsedTime = Date().timeIntervalSince(start) - totalPausedInterval
            updateCalories()
            updateAveragePace()
        }
    }

    private func updateAveragePace() {
        if totalDistance > 0 {
            avgPaceSecPerKm = elapsedTime / (totalDistance / 1000.0)
        }
    }

    private func updateCalories() {
        // kcal = MET × weight(kg) × hours
        let hours = elapsedTime / 3600.0
        estimatedCalories = activityType.met * userWeightKg * hours
    }

    // MARK: - Pedometer / Altimeter

    private func startPedometer() {
        guard CMPedometer.isStepCountingAvailable(), let start = startDate else { return }
        // Check motion authorization (iOS 11+). If denied/restricted, skip.
        if #available(iOS 11.0, *) {
            let status = CMPedometer.authorizationStatus()
            if status == .denied || status == .restricted { return }
        }
        pedometer.startUpdates(from: start) { [weak self] data, error in
            if let error = error {
                print("[RunTracking] Pedometer error: \(error.localizedDescription)")
                return
            }
            guard let data else { return }
            Task { @MainActor in
                self?.steps = data.numberOfSteps.intValue
                if let cadence = data.currentCadence?.doubleValue {
                    self?.cadenceStepsPerMinute = cadence * 60.0
                }
            }
        }
    }

    private func startAltimeter() {
        guard CMAltimeter.isRelativeAltitudeAvailable() else { return }
        if #available(iOS 11.0, *) {
            let status = CMAltimeter.authorizationStatus()
            if status == .denied || status == .restricted { return }
        }
        altimeter.startRelativeAltitudeUpdates(to: .main) { _, error in
            if let error = error {
                print("[RunTracking] Altimeter error: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Heart Rate (from Apple Watch via HealthKit)

    private func startHeartRateStreaming() {
        guard HKHealthStore.isHealthDataAvailable(),
              let hrType = HKQuantityType.quantityType(forIdentifier: .heartRate) else { return }
        // Only execute if user has granted or denied (i.e. has decided). If .notDetermined, skip
        // to avoid any chance of silent crash on first launch before auth sheet resolves.
        let status = healthStore.authorizationStatus(for: hrType)
        guard status != .notDetermined else { return }
        let predicate = HKQuery.predicateForSamples(withStart: Date(), end: nil, options: .strictStartDate)
        let query = HKAnchoredObjectQuery(type: hrType, predicate: predicate, anchor: nil, limit: HKObjectQueryNoLimit) { _, _, _, _, _ in }
        query.updateHandler = { [weak self] _, samples, _, _, _ in
            guard let samples = samples as? [HKQuantitySample], !samples.isEmpty else { return }
            let unit = HKUnit.count().unitDivided(by: .minute())
            let values = samples.map { $0.quantity.doubleValue(for: unit) }
            Task { @MainActor in
                guard let self else { return }
                if let latest = values.last { self.heartRate = latest }
                self.allHeartRates.append(contentsOf: values)
                self.currentSplitHeartRates.append(contentsOf: values)
            }
        }
        healthStore.execute(query)
        hrQuery = query
    }

    private func stopHeartRateStreaming() {
        if let q = hrQuery { healthStore.stop(q); hrQuery = nil }
    }

    // MARK: - Location Processing

    fileprivate func process(location: CLLocation) {
        guard state == .running else { return }

        // GPS signal quality
        if location.horizontalAccuracy < 0 {
            gpsSignalStrength = .poor
        } else if location.horizontalAccuracy <= 10 {
            gpsSignalStrength = .good
        } else if location.horizontalAccuracy <= 30 {
            gpsSignalStrength = .fair
        } else {
            gpsSignalStrength = .poor
        }

        // Filter junk
        guard location.horizontalAccuracy > 0 && location.horizontalAccuracy <= 50 else {
            // ignore poor fixes
            return
        }
        // Ignore stale locations
        if abs(location.timestamp.timeIntervalSinceNow) > 10 { return }

        latestLocation = location
        currentSpeed = max(0, location.speed)

        if currentSpeed > 0 {
            currentPaceSecPerKm = 1000.0 / currentSpeed
        }

        // Auto-pause logic (if speed stays near 0 for >5s)
        if currentSpeed < autoPauseSpeedThreshold {
            if belowThresholdSince == nil { belowThresholdSince = Date() }
            if let t = belowThresholdSince, Date().timeIntervalSince(t) > 5 {
                isAutoPaused = true
            }
        } else {
            belowThresholdSince = nil
            isAutoPaused = false
        }

        // Distance
        if let last = lastLocation {
            let delta = location.distance(from: last)
            // Filter tiny noise — ignore jumps less than 1 m (stationary noise)
            if delta >= 1.0 && delta < 200.0 { // unlikely to move 200m in sub-second normally
                totalDistance += delta

                // Elevation gain/loss
                let elevDelta = location.altitude - last.altitude
                if elevDelta > 0.3 { elevationGain += elevDelta }
                else if elevDelta < -0.3 { elevationLoss += -elevDelta }

                checkSplitCompletion()
            }
        }
        lastLocation = location

        // Append to route
        let rc = RouteCoordinate(
            lat: location.coordinate.latitude,
            lon: location.coordinate.longitude,
            alt: location.altitude,
            t: elapsedTime,
            speed: location.speed,
            acc: location.horizontalAccuracy
        )
        route.append(rc)
    }

    private func checkSplitCompletion() {
        let covered = totalDistance - currentSplitStartDistance
        if covered >= splitDistance {
            let split = RunSplit(
                index: splits.count + 1,
                distance: covered,
                duration: elapsedTime - currentSplitStartTime,
                avgHeartRate: currentSplitHeartRates.isEmpty ? nil : currentSplitHeartRates.reduce(0, +) / Double(currentSplitHeartRates.count),
                elevationGain: max(0, elevationGain - currentSplitElevationStart)
            )
            splits.append(split)
            currentSplitStartDistance = totalDistance
            currentSplitStartTime = elapsedTime
            currentSplitElevationStart = elevationGain
            currentSplitHeartRates = []

            // Haptic feedback on split
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
    }
}

// MARK: - CLLocationManagerDelegate
extension RunTrackingService: CLLocationManagerDelegate {
    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let locs = locations
        Task { @MainActor in
            for loc in locs { self.process(location: loc) }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("[RunTracking] Location error: \(error.localizedDescription)")
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            if status == .authorizedAlways || status == .authorizedWhenInUse {
                // nothing further; start() will toggle updates
            }
        }
    }
}
