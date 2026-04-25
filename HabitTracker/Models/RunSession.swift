import Foundation
import SwiftData
import CoreLocation
import SwiftUI

// MARK: - Route Coordinate (Codable)
struct RouteCoordinate: Codable, Hashable {
    let lat: Double
    let lon: Double
    let alt: Double
    /// Seconds since session start
    let t: Double
    /// m/s
    let speed: Double
    /// Horizontal accuracy (m)
    let acc: Double

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }
}

// MARK: - Split (per km / per mile)
struct RunSplit: Codable, Hashable, Identifiable {
    var id: UUID = UUID()
    /// 1-indexed split number
    let index: Int
    /// meters in this split (usually 1000)
    let distance: Double
    /// seconds for this split
    let duration: Double
    /// avg heart rate (bpm), optional
    let avgHeartRate: Double?
    /// elevation gain during this split
    let elevationGain: Double

    /// seconds per km
    var paceSecPerKm: Double {
        guard distance > 0 else { return 0 }
        return duration / (distance / 1000.0)
    }

    var paceDisplay: String {
        RunFormatter.paceString(secondsPerKm: paceSecPerKm)
    }
}

// MARK: - RunSession SwiftData Model
@Model
final class RunSession {
    var id: UUID
    var startDate: Date
    var endDate: Date
    /// Total moving duration (seconds, excludes pauses)
    var duration: Double
    /// meters
    var totalDistance: Double
    /// meters
    var elevationGain: Double
    /// meters
    var elevationLoss: Double
    /// kcal
    var calories: Double
    /// average heart rate (bpm), 0 if unknown
    var avgHeartRate: Double
    /// max heart rate (bpm), 0 if unknown
    var maxHeartRate: Double
    /// steps during run (CMPedometer), 0 if unknown
    var steps: Int
    /// Notes
    var notes: String
    /// Weather info short string e.g. "晴れ 22°C"
    var weather: String
    /// Activity type raw (running / walking / cycling)
    var activityTypeRaw: String
    /// JSON-encoded [RouteCoordinate]
    @Attribute(.externalStorage) var routeData: Data?
    /// JSON-encoded [RunSplit]
    var splitsData: Data?
    /// HealthKit workout UUID string if saved to HK
    var healthKitUUID: String?
    /// Gait analytics — left foot average impact (g)
    var leftAvgImpactG: Double = 0
    /// Gait analytics — right foot average impact (g)
    var rightAvgImpactG: Double = 0
    /// Gait analytics — asymmetry index (0 = perfectly symmetric, 0.2+ = concerning)
    var gaitAsymmetryIndex: Double = 0

    init(id: UUID = UUID(),
         startDate: Date = Date(),
         endDate: Date = Date(),
         duration: Double = 0,
         totalDistance: Double = 0,
         elevationGain: Double = 0,
         elevationLoss: Double = 0,
         calories: Double = 0,
         avgHeartRate: Double = 0,
         maxHeartRate: Double = 0,
         steps: Int = 0,
         notes: String = "",
         weather: String = "",
         activityTypeRaw: String = RunActivityType.running.rawValue,
         routeData: Data? = nil,
         splitsData: Data? = nil,
         healthKitUUID: String? = nil) {
        self.id = id
        self.startDate = startDate
        self.endDate = endDate
        self.duration = duration
        self.totalDistance = totalDistance
        self.elevationGain = elevationGain
        self.elevationLoss = elevationLoss
        self.calories = calories
        self.avgHeartRate = avgHeartRate
        self.maxHeartRate = maxHeartRate
        self.steps = steps
        self.notes = notes
        self.weather = weather
        self.activityTypeRaw = activityTypeRaw
        self.routeData = routeData
        self.splitsData = splitsData
        self.healthKitUUID = healthKitUUID
    }

    // MARK: - Computed

    var activityType: RunActivityType {
        get { RunActivityType(rawValue: activityTypeRaw) ?? .running }
        set { activityTypeRaw = newValue.rawValue }
    }

    var route: [RouteCoordinate] {
        guard let data = routeData else { return [] }
        return (try? JSONDecoder().decode([RouteCoordinate].self, from: data)) ?? []
    }

    func setRoute(_ coords: [RouteCoordinate]) {
        routeData = try? JSONEncoder().encode(coords)
    }

    var splits: [RunSplit] {
        guard let data = splitsData else { return [] }
        return (try? JSONDecoder().decode([RunSplit].self, from: data)) ?? []
    }

    func setSplits(_ splits: [RunSplit]) {
        splitsData = try? JSONEncoder().encode(splits)
    }

    /// Average pace in seconds per km
    var avgPaceSecPerKm: Double {
        guard totalDistance > 0 else { return 0 }
        return duration / (totalDistance / 1000.0)
    }

    var avgPaceDisplay: String {
        RunFormatter.paceString(secondsPerKm: avgPaceSecPerKm)
    }

    var distanceKmDisplay: String {
        String(format: "%.2f", totalDistance / 1000.0)
    }

    var durationDisplay: String {
        RunFormatter.durationString(seconds: duration)
    }
}

// MARK: - Activity Type
enum RunActivityType: String, Codable, CaseIterable {
    case running
    case walking
    case cycling
    case hiking

    var displayName: String {
        switch self {
        case .running: return "ランニング"
        case .walking: return "ウォーキング"
        case .cycling: return "サイクリング"
        case .hiking: return "ハイキング"
        }
    }

    var icon: String {
        switch self {
        case .running: return "figure.run"
        case .walking: return "figure.walk"
        case .cycling: return "bicycle"
        case .hiking: return "figure.hiking"
        }
    }

    var color: Color {
        switch self {
        case .running: return .orange
        case .walking: return .green
        case .cycling: return .blue
        case .hiking: return .brown
        }
    }

    /// Rough MET for calorie estimation at moderate effort
    var met: Double {
        switch self {
        case .running: return 9.8
        case .walking: return 3.8
        case .cycling: return 7.5
        case .hiking: return 6.0
        }
    }
}

// MARK: - Formatters
enum RunFormatter {
    static func paceString(secondsPerKm: Double) -> String {
        guard secondsPerKm.isFinite, secondsPerKm > 0, secondsPerKm < 60 * 60 else { return "--'--\"" }
        let minutes = Int(secondsPerKm) / 60
        let seconds = Int(secondsPerKm) % 60
        return String(format: "%d'%02d\"/km", minutes, seconds)
    }

    static func durationString(seconds: Double) -> String {
        let total = Int(seconds)
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        } else {
            return String(format: "%02d:%02d", m, s)
        }
    }

    static func speedString(metersPerSecond: Double) -> String {
        let kmh = metersPerSecond * 3.6
        return String(format: "%.1f km/h", kmh)
    }
}

// MARK: - Running Training Plan
@Model
final class RunningTrainingPlan {
    var id: UUID
    var name: String
    var targetDistanceMeters: Double
    var targetDurationSeconds: Double
    var baselineDistanceMeters: Double
    var baselineDurationSeconds: Double
    var startDate: Date
    var endDate: Date
    var createdAt: Date
    var isActive: Bool
    var isCompleted: Bool
    var currentWeek: Int
    var scheduleJSON: String

    init(id: UUID = UUID(), name: String, targetDistanceMeters: Double, targetDurationSeconds: Double, baselineDistanceMeters: Double, baselineDurationSeconds: Double, startDate: Date, endDate: Date, scheduleJSON: String) {
        self.id = id
        self.name = name
        self.targetDistanceMeters = targetDistanceMeters
        self.targetDurationSeconds = targetDurationSeconds
        self.baselineDistanceMeters = baselineDistanceMeters
        self.baselineDurationSeconds = baselineDurationSeconds
        self.startDate = startDate
        self.endDate = endDate
        self.scheduleJSON = scheduleJSON
        self.createdAt = Date()
        self.isActive = true
        self.isCompleted = false
        self.currentWeek = 1
    }

    var schedule: RunningPlanSchedule? {
        get {
            guard let data = scheduleJSON.data(using: .utf8) else { return nil }
            return try? JSONDecoder().decode(RunningPlanSchedule.self, from: data)
        }
        set {
            if let data = try? JSONEncoder().encode(newValue), let str = String(data: data, encoding: .utf8) {
                scheduleJSON = str
            }
        }
    }

    var targetPaceSecPerKm: Double {
        targetDurationSeconds / (targetDistanceMeters / 1000.0)
    }

    var baselinePaceSecPerKm: Double {
        baselineDurationSeconds / (baselineDistanceMeters / 1000.0)
    }

    var progressFraction: Double {
        let totalWeeks = Double(schedule?.weeks.count ?? 12)
        return min(1.0, Double(currentWeek - 1) / max(1.0, totalWeeks - 1))
    }
}

struct RunningPlanSchedule: Codable {
    var weeks: [RunningPlanWeek]
}

struct RunningPlanWeek: Codable, Identifiable {
    let id: Int
    var focus: String
    var totalKm: Double
    var sessions: [RunningPlanSession]
}

struct RunningPlanSession: Codable, Identifiable {
    let id: UUID
    var dayOfWeek: Int // 1=Sun ... 7=Sat
    var type: RunningSessionType
    var title: String
    var description: String
    var targetDistanceM: Double?
    var targetPaceSecPerKm: Double?
    var targetDurationMin: Int?
    var intervals: [RunningInterval]?
    var isCompleted: Bool
    var completedDate: Date?
    var completedDistanceM: Double?
    var completedDurationSec: Double?
    var notes: String

    init(id: UUID = UUID(), dayOfWeek: Int, type: RunningSessionType, title: String, description: String, targetDistanceM: Double? = nil, targetPaceSecPerKm: Double? = nil, targetDurationMin: Int? = nil, intervals: [RunningInterval]? = nil) {
        self.id = id
        self.dayOfWeek = dayOfWeek
        self.type = type
        self.title = title
        self.description = description
        self.targetDistanceM = targetDistanceM
        self.targetPaceSecPerKm = targetPaceSecPerKm
        self.targetDurationMin = targetDurationMin
        self.intervals = intervals
        self.isCompleted = false
        self.completedDate = nil
        self.completedDistanceM = nil
        self.completedDurationSec = nil
        self.notes = ""
    }
}

enum RunningSessionType: String, Codable {
    case easy, tempo, interval, long, rest, race

    var displayName: String {
        switch self {
        case .easy: return "イージーラン"
        case .tempo: return "テンポラン"
        case .interval: return "インターバル"
        case .long: return "ロングラン"
        case .rest: return "レスト"
        case .race: return "レース"
        }
    }

    var color: String {
        switch self {
        case .easy: return "green"
        case .tempo: return "orange"
        case .interval: return "red"
        case .long: return "blue"
        case .rest: return "gray"
        case .race: return "purple"
        }
    }
}

struct RunningInterval: Codable {
    var repeatCount: Int
    var distanceM: Double
    var paceSecPerKm: Double
    var restSec: Int
}

struct RunningPlanGenerator {
    static func generatePlan(
        name: String = "30分8800m達成計画",
        baselineDistanceM: Double = 5600,
        baselineDurationSec: Double = 1800,
        targetDistanceM: Double = 8800,
        targetDurationSec: Double = 1800,
        weeks: Int = 12
    ) -> RunningTrainingPlan {
        let startDate = Date()
        let endDate = Calendar.current.date(byAdding: .weekOfYear, value: weeks, to: startDate) ?? startDate
        let baselinePace = baselineDurationSec / (baselineDistanceM / 1000)
        let targetPace = targetDurationSec / (targetDistanceM / 1000)
        let paceDelta = baselinePace - targetPace

        var planWeeks: [RunningPlanWeek] = []

        for w in 1...weeks {
            let frac = Double(w - 1) / Double(max(1, weeks - 1))
            let weekPace = baselinePace - paceDelta * pow(frac, 0.85)
            let weekEasyPace = weekPace * 1.12
            let weekTempoPace = weekPace * 1.02
            let weekIntervalPace = weekPace * 0.92
            let longPace = weekEasyPace

            let baseDistance = baselineDistanceM + (targetDistanceM - baselineDistanceM) * frac
            let easyDist = baseDistance * 0.35
            let tempoDist = baseDistance * 0.22
            let intervalDist = baseDistance * 0.18
            let longDist = baseDistance * 0.55
            let weekTotalKm = (easyDist + tempoDist + intervalDist + longDist) / 1000.0

            var sessions: [RunningPlanSession] = []

            if w % 4 == 0 {
                sessions.append(.init(dayOfWeek: 2, type: .easy, title: "recovery イージー", description: "今週は回復週。普段より短め・遅めで", targetDistanceM: easyDist * 0.8, targetPaceSecPerKm: weekEasyPace * 1.08, targetDurationMin: 25))
                sessions.append(.init(dayOfWeek: 4, type: .easy, title: "recovery イージー", description: "脚を休ませる jog", targetDistanceM: easyDist * 0.7, targetPaceSecPerKm: weekEasyPace * 1.1, targetDurationMin: 20))
                sessions.append(.init(dayOfWeek: 6, type: .long, title: "recovery ロング", description: "回復週のロング。普段より-20%", targetDistanceM: longDist * 0.8, targetPaceSecPerKm: longPace, targetDurationMin: 35))
            } else {
                sessions.append(.init(dayOfWeek: 2, type: .easy, title: "イージーラン", description: "脂肪燃焼域で心拍を低く保つ", targetDistanceM: easyDist, targetPaceSecPerKm: weekEasyPace, targetDurationMin: 30))

                sessions.append(.init(dayOfWeek: 3, type: .interval, title: "インターバル", description: "速度を上げる。設定ペースは厳守", targetDistanceM: intervalDist, targetDurationMin: 30,
                    intervals: [RunningInterval(repeatCount: 6, distanceM: 400, paceSecPerKm: weekIntervalPace, restSec: 90)]))

                sessions.append(.init(dayOfWeek: 5, type: .tempo, title: "テンポラン", description: "乳酸閾値ペースを体に刻み込む", targetDistanceM: tempoDist, targetPaceSecPerKm: weekTempoPace, targetDurationMin: Int(tempoDist / 1000.0 * weekTempoPace / 60.0)))

                sessions.append(.init(dayOfWeek: 6, type: .long, title: "ロングラン", description: "持久力を鍛える。最後5分は少し上げて", targetDistanceM: longDist, targetPaceSecPerKm: longPace, targetDurationMin: Int(longDist / 1000.0 * longPace / 60.0)))
            }

            let focusText: String = {
                if w <= 3 { return "基礎作り" }
                if w <= 6 { return "持久力向上" }
                if w <= 9 { return "閾値強化" }
                return "スピード仕上げ"
            }()

            planWeeks.append(RunningPlanWeek(id: w, focus: focusText, totalKm: weekTotalKm, sessions: sessions))
        }

        let schedule = RunningPlanSchedule(weeks: planWeeks)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let jsonData = (try? encoder.encode(schedule)) ?? Data()
        let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"

        return RunningTrainingPlan(
            name: name,
            targetDistanceMeters: targetDistanceM,
            targetDurationSeconds: targetDurationSec,
            baselineDistanceMeters: baselineDistanceM,
            baselineDurationSeconds: baselineDurationSec,
            startDate: startDate,
            endDate: endDate,
            scheduleJSON: jsonString
        )
    }

    static func currentWeekSessions(plan: RunningTrainingPlan) -> [RunningPlanSession] {
        guard let schedule = plan.schedule else { return [] }
        guard let week = schedule.weeks.first(where: { $0.id == plan.currentWeek }) else {
            return schedule.weeks.last?.sessions ?? []
        }
        return week.sessions
    }

    static func todaySession(plan: RunningTrainingPlan) -> RunningPlanSession? {
        let weekday = Calendar.current.component(.weekday, from: Date())
        return currentWeekSessions(plan: plan).first { $0.dayOfWeek == weekday }
    }
}

extension RunningPlanSession {
    var paceDisplay: String {
        guard let pace = targetPaceSecPerKm else { return "-" }
        let m = Int(pace) / 60
        let s = Int(pace) % 60
        return String(format: "%d'%02d\"", m, s)
    }

    var durationDisplay: String {
        guard let min = targetDurationMin else { return "-" }
        return "\(min)分"
    }

    var distanceDisplay: String {
        guard let d = targetDistanceM else { return "-" }
        return String(format: "%.1fkm", d / 1000.0)
    }
}
