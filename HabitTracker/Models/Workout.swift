import Foundation
import SwiftData
import SwiftUI

extension Notification.Name {
    /// 運動を記録した時に発火。userInfo: ["type": WorkoutType.rawValue, "date": Date]
    static let workoutLogged = Notification.Name("workoutLogged")
}

@Model
final class WorkoutRecord {
    var id: UUID
    var date: Date
    var typeRawValue: String
    var duration: Int // minutes
    var intensityRawValue: String
    var calories: Int?
    var notes: String
    
    @Transient
    var type: WorkoutType {
        get { WorkoutType(rawValue: typeRawValue) ?? .other }
        set { typeRawValue = newValue.rawValue }
    }
    
    @Transient
    var intensity: WorkoutIntensity {
        get { WorkoutIntensity(rawValue: intensityRawValue) ?? .moderate }
        set { intensityRawValue = newValue.rawValue }
    }
    
    init(id: UUID = UUID(), date: Date = Date(), typeRawValue: String = WorkoutType.other.rawValue, duration: Int, intensityRawValue: String = WorkoutIntensity.moderate.rawValue, calories: Int? = nil, notes: String = "") {
        self.id = id
        self.date = date
        self.typeRawValue = typeRawValue
        self.duration = duration
        self.intensityRawValue = intensityRawValue
        self.calories = calories
        self.notes = notes
    }
}

enum WorkoutType: String, Codable, CaseIterable {
    case running = "running"
    case walking = "walking"
    case cycling = "cycling"
    case swimming = "swimming"
    case gym = "gym"
    case yoga = "yoga"
    case stretch = "stretch"
    case other = "other"

    var displayName: String {
        switch self {
        case .running: return "ランニング"
        case .walking: return "ウォーキング"
        case .cycling: return "サイクリング"
        case .swimming: return "水泳"
        case .gym: return "ジム"
        case .yoga: return "ヨガ"
        case .stretch: return "ストレッチ"
        case .other: return "その他"
        }
    }

    var icon: String {
        switch self {
        case .running: return "figure.run"
        case .walking: return "figure.walk"
        case .cycling: return "bicycle"
        case .swimming: return "figure.pool.swim"
        case .gym: return "dumbbell.fill"
        case .yoga: return "figure.yoga"
        case .stretch: return "figure.yoga"
        case .other: return "figure.mixed.cardio"
        }
    }
}

enum WorkoutIntensity: String, Codable, CaseIterable {
    case light = "light"
    case moderate = "moderate"
    case intense = "intense"
    
    var displayName: String {
        switch self {
        case .light: return "軽い"
        case .moderate: return "普通"
        case .intense: return "激しい"
        }
    }
    
    var color: Color {
        switch self {
        case .light: return .green
        case .moderate: return .orange
        case .intense: return .red
        }
    }
}
