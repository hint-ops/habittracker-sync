import Foundation
import SwiftData
import SwiftUI

// MARK: - Secret Zone Entry Types
enum SecretZoneEntryType: String, CaseIterable, Codable {
    case noFap = "noFap"
    case other = "other"

    var displayName: String {
        switch self {
        case .noFap: return "エネルギー管理"
        case .other: return "その他"
        }
    }

    var icon: String {
        switch self {
        case .noFap: return "bolt.heart.fill"
        case .other: return "lock.shield.fill"
        }
    }
}

enum SecretZoneMood: String, CaseIterable, Codable {
    case energized = "energized"
    case focused = "focused"
    case calm = "calm"
    case restless = "restless"
    case stressed = "stressed"

    var displayName: String {
        switch self {
        case .energized: return "精力充実"
        case .focused: return "集中"
        case .calm: return "落ち着き"
        case .restless: return "落ち着かない"
        case .stressed: return "ストレス"
        }
    }

    var emoji: String {
        switch self {
        case .energized: return "🔥"
        case .focused: return "🎯"
        case .calm: return "🧘"
        case .restless: return "🌊"
        case .stressed: return "⚡"
        }
    }

    var colorHex: String {
        switch self {
        case .energized: return "FF6B35"
        case .focused: return "4ECDC4"
        case .calm: return "96CEB4"
        case .restless: return "FFEAA7"
        case .stressed: return "DDA0DD"
        }
    }
}

// MARK: - SwiftData Models
@Model
final class SecretZoneEntry {
    var id: UUID
    var typeRawValue: String
    var startDate: Date
    var relapseDates: [Date] = []
    var isActive: Bool
    var createdAt: Date
    var goalDays: Int // 目標日数（例: 7, 30, 90, 365）

    @Relationship(deleteRule: .cascade, inverse: \SecretZoneNote.entry)
    var notes: [SecretZoneNote] = []

    init(
        id: UUID = UUID(),
        type: SecretZoneEntryType = .noFap,
        startDate: Date = Date(),
        isActive: Bool = true,
        goalDays: Int = 30
    ) {
        self.id = id
        self.typeRawValue = type.rawValue
        self.startDate = startDate
        self.isActive = isActive
        self.createdAt = Date()
        self.goalDays = goalDays
    }

    var type: SecretZoneEntryType {
        get { SecretZoneEntryType(rawValue: typeRawValue) ?? .noFap }
        set { typeRawValue = newValue.rawValue }
    }

    /// 現在の連続日数
    var currentStreak: Int {
        let cal = Calendar.current
        let base = relapseDates.isEmpty ? startDate : (relapseDates.max() ?? startDate)
        let baseDay = cal.startOfDay(for: base)
        let today = cal.startOfDay(for: Date())
        guard let diff = cal.dateComponents([.day], from: baseDay, to: today).day else { return 0 }
        return max(0, diff)
    }

    /// 過去最高の連続日数
    var bestStreak: Int {
        guard isActive || !relapseDates.isEmpty else { return currentStreak }
        var best = 0
        var streaks: [Int] = []
        let cal = Calendar.current
        let sortedRelapses = relapseDates.map { cal.startOfDay(for: $0) }.sorted()

        // From start to first relapse
        let startDay = cal.startOfDay(for: startDate)
        if let firstRelapse = sortedRelapses.first {
            if let diff = cal.dateComponents([.day], from: startDay, to: firstRelapse).day {
                streaks.append(max(0, diff))
            }
        } else {
            // No relapses yet
            streaks.append(currentStreak)
        }

        // Between relapses
        for i in 0..<(sortedRelapses.count - 1) {
            if let diff = cal.dateComponents([.day], from: sortedRelapses[i], to: sortedRelapses[i+1]).day {
                streaks.append(max(0, diff))
            }
        }

        // From last relapse to now (if active)
        if isActive, let lastRelapse = sortedRelapses.last, lastRelapse > startDay {
            let today = cal.startOfDay(for: Date())
            if let diff = cal.dateComponents([.day], from: lastRelapse, to: today).day {
                streaks.append(max(0, diff))
            }
        }

        return streaks.max() ?? currentStreak
    }

    var totalResets: Int {
        relapseDates.count
    }

    var progressToGoal: Double {
        guard goalDays > 0 else { return 0 }
        return min(1.0, Double(currentStreak) / Double(goalDays))
    }

    var isGoalReached: Bool {
        currentStreak >= goalDays
    }

    var lastRelapseDate: Date? {
        relapseDates.max()
    }

    /// ヒートマップデータ: [startOfDay: Bool] true=達成日, false=リセット日
    func heatmapData(weeks: Int = 12) -> [Date: Bool?] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let totalDays = weeks * 7
        guard let start = cal.date(byAdding: .day, value: -(totalDays - 1), to: today) else { return [:] }

        let relapses = Set(relapseDates.map { cal.startOfDay(for: $0) })
        let startDay = cal.startOfDay(for: startDate)

        var result: [Date: Bool?] = [:]
        for i in 0..<totalDays {
            guard let day = cal.date(byAdding: .day, value: i, to: start) else { continue }

            if day < startDay && !relapses.contains(day) {
                result[day] = nil // Before start
            } else if relapses.contains(day) {
                result[day] = false // Relapse day
            } else {
                // After start or on start, not a relapse
                if day <= today {
                    result[day] = true // Success day
                } else {
                    result[day] = nil // Future
                }
            }
        }
        return result
    }

    /// 特定日が成功日かどうか（開始日以降かつリセット日でない）
    func isSuccessDay(_ date: Date) -> Bool {
        let cal = Calendar.current
        let day = cal.startOfDay(for: date)
        let start = cal.startOfDay(for: startDate)
        guard day >= start else { return false }
        return !relapseDates.contains { cal.isDate($0, inSameDayAs: day) }
    }
}

@Model
final class SecretZoneNote {
    var id: UUID
    var date: Date
    var note: String
    var moodRawValue: String
    var createdAt: Date

    var entry: SecretZoneEntry?

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        note: String = "",
        mood: SecretZoneMood = .calm
    ) {
        self.id = id
        self.date = date
        self.note = note
        self.moodRawValue = mood.rawValue
        self.createdAt = Date()
    }

    var mood: SecretZoneMood {
        get { SecretZoneMood(rawValue: moodRawValue) ?? .calm }
        set { moodRawValue = newValue.rawValue }
    }
}
