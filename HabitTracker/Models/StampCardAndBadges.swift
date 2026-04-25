import Foundation
import SwiftUI

// MARK: - Stamp Card Models
struct StampCard: Identifiable, Codable {
    let id: UUID
    let habitId: UUID
    var stamps: [Stamp]
    let month: Int
    let year: Int
    var rewardClaimed: Bool
    var specialReward: SpecialReward?
    
    init(id: UUID = UUID(), habitId: UUID, stamps: [Stamp] = [], month: Int, year: Int, rewardClaimed: Bool = false, specialReward: SpecialReward? = nil) {
        self.id = id
        self.habitId = habitId
        self.stamps = stamps
        self.month = month
        self.year = year
        self.rewardClaimed = rewardClaimed
        self.specialReward = specialReward
    }
    
    var progress: Double {
        let daysInMonth = Calendar.current.range(of: .day, in: .month, for: Date())?.count ?? 30
        return Double(stamps.count) / Double(daysInMonth)
    }
    
    var canClaimReward: Bool {
        return progress >= 0.8 && !rewardClaimed
    }
    
    var streakDays: Int {
        // Calculate consecutive stamped days
        let sortedStamps = stamps.sorted { $0.date > $1.date }
        var streak = 0
        var currentDate = Date()
        
        for stamp in sortedStamps {
            if Calendar.current.isDate(stamp.date, inSameDayAs: currentDate) ||
               Calendar.current.isDate(stamp.date, inSameDayAs: Calendar.current.date(byAdding: .day, value: -1, to: currentDate)!) {
                streak += 1
                currentDate = stamp.date
            } else {
                break
            }
        }
        return streak
    }
}

struct Stamp: Identifiable, Codable {
    let id: UUID
    let date: Date
    let type: StampType
    let note: String?
    
    init(id: UUID = UUID(), date: Date, type: StampType = .default, note: String? = nil) {
        self.id = id
        self.date = date
        self.type = type
        self.note = note
    }
}

enum StampType: String, Codable, CaseIterable {
    case `default` = "default"
    case gold = "gold"
    case silver = "silver"
    case bronze = "bronze"
    case special = "special"
    case celebration = "celebration"
    
    var color: Color {
        switch self {
        case .default:
            return .turquoise
        case .gold:
            return Color(red: 1.0, green: 0.84, blue: 0.0)
        case .silver:
            return Color(red: 0.75, green: 0.75, blue: 0.75)
        case .bronze:
            return Color(red: 0.8, green: 0.5, blue: 0.2)
        case .special:
            return .purple
        case .celebration:
            return .pink
        }
    }
    
    var gradient: [Color] {
        switch self {
        case .default:
            return [.turquoise, Color(red: 0.27, green: 0.72, blue: 0.82)]
        case .gold:
            return [Color(red: 1.0, green: 0.84, blue: 0.0), Color(red: 1.0, green: 0.65, blue: 0.0)]
        case .silver:
            return [Color(red: 0.9, green: 0.9, blue: 0.9), Color(red: 0.6, green: 0.6, blue: 0.6)]
        case .bronze:
            return [Color(red: 0.9, green: 0.6, blue: 0.3), Color(red: 0.7, green: 0.4, blue: 0.2)]
        case .special:
            return [.purple, .pink]
        case .celebration:
            return [.pink, .orange]
        }
    }
    
    var emoji: String {
        switch self {
        case .default:
            return "✓"
        case .gold:
            return "★"
        case .silver:
            return "✦"
        case .bronze:
            return "◆"
        case .special:
            return "✨"
        case .celebration:
            return "🎉"
        }
    }
}

struct SpecialReward: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let rewardType: RewardType
    let claimed: Bool
    let claimedAt: Date?
    
    init(id: UUID = UUID(), title: String, description: String, rewardType: RewardType, claimed: Bool = false, claimedAt: Date? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.rewardType = rewardType
        self.claimed = claimed
        self.claimedAt = claimedAt
    }
}

enum RewardType: String, Codable {
    case points = "points"
    case badge = "badge"
    case unlockFeature = "unlockFeature"
    case customMessage = "customMessage"
    
    var icon: String {
        switch self {
        case .points:
            return "star.fill"
        case .badge:
            return "medal.fill"
        case .unlockFeature:
            return "lock.open.fill"
        case .customMessage:
            return "envelope.fill"
        }
    }
}

// MARK: - Enhanced Badge System
struct BadgeCollection: Identifiable, Codable {
    let id: UUID
    let userId: String
    var badgeTypeRawValues: [String]
    var totalPoints: Int
    var currentRank: BadgeRank
    var nextRankProgress: Double
    
    init(id: UUID = UUID(), userId: String, badgeTypeRawValues: [String] = [], totalPoints: Int = 0) {
        self.id = id
        self.userId = userId
        self.badgeTypeRawValues = badgeTypeRawValues
        self.totalPoints = totalPoints
        self.currentRank = BadgeRank.calculateRank(from: totalPoints)
        self.nextRankProgress = Double(totalPoints % 1000) / 1000.0
    }
}

enum BadgeRank: String, Codable, CaseIterable {
    case beginner = "beginner"
    case intermediate = "intermediate"
    case advanced = "advanced"
    case expert = "expert"
    case master = "master"
    case legend = "legend"
    
    static func calculateRank(from points: Int) -> BadgeRank {
        switch points {
        case 0..<500:
            return .beginner
        case 500..<1500:
            return .intermediate
        case 1500..<3000:
            return .advanced
        case 3000..<5000:
            return .expert
        case 5000..<8000:
            return .master
        default:
            return .legend
        }
    }
    
    var displayName: String {
        switch self {
        case .beginner:
            return "初心者"
        case .intermediate:
            return "習慣初心者"
        case .advanced:
            return "習慣上級者"
        case .expert:
            return "習慣のプロ"
        case .master:
            return "習慣マスター"
        case .legend:
            return "伝説の習慣家"
        }
    }
    
    var color: Color {
        switch self {
        case .beginner:
            return .gray
        case .intermediate:
            return .blue
        case .advanced:
            return .green
        case .expert:
            return .purple
        case .master:
            return .orange
        case .legend:
            return Color(red: 1.0, green: 0.84, blue: 0.0)
        }
    }
    
    var icon: String {
        switch self {
        case .beginner:
            return "star"
        case .intermediate:
            return "star.fill"
        case .advanced:
            return "sparkles"
        case .expert:
            return "crown"
        case .master:
            return "diamond"
        case .legend:
            return "crown.fill"
        }
    }
    
    var pointsNeeded: Int {
        switch self {
        case .beginner:
            return 0
        case .intermediate:
            return 500
        case .advanced:
            return 1500
        case .expert:
            return 3000
        case .master:
            return 5000
        case .legend:
            return 8000
        }
    }
}

struct SeasonalBadge: Identifiable, Codable {
    let id: UUID
    let badgeTypeRawValue: String
    let season: Season
    let year: Int
    let limited: Bool
    
    init(id: UUID = UUID(), badgeTypeRawValue: String, season: Season, year: Int, limited: Bool = true) {
        self.id = id
        self.badgeTypeRawValue = badgeTypeRawValue
        self.season = season
        self.year = year
        self.limited = limited
    }
}

enum Season: String, Codable, CaseIterable {
    case spring = "spring"
    case summer = "summer"
    case autumn = "autumn"
    case winter = "winter"
    
    var displayName: String {
        switch self {
        case .spring:
            return "春"
        case .summer:
            return "夏"
        case .autumn:
            return "秋"
        case .winter:
            return "冬"
        }
    }
    
    var icon: String {
        switch self {
        case .spring:
            return "leaf"
        case .summer:
            return "sun.max"
        case .autumn:
            return "leaf.fill"
        case .winter:
            return "snowflake"
        }
    }
    
    var color: Color {
        switch self {
        case .spring:
            return Color(red: 0.7, green: 0.9, blue: 0.4)
        case .summer:
            return Color(red: 1.0, green: 0.7, blue: 0.2)
        case .autumn:
            return Color(red: 0.9, green: 0.5, blue: 0.2)
        case .winter:
            return Color(red: 0.5, green: 0.8, blue: 1.0)
        }
    }
    
    static var current: Season {
        let month = Calendar.current.component(.month, from: Date())
        switch month {
        case 3...5:
            return .spring
        case 6...8:
            return .summer
        case 9...11:
            return .autumn
        default:
            return .winter
        }
    }
}

// MARK: - Badge Challenge System
struct BadgeChallenge: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let badgeId: UUID
    let requirements: [ChallengeRequirement]
    let timeLimit: TimeInterval?
    let startDate: Date?
    let endDate: Date?
    var completed: Bool
    var progress: Double
    
    init(id: UUID = UUID(), title: String, description: String, badgeId: UUID, requirements: [ChallengeRequirement], timeLimit: TimeInterval? = nil, startDate: Date? = nil, endDate: Date? = nil, completed: Bool = false, progress: Double = 0) {
        self.id = id
        self.title = title
        self.description = description
        self.badgeId = badgeId
        self.requirements = requirements
        self.timeLimit = timeLimit
        self.startDate = startDate
        self.endDate = endDate
        self.completed = completed
        self.progress = progress
    }
}

struct ChallengeRequirement: Codable {
    let type: RequirementType
    let target: Int
    var current: Int
    
    var isCompleted: Bool {
        return current >= target
    }
    
    var progress: Double {
        return Double(current) / Double(target)
    }
}

enum RequirementType: String, Codable {
    case consecutiveDays = "consecutiveDays"
    case totalDays = "totalDays"
    case specificTime = "specificTime"
    case specificLocation = "specificLocation"
    case withFriends = "withFriends"
    case perfectWeek = "perfectWeek"
    case morningHabit = "morningHabit"
    case eveningHabit = "eveningHabit"
}

// MARK: - Shareable Achievement Card
struct ShareableAchievementCard: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let value: String
    let description: String
    let backgroundGradient: [Color]
    let icon: String
    let date: Date
}
