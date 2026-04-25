import Foundation
import SwiftData

@Model
final class Badge {
    var id: UUID
    var typeRawValue: String
    var unlockedAt: Date?
    var progress: Double // 0.0 to 1.0
    
    @Transient
    var type: BadgeType {
        get { BadgeType(rawValue: typeRawValue) ?? .firstStep }
        set { typeRawValue = newValue.rawValue }
    }
    
    init(typeRawValue: String = BadgeType.firstStep.rawValue, progress: Double = 0.0) {
        self.id = UUID()
        self.typeRawValue = typeRawValue
        self.progress = progress
        self.unlockedAt = progress >= 1.0 ? Date() : nil
    }
    
    var isUnlocked: Bool {
        unlockedAt != nil
    }
}

enum BadgeType: String, Codable, CaseIterable, Identifiable {
    var id: String { rawValue }
    
    case streak7 = "streak7"
    case streak30 = "streak30"
    case streak100 = "streak100"
    case earlyBird = "earlyBird"
    case nightOwl = "nightOwl"
    case perfectWeek = "perfectWeek"
    case perfectMonth = "perfectMonth"
    case habitMaster = "habitMaster"
    case firstStep = "firstStep"
    case consistency = "consistency"
    
    var title: String {
        switch self {
        case .streak7: return "7日達成"
        case .streak30: return "30日達成"
        case .streak100: return "100日達成"
        case .earlyBird: return "早起きの鳥"
        case .nightOwl: return "夜型"
        case .perfectWeek: return "パーフェクト週"
        case .perfectMonth: return "パーフェクト月"
        case .habitMaster: return "習慣マスター"
        case .firstStep: return "第一歩"
        case .consistency: return "継続の力"
        }
    }
    
    var description: String {
        switch self {
        case .streak7: return "1週間連続で習慣を達成"
        case .streak30: return "30日連続で習慣を達成"
        case .streak100: return "100日連続で習慣を達成"
        case .earlyBird: return "朝6時前に習慣を達成"
        case .nightOwl: return "夜10時以降に習慣を達成"
        case .perfectWeek: return "1週間全ての予定を達成"
        case .perfectMonth: return "1ヶ月全ての予定を達成"
        case .habitMaster: return "10個の習慣を達成"
        case .firstStep: return "初めての習慣を達成"
        case .consistency: return "同じ習慣を30日達成"
        }
    }
    
    var emoji: String {
        switch self {
        case .streak7: return "🔥"
        case .streak30: return "⚡️"
        case .streak100: return "🏆"
        case .earlyBird: return "🐦"
        case .nightOwl: return "🦉"
        case .perfectWeek: return "🌟"
        case .perfectMonth: return "💎"
        case .habitMaster: return "👑"
        case .firstStep: return "👟"
        case .consistency: return "💪"
        }
    }
    
    var gradientColors: [String] {
        switch self {
        case .streak7: return ["FF6B6B", "FF8E53"]
        case .streak30: return ["4ECDC4", "44A08D"]
        case .streak100: return ["FFD700", "FFA500"]
        case .earlyBird: return ["FF9A9E", "FECFEF"]
        case .nightOwl: return ["667eea", "764ba2"]
        case .perfectWeek: return ["f093fb", "f5576c"]
        case .perfectMonth: return ["4facfe", "00f2fe"]
        case .habitMaster: return ["43e97b", "38f9d7"]
        case .firstStep: return ["fa709a", "fee140"]
        case .consistency: return ["30cfd0", "330867"]
        }
    }
}

@Model
final class Achievement {
    var id: UUID
    var title: String
    var detailDescription: String // description is reserved in some contexts
    var emoji: String
    var unlockedAt: Date?
    var points: Int
    
    init(id: UUID = UUID(), title: String, detailDescription: String, emoji: String, unlockedAt: Date? = nil, points: Int) {
        self.id = id
        self.title = title
        self.detailDescription = detailDescription
        self.emoji = emoji
        self.unlockedAt = unlockedAt
        self.points = points
    }
    
    var isUnlocked: Bool {
        unlockedAt != nil
    }
}

@Model
final class UserStats {
    var id: UUID
    var totalHabitsCompleted: Int
    var currentStreak: Int
    var longestStreak: Int
    var perfectWeeks: Int
    var perfectMonths: Int
    var totalPoints: Int
    var lastActiveDate: Date?
    
    init(id: UUID = UUID()) {
        self.id = id
        self.totalHabitsCompleted = 0
        self.currentStreak = 0
        self.longestStreak = 0
        self.perfectWeeks = 0
        self.perfectMonths = 0
        self.totalPoints = 0
        self.lastActiveDate = nil
    }
}

@Model
final class UserProfile {
    var id: UUID
    var name: String
    var emojiAvatar: String
    /// 短い自己紹介・ひとこと（ホームヘッダーなどに表示）
    var tagline: String?
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), name: String = "ユーザー", emojiAvatar: String = "🌟", tagline: String? = nil) {
        self.id = id
        self.name = name
        self.emojiAvatar = emojiAvatar
        self.tagline = tagline
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

struct MotivationalQuote: Identifiable {
    let id = UUID()
    let text: String
    let author: String
    let category: QuoteCategory
}

enum QuoteCategory {
    case morning, achievement, consistency, encouragement, reflection
}

class MotivationalData {
    static let quotes: [MotivationalQuote] = [
        MotivationalQuote(text: "小さな一歩が、偉大な旅の始まりです", author: "老子", category: .morning),
        MotivationalQuote(text: "継続は力なり", author: "日本のことわざ", category: .consistency),
        MotivationalQuote(text: "あなたの未来は、今日の行動で決まる", author: "ギリシャのことわざ", category: .encouragement),
        MotivationalQuote(text: "完璧を目指すより、まず成し遂げよ", author: "シェイクスピア", category: .achievement),
        MotivationalQuote(text: "成功は日々の小さな努力の積み重ね", author: "ロバート・コリエ", category: .consistency),
        MotivationalQuote(text: "朝の1時間は、夜の2時間に相当する", author: "リチャード・ホワットリー", category: .morning),
        MotivationalQuote(text: "良い習慣は、成功への階段", author: "ソクラテス", category: .encouragement),
        MotivationalQuote(text: "変化を恐れるな。変化によって成長する", author: "アリストテレス", category: .reflection),
        MotivationalQuote(text: "今日という日は残りの人生の最初の日", author: "チャールズ・ディケンズ", category: .morning),
        MotivationalQuote(text: "偉大なことを成す唯一の方法は、今やるべきことを愛すること", author: "スティーブ・ジョブズ", category: .achievement)
    ]
    
    static func randomQuote(for category: QuoteCategory? = nil) -> MotivationalQuote {
        if let category = category {
            let filtered = quotes.filter { $0.category == category }
            return filtered.randomElement() ?? quotes.randomElement()!
        }
        return quotes.randomElement()!
    }
    
    static func encouragementForStreak(_ streak: Int) -> String {
        switch streak {
        case 0: return "今日から始めよう！"
        case 1...3: return "いい調子！継続して行こう"
        case 4...6: return "もうすぐ1週間！すごい！"
        case 7...14: return "1週間達成！この調子！"
        case 15...29: return "毎日が君のものだ！"
        case 30...99: return "30日達成！レジェンド級！"
        case 100...: return "100日突破！神レベル！"
        default: return "その調子！"
        }
    }
}

// MARK: - Daily Login Bonus
@Model
final class DailyLoginBonus {
    var id: UUID
    var day: Int // 1-7 for weekly cycle
    var reward: Int
    var isClaimed: Bool
    var claimDate: Date?
    
    init(id: UUID = UUID(), day: Int, reward: Int, isClaimed: Bool, claimDate: Date? = nil) {
        self.id = id
        self.day = day
        self.reward = reward
        self.isClaimed = isClaimed
        self.claimDate = claimDate
    }
    
    static let weeklyRewards = [10, 15, 20, 25, 30, 50, 100] // Day 1-7 rewards
    
    static func generateWeeklyBonuses() -> [DailyLoginBonus] {
        return (1...7).map { day in
            DailyLoginBonus(
                id: UUID(),
                day: day,
                reward: weeklyRewards[day - 1],
                isClaimed: false,
                claimDate: nil
            )
        }
    }
}

// MARK: - Daily Missions
@Model
final class DailyMission {
    var id: UUID
    var typeRawValue: String
    var title: String
    var detailDescription: String
    var target: Int
    var current: Int
    var reward: Int
    var isCompleted: Bool
    var completedAt: Date?
    var emoji: String
    
    @Transient
    var type: MissionType {
        get { MissionType(rawValue: typeRawValue) ?? .completeHabits }
        set { typeRawValue = newValue.rawValue }
    }
    
    init(id: UUID = UUID(), typeRawValue: String, title: String, detailDescription: String, target: Int, current: Int, reward: Int, isCompleted: Bool, completedAt: Date? = nil, emoji: String) {
        self.id = id
        self.typeRawValue = typeRawValue
        self.title = title
        self.detailDescription = detailDescription
        self.target = target
        self.current = current
        self.reward = reward
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.emoji = emoji
    }
    
    var progress: Double {
        Double(current) / Double(target)
    }
}

enum MissionType: String, Codable, CaseIterable {
    case completeHabits = "completeHabits"
    case maintainStreak = "maintainStreak"
    case tryNewHabit = "tryNewHabit"
    case perfectDay = "perfectDay"
    case earlyBird = "earlyBird"
    case nightOwl = "nightOwl"
    
    var defaultMission: DailyMission {
        switch self {
        case .completeHabits:
            return DailyMission(
                id: UUID(),
                typeRawValue: self.rawValue,
                title: "習慣達成者",
                detailDescription: "今日の習慣を3つ達成する",
                target: 3,
                current: 0,
                reward: 20,
                isCompleted: false,
                completedAt: nil,
                emoji: "✅"
            )
        case .maintainStreak:
            return DailyMission(
                id: UUID(),
                typeRawValue: self.rawValue,
                title: "連続記録",
                detailDescription: "1つの習慣で3日以上の連続記録を維持する",
                target: 1,
                current: 0,
                reward: 30,
                isCompleted: false,
                completedAt: nil,
                emoji: "🔥"
            )
        case .tryNewHabit:
            return DailyMission(
                id: UUID(),
                typeRawValue: self.rawValue,
                title: "新しい挑戦",
                detailDescription: "新しい習慣を1つ追加する",
                target: 1,
                current: 0,
                reward: 50,
                isCompleted: false,
                completedAt: nil,
                emoji: "🌟"
            )
        case .perfectDay:
            return DailyMission(
                id: UUID(),
                typeRawValue: self.rawValue,
                title: "パーフェクトデイ",
                detailDescription: "今日の全ての習慣を達成する",
                target: 1,
                current: 0,
                reward: 40,
                isCompleted: false,
                completedAt: nil,
                emoji: "💎"
            )
        case .earlyBird:
            return DailyMission(
                id: UUID(),
                typeRawValue: self.rawValue,
                title: "早起きの鳥",
                detailDescription: "朝7時前に1つ習慣を達成する",
                target: 1,
                current: 0,
                reward: 25,
                isCompleted: false,
                completedAt: nil,
                emoji: "🐦"
            )
        case .nightOwl:
            return DailyMission(
                id: UUID(),
                typeRawValue: self.rawValue,
                title: "夜型",
                detailDescription: "夜9時以降に1つ習慣を達成する",
                target: 1,
                current: 0,
                reward: 25,
                isCompleted: false,
                completedAt: nil,
                emoji: "🦉"
            )
        }
    }
}

// MARK: - Weekly Challenge
@Model
final class WeeklyChallenge {
    var id: UUID
    var title: String
    var detailDescription: String
    var typeRawValue: String
    var target: Int
    var current: Int
    var reward: Int
    var isCompleted: Bool
    var endDate: Date
    var emoji: String
    
    @Transient
    var type: ChallengeType {
        get { ChallengeType(rawValue: typeRawValue) ?? .totalHabits }
        set { typeRawValue = newValue.rawValue }
    }
    
    init(id: UUID = UUID(), title: String, detailDescription: String, typeRawValue: String, target: Int, current: Int, reward: Int, isCompleted: Bool, endDate: Date, emoji: String) {
        self.id = id
        self.title = title
        self.detailDescription = detailDescription
        self.typeRawValue = typeRawValue
        self.target = target
        self.current = current
        self.reward = reward
        self.isCompleted = isCompleted
        self.endDate = endDate
        self.emoji = emoji
    }
    
    var progress: Double {
        min(Double(current) / Double(target), 1.0)
    }
    
    var daysRemaining: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: endDate).day ?? 0
    }
}

enum ChallengeType: String, Codable {
    case totalHabits = "totalHabits"
    case streakDays = "streakDays"
    case perfectDays = "perfectDays"
    case varietyHabits = "varietyHabits"
}

// MARK: - Heatmap Data
@Model
final class HeatmapData {
    var id: UUID
    var date: Date
    var intensity: Int // 0-4 (0 = no activity, 4 = very active)
    var completedHabits: Int
    var totalHabits: Int
    
    init(id: UUID = UUID(), date: Date, intensity: Int, completedHabits: Int, totalHabits: Int) {
        self.id = id
        self.date = date
        self.intensity = intensity
        self.completedHabits = completedHabits
        self.totalHabits = totalHabits
    }
    
    var color: String {
        switch intensity {
        case 0: return "E0E0E0"
        case 1: return "9BE9A8"
        case 2: return "40C463"
        case 3: return "30A14E"
        case 4: return "216E39"
        default: return "E0E0E0"
        }
    }
}
