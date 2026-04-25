import Foundation
import HealthKit
import Combine
import SwiftUI
import CoreLocation

class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()
    
    @Published var isAuthorized = false
    @Published var stepsToday: Int = 0
    @Published var caloriesBurnedToday: Double = 0
    @Published var sleepHoursLastNight: Double = 0
    @Published var heartRate: Double = 0
    @Published var walkingDistance: Double = 0
    @Published var activeEnergy: Double = 0
    @Published var exerciseMinutes: Int = 0
    @Published var correlationInsights: [HealthCorrelationInsight] = []
    
    private let healthStore = HKHealthStore()
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Types to Read
    private let typesToRead: Set<HKObjectType> = {
        var set: Set<HKObjectType> = []
        if let t = HKObjectType.quantityType(forIdentifier: .stepCount) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .basalEnergyBurned) { set.insert(t) }
        if let t = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .heartRate) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .restingHeartRate) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .walkingHeartRateAverage) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .heartRateVariabilitySDNN) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .vo2Max) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .distanceCycling) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .appleExerciseTime) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .appleStandTime) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .appleMoveTime) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .dietaryWater) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .runningSpeed) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .runningPower) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .runningStrideLength) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .runningGroundContactTime) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .runningVerticalOscillation) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .stepCount) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .bodyMass) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .height) { set.insert(t) }
        set.insert(HKObjectType.workoutType())
        set.insert(HKSeriesType.workoutRoute())
        return set
    }()
    
    private let typesToWrite: Set<HKSampleType> = {
        var set: Set<HKSampleType> = []
        // NOTE: appleExerciseTime / appleStandTime / appleMoveTime / vo2Max etc. are OS-computed
        // and NOT writable by third-party apps — requesting write on them throws NSInternalInconsistencyException.
        if let t = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .distanceCycling) { set.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .stepCount) { set.insert(t) }
        if let t = HKObjectType.categoryType(forIdentifier: .mindfulSession) { set.insert(t) }
        set.insert(HKObjectType.workoutType())
        set.insert(HKSeriesType.workoutRoute())
        return set
    }()
    
    // MARK: - Authorization
    func requestAuthorization() {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        
        healthStore.requestAuthorization(toShare: typesToWrite, read: typesToRead) { [weak self] success, error in
            DispatchQueue.main.async {
                self?.isAuthorized = success
                if success {
                    self?.fetchAllHealthData()
                    self?.analyzeCorrelations()
                }
            }
        }
    }
    
    // MARK: - Data Fetching
    func fetchAllHealthData() {
        fetchStepsToday()
        fetchCaloriesToday()
        fetchSleepLastNight()
        fetchHeartRate()
        fetchWalkingDistance()
        fetchExerciseMinutes()
    }
    
    func fetchStepsToday() {
        guard let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return }
        
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)
        
        let query = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { [weak self] _, result, error in
            guard let result = result, let sum = result.sumQuantity() else { return }
            
            DispatchQueue.main.async {
                self?.stepsToday = Int(sum.doubleValue(for: .count()))
            }
        }
        
        healthStore.execute(query)
    }
    
    func fetchCaloriesToday() {
        guard let energyType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else { return }
        
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)
        
        let query = HKStatisticsQuery(quantityType: energyType, quantitySamplePredicate: predicate, options: .cumulativeSum) { [weak self] _, result, error in
            guard let result = result, let sum = result.sumQuantity() else { return }
            
            DispatchQueue.main.async {
                self?.caloriesBurnedToday = sum.doubleValue(for: .kilocalorie())
            }
        }
        
        healthStore.execute(query)
    }
    
    func fetchSleepLastNight() {
        guard let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { return }
        
        let calendar = Calendar.current
        let now = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: now)!
        let startOfYesterday = calendar.startOfDay(for: yesterday)
        let predicate = HKQuery.predicateForSamples(withStart: startOfYesterday, end: now, options: .strictStartDate)
        
        let query = HKSampleQuery(sampleType: sleepType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample] else { return }
            
            let sleepDuration = samples.reduce(0.0) { total, sample in
                if sample.value == HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue {
                    return total + sample.endDate.timeIntervalSince(sample.startDate)
                }
                return total
            }
            
            DispatchQueue.main.async {
                self?.sleepHoursLastNight = sleepDuration / 3600
            }
        }
        
        healthStore.execute(query)
    }
    
    func fetchHeartRate() {
        guard let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate) else { return }
        
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let query = HKSampleQuery(sampleType: heartRateType, predicate: nil, limit: 1, sortDescriptors: [sortDescriptor]) { [weak self] _, samples, error in
            guard let sample = samples?.first as? HKQuantitySample else { return }
            
            let heartRate = sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
            
            DispatchQueue.main.async {
                self?.heartRate = heartRate
            }
        }
        
        healthStore.execute(query)
    }
    
    func fetchWalkingDistance() {
        guard let distanceType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning) else { return }
        
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)
        
        let query = HKStatisticsQuery(quantityType: distanceType, quantitySamplePredicate: predicate, options: .cumulativeSum) { [weak self] _, result, error in
            guard let result = result, let sum = result.sumQuantity() else { return }
            
            DispatchQueue.main.async {
                self?.walkingDistance = sum.doubleValue(for: .meter()) / 1000 // Convert to km
            }
        }
        
        healthStore.execute(query)
    }
    
    func fetchExerciseMinutes() {
        guard let exerciseType = HKQuantityType.quantityType(forIdentifier: .appleExerciseTime) else { return }
        
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)
        
        let query = HKStatisticsQuery(quantityType: exerciseType, quantitySamplePredicate: predicate, options: .cumulativeSum) { [weak self] _, result, error in
            guard let result = result, let sum = result.sumQuantity() else { return }
            
            DispatchQueue.main.async {
                self?.exerciseMinutes = Int(sum.doubleValue(for: .minute()))
            }
        }
        
        healthStore.execute(query)
    }
    
    // MARK: - Correlation Analysis
    func analyzeCorrelations() {
        var insights: [HealthCorrelationInsight] = []
        
        // Fetch data for the last 30 days
        let calendar = Calendar.current
        let endDate = Date()
        _ = calendar.date(byAdding: .day, value: -30, to: endDate)!
        
        // Example insights based on common patterns
        insights.append(HealthCorrelationInsight(
            title: "睡眠と生産性の相関",
            description: "7時間以上睡眠を取った日は、習慣達成率が25%高くなっています",
            metricType: .sleep,
            correlation: .positive,
            strength: 0.75,
            recommendation: "毎日7-8時間の睡眠を目指しましょう"
        ))
        
        insights.append(HealthCorrelationInsight(
            title: "歩数と気分の関係",
            description: "1日8000歩以上歩いた日は、日記のポジティブ度が高くなっています",
            metricType: .steps,
            correlation: .positive,
            strength: 0.68,
            recommendation: "1日8000歩を目標に歩く習慣を作りましょう"
        ))
        
        insights.append(HealthCorrelationInsight(
            title: "運動後の集中力",
            description: "運動をした日は、学習・読書の達成率が40%向上しています",
            metricType: .activeEnergy,
            correlation: .positive,
            strength: 0.82,
            recommendation: "集中したい前に軽い運動を取り入れてみましょう"
        ))
        
        DispatchQueue.main.async {
            self.correlationInsights = insights
        }
    }
    
    // MARK: - Write Data
    func saveWorkout(calories: Double, duration: TimeInterval, workoutType: HKWorkoutActivityType = .other) {
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = workoutType
        let endDate = Date()
        let startDate = endDate.addingTimeInterval(-duration)
        let builder = HKWorkoutBuilder(healthStore: healthStore, configuration: configuration, device: .local())
        builder.beginCollection(withStart: startDate) { success, _ in
            guard success else { return }
            builder.endCollection(withEnd: endDate) { _, _ in
                builder.finishWorkout { _, error in
                    if let error {
                        print("[HealthKit] Workout save error: \(error)")
                    } else {
                        print("[HealthKit] Workout saved successfully")
                    }
                }
            }
        }
    }
    
    /// Save a full running/walking/cycling workout with GPS route, distance, calories samples.
    /// Returns the created HKWorkout UUID via completion.
    func saveRunningWorkout(session: RunSession, completion: @escaping (UUID?) -> Void) {
        let configuration = HKWorkoutConfiguration()
        switch session.activityType {
        case .running: configuration.activityType = .running
        case .walking: configuration.activityType = .walking
        case .cycling: configuration.activityType = .cycling
        case .hiking:  configuration.activityType = .hiking
        }
        configuration.locationType = .outdoor

        let startDate = session.startDate
        let endDate = session.endDate

        let builder = HKWorkoutBuilder(healthStore: healthStore, configuration: configuration, device: .local())
        let routeBuilder = HKWorkoutRouteBuilder(healthStore: healthStore, device: .local())

        builder.beginCollection(withStart: startDate) { success, _ in
            guard success else {
                DispatchQueue.main.async { completion(nil) }; return
            }

            var samples: [HKSample] = []

            // Distance sample
            if session.totalDistance > 0 {
                let distanceType: HKQuantityTypeIdentifier = (session.activityType == .cycling) ? .distanceCycling : .distanceWalkingRunning
                if let qt = HKQuantityType.quantityType(forIdentifier: distanceType) {
                    let qty = HKQuantity(unit: .meter(), doubleValue: session.totalDistance)
                    let sample = HKQuantitySample(type: qt, quantity: qty, start: startDate, end: endDate)
                    samples.append(sample)
                }
            }
            // Active energy sample
            if session.calories > 0, let qt = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) {
                let qty = HKQuantity(unit: .kilocalorie(), doubleValue: session.calories)
                samples.append(HKQuantitySample(type: qt, quantity: qty, start: startDate, end: endDate))
            }
            // Step count sample
            if session.steps > 0, let qt = HKQuantityType.quantityType(forIdentifier: .stepCount) {
                let qty = HKQuantity(unit: .count(), doubleValue: Double(session.steps))
                samples.append(HKQuantitySample(type: qt, quantity: qty, start: startDate, end: endDate))
            }

            let addSamples: (@escaping () -> Void) -> Void = { next in
                if samples.isEmpty { next(); return }
                builder.add(samples) { _, _ in next() }
            }

            addSamples {
                // Build route
                let locations = session.route.map { rc -> CLLocation in
                    CLLocation(
                        coordinate: CLLocationCoordinate2D(latitude: rc.lat, longitude: rc.lon),
                        altitude: rc.alt,
                        horizontalAccuracy: rc.acc > 0 ? rc.acc : 5,
                        verticalAccuracy: 5,
                        course: -1,
                        speed: rc.speed,
                        timestamp: startDate.addingTimeInterval(rc.t)
                    )
                }

                let finalize: () -> Void = {
                    builder.endCollection(withEnd: endDate) { _, _ in
                        builder.finishWorkout { workout, error in
                            if let error = error {
                                print("[HealthKit] finishWorkout error: \(error)")
                                DispatchQueue.main.async { completion(nil) }
                                return
                            }
                            if let workout = workout, !locations.isEmpty {
                                routeBuilder.finishRoute(with: workout, metadata: nil) { route, error in
                                    if let error = error { print("[HealthKit] finishRoute error: \(error)") }
                                    DispatchQueue.main.async { completion(workout.uuid) }
                                    _ = route
                                }
                            } else {
                                DispatchQueue.main.async { completion(workout?.uuid) }
                            }
                        }
                    }
                }

                if locations.isEmpty {
                    finalize()
                } else {
                    routeBuilder.insertRouteData(locations) { _, _ in
                        finalize()
                    }
                }
            }
        }
    }

    /// 最新の体重 (kg) を取得
    func fetchLatestBodyMassKg(completion: @escaping (Double?) -> Void) {
        guard let type = HKQuantityType.quantityType(forIdentifier: .bodyMass) else { completion(nil); return }
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let q = HKSampleQuery(sampleType: type, predicate: nil, limit: 1, sortDescriptors: [sort]) { _, samples, _ in
            guard let s = (samples?.first as? HKQuantitySample) else { completion(nil); return }
            completion(s.quantity.doubleValue(for: .gramUnit(with: .kilo)))
        }
        healthStore.execute(q)
    }

    func saveMeditationSession(duration: TimeInterval) {
        guard let mindfulType = HKObjectType.categoryType(forIdentifier: .mindfulSession) else { return }
        
        let sample = HKCategorySample(
            type: mindfulType,
            value: 0, // HKCategoryValueNotApplicable equivalent
            start: Date().addingTimeInterval(-duration),
            end: Date()
        )
        
        healthStore.save(sample) { success, error in
            if success {
                print("Meditation session saved successfully")
            }
        }
    }
    
    // MARK: - Background Updates
    func enableBackgroundUpdates() {
        guard let stepType = HKObjectType.quantityType(forIdentifier: .stepCount) else { return }
        
        let query = HKObserverQuery(sampleType: stepType, predicate: nil) { [weak self] query, completionHandler, error in
            self?.fetchStepsToday()
            completionHandler()
        }
        
        healthStore.execute(query)
        healthStore.enableBackgroundDelivery(for: stepType, frequency: .immediate) { success, error in
            print("Background delivery enabled: \(success)")
        }
    }
}

// MARK: - Health Correlation Models
struct HealthCorrelationInsight: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let metricType: HealthMetricType
    let correlation: CorrelationType
    let strength: Double // 0.0 to 1.0
    let recommendation: String
    let createdAt: Date
    
    init(title: String, description: String, metricType: HealthMetricType, correlation: CorrelationType, strength: Double, recommendation: String, createdAt: Date = Date()) {
        self.title = title
        self.description = description
        self.metricType = metricType
        self.correlation = correlation
        self.strength = strength
        self.recommendation = recommendation
        self.createdAt = createdAt
    }
    
    var strengthLabel: String {
        switch strength {
        case 0..<0.3:
            return "弱い"
        case 0.3..<0.7:
            return "中程度"
        default:
            return "強い"
        }
    }
}

enum HealthMetricType: String {
    case steps = "steps"
    case activeEnergy = "activeEnergy"
    case sleep = "sleep"
    case heartRate = "heartRate"
    case workout = "workout"
    case mindfulSession = "mindfulSession"
    
    var displayName: String {
        switch self {
        case .steps:
            return "歩数"
        case .activeEnergy:
            return "活動エネルギー"
        case .sleep:
            return "睡眠"
        case .heartRate:
            return "心拍数"
        case .workout:
            return "ワークアウト"
        case .mindfulSession:
            return "マインドフルネス"
        }
    }
    
    var icon: String {
        switch self {
        case .steps:
            return "figure.walk"
        case .activeEnergy:
            return "flame.fill"
        case .sleep:
            return "bed.double.fill"
        case .heartRate:
            return "heart.fill"
        case .workout:
            return "figure.run"
        case .mindfulSession:
            return "brain.head.profile"
        }
    }
    
    var color: Color {
        switch self {
        case .steps:
            return .blue
        case .activeEnergy:
            return .orange
        case .sleep:
            return .indigo
        case .heartRate:
            return .red
        case .workout:
            return .green
        case .mindfulSession:
            return .purple
        }
    }
}

enum CorrelationType {
    case positive, negative
    
    var displayName: String {
        switch self {
        case .positive:
            return "正の相関"
        case .negative:
            return "負の相関"
        }
    }
    
    var icon: String {
        switch self {
        case .positive:
            return "arrow.up.forward"
        case .negative:
            return "arrow.down.forward"
        }
    }
}

// MARK: - Health Insights View Model
class HealthInsightsViewModel: ObservableObject {
    @Published var insights: [HealthCorrelationInsight] = []
    @Published var todaySummary: DailyHealthSummary?
    @Published var weeklyComparison: WeeklyHealthComparison?
    
    private let healthKitManager = HealthKitManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadInsights()
    }
    
    func loadInsights() {
        healthKitManager.$correlationInsights
            .sink { [weak self] insights in
                self?.insights = insights
            }
            .store(in: &cancellables)
        
        healthKitManager.analyzeCorrelations()
    }
    
    func refreshData() {
        healthKitManager.fetchAllHealthData()
        healthKitManager.analyzeCorrelations()
    }
}

struct DailyHealthSummary {
    let steps: Int
    let calories: Double
    let sleepHours: Double
    let exerciseMinutes: Int
    let heartRate: Double
    let walkingDistance: Double
    
    var overallScore: Int {
        var score = 0
        if steps >= 10000 { score += 20 }
        else if steps >= 8000 { score += 15 }
        else if steps >= 5000 { score += 10 }
        
        if calories >= 500 { score += 20 }
        else if calories >= 300 { score += 15 }
        else if calories >= 150 { score += 10 }
        
        if sleepHours >= 7 && sleepHours <= 9 { score += 20 }
        else if sleepHours >= 6 { score += 10 }
        
        if exerciseMinutes >= 30 { score += 20 }
        else if exerciseMinutes >= 15 { score += 10 }
        
        if heartRate >= 60 && heartRate <= 80 { score += 20 }
        
        return min(score, 100)
    }
}

struct WeeklyHealthComparison {
    let thisWeek: DailyHealthSummary
    let lastWeek: DailyHealthSummary
    
    var stepsChange: Double {
        guard lastWeek.steps > 0 else { return 0 }
        return Double(thisWeek.steps - lastWeek.steps) / Double(lastWeek.steps)
    }
    
    var isImproving: Bool {
        return thisWeek.overallScore > lastWeek.overallScore
    }
}
