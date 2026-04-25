import Foundation
import SwiftData
import SwiftUI

// MARK: - Category

enum SkillCategory: String, Codable, CaseIterable, Identifiable {
    case footAnkle = "足首・足底"
    case hip = "股関節"
    case core = "体幹・脊柱"
    case scapula = "肩甲骨・上肢"
    case coordination = "神経協調"
    case balance = "バランス"
    case breathing = "呼吸"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .footAnkle: return "shoeprints.fill"
        case .hip: return "figure.walk"
        case .core: return "figure.core.training"
        case .scapula: return "figure.arms.open"
        case .coordination: return "brain.head.profile"
        case .balance: return "figure.yoga"
        case .breathing: return "wind"
        }
    }

    var color: Color {
        switch self {
        case .footAnkle: return .orange
        case .hip: return .red
        case .core: return .purple
        case .scapula: return .blue
        case .coordination: return .pink
        case .balance: return .green
        case .breathing: return .cyan
        }
    }
}

// MARK: - Skill Level

enum SkillLevel: Int, Codable, CaseIterable {
    case locked = -1
    case novice = 0        // 0 XP - unlocked
    case aware = 1         // 10 XP - "意識すれば実行できる"
    case practiced = 2     // 30 XP - "集中すれば維持できる"
    case proficient = 3    // 75 XP - "会話中でも維持できる"
    case integrated = 4    // 150 XP - "疲労時も維持できる"
    case mastery = 5       // 300 XP - "無意識に統合"

    var xpRequired: Int {
        switch self {
        case .locked: return 0
        case .novice: return 0
        case .aware: return 10
        case .practiced: return 30
        case .proficient: return 75
        case .integrated: return 150
        case .mastery: return 300
        }
    }

    var label: String {
        switch self {
        case .locked: return "未解放"
        case .novice: return "未習得"
        case .aware: return "意識可能"
        case .practiced: return "練習段階"
        case .proficient: return "熟達"
        case .integrated: return "統合"
        case .mastery: return "マスター"
        }
    }

    var description: String {
        switch self {
        case .locked: return "前提スキルを習得してください"
        case .novice: return "まだ身についていません"
        case .aware: return "意識すれば実行できます"
        case .practiced: return "集中すれば維持できます"
        case .proficient: return "会話中でも維持できます"
        case .integrated: return "疲労時も維持できます"
        case .mastery: return "無意識に統合されました"
        }
    }

    /// XP から Level を算出
    static func from(xp: Int) -> SkillLevel {
        if xp >= 300 { return .mastery }
        if xp >= 150 { return .integrated }
        if xp >= 75 { return .proficient }
        if xp >= 30 { return .practiced }
        if xp >= 10 { return .aware }
        return .novice
    }

    /// 次レベルに必要なXP
    var nextXP: Int {
        switch self {
        case .locked, .mastery: return xpRequired
        case .novice: return SkillLevel.aware.xpRequired
        case .aware: return SkillLevel.practiced.xpRequired
        case .practiced: return SkillLevel.proficient.xpRequired
        case .proficient: return SkillLevel.integrated.xpRequired
        case .integrated: return SkillLevel.mastery.xpRequired
        }
    }
}

// MARK: - Practice Log Entry

struct SkillPracticeEntry: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var date: Date
    var durationMin: Int
    /// Quality rating 1 (difficult) - 5 (effortless)
    var quality: Int
    var notes: String

    /// XP earned from this practice
    var xpEarned: Int {
        // base = duration, multiplier by quality
        let multiplier: Double
        switch quality {
        case 1: multiplier = 0.5
        case 2: multiplier = 0.75
        case 3: multiplier = 1.0
        case 4: multiplier = 1.25
        case 5: multiplier = 1.5
        default: multiplier = 1.0
        }
        return max(1, Int(Double(durationMin) * multiplier))
    }
}

// MARK: - SwiftData Model

@Model
final class NeuralSkill {
    @Attribute(.unique) var id: String   // canonical id from catalog
    var name: String
    var subtitle: String
    var detail: String
    var categoryRaw: String
    var iconName: String
    var prerequisiteIDsJSON: String      // JSON-encoded [String]
    /// Canonical layout position (for tree visualization)
    var posX: Double
    var posY: Double
    /// Total XP accumulated
    var xp: Int
    /// User-entered practice log (JSON-encoded [SkillPracticeEntry])
    var practiceLogJSON: String
    /// True if user has pinned this skill
    var pinned: Bool
    /// Timestamp of last practice
    var lastPracticedAt: Date?
    /// Notes / user comment
    var userNotes: String

    init(id: String,
         name: String,
         subtitle: String = "",
         detail: String = "",
         category: SkillCategory,
         iconName: String = "sparkle",
         prerequisites: [String] = [],
         posX: Double = 0,
         posY: Double = 0,
         xp: Int = 0) {
        self.id = id
        self.name = name
        self.subtitle = subtitle
        self.detail = detail
        self.categoryRaw = category.rawValue
        self.iconName = iconName
        self.prerequisiteIDsJSON = (try? String(data: JSONEncoder().encode(prerequisites), encoding: .utf8)) ?? "[]"
        self.posX = posX
        self.posY = posY
        self.xp = xp
        self.practiceLogJSON = "[]"
        self.pinned = false
        self.lastPracticedAt = nil
        self.userNotes = ""
    }

    // MARK: Computed

    var category: SkillCategory {
        SkillCategory(rawValue: categoryRaw) ?? .coordination
    }

    var prerequisiteIDs: [String] {
        (try? JSONDecoder().decode([String].self, from: Data(prerequisiteIDsJSON.utf8))) ?? []
    }

    func setPrerequisites(_ ids: [String]) {
        prerequisiteIDsJSON = (try? String(data: JSONEncoder().encode(ids), encoding: .utf8)) ?? "[]"
    }

    var practiceLog: [SkillPracticeEntry] {
        get {
            (try? JSONDecoder().decode([SkillPracticeEntry].self, from: Data(practiceLogJSON.utf8))) ?? []
        }
        set {
            practiceLogJSON = (try? String(data: JSONEncoder().encode(newValue), encoding: .utf8)) ?? "[]"
        }
    }

    var level: SkillLevel { SkillLevel.from(xp: xp) }

    /// Progress to next level (0.0 - 1.0)
    var progressToNext: Double {
        let current = level.xpRequired
        let next = level.nextXP
        if next == current { return 1.0 }
        return Double(xp - current) / Double(next - current)
    }

    func addPractice(_ entry: SkillPracticeEntry) {
        var log = practiceLog
        log.append(entry)
        log.sort { $0.date > $1.date }
        practiceLog = log
        xp += entry.xpEarned
        lastPracticedAt = entry.date
    }

    /// Streak in days of practice (consecutive days up to today)
    var practiceStreak: Int {
        let log = practiceLog.sorted { $0.date > $1.date }
        guard !log.isEmpty else { return 0 }
        let cal = Calendar.current
        var streak = 0
        var cursor = cal.startOfDay(for: Date())
        let uniqueDays = Set(log.map { cal.startOfDay(for: $0.date) })
        while uniqueDays.contains(cursor) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return streak
    }
}
