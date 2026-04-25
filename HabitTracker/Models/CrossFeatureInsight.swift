import Foundation
import SwiftUI
import SwiftData

enum ActivityEventType: String, Codable, CaseIterable {
    case habitCompleted, habitSkipped, todoCompleted, workoutLogged, sleepRecorded,
         bathRecorded, diaryEntry, reflectionDone, pianoPractice, runSession,
         achievementUnlocked, badgeUnlocked, streakMilestone, journalEntry

    var displayName: String {
        switch self {
        case .habitCompleted: return "習慣達成"
        case .habitSkipped: return "習慣スキップ"
        case .todoCompleted: return "TODO完了"
        case .workoutLogged: return "運動記録"
        case .sleepRecorded: return "睡眠記録"
        case .bathRecorded: return "入浴記録"
        case .diaryEntry: return "日記"
        case .reflectionDone: return "振り返り"
        case .pianoPractice: return "ピアノ練習"
        case .runSession: return "ランニング"
        case .achievementUnlocked: return "達成"
        case .badgeUnlocked: return "バッジ獲得"
        case .streakMilestone: return "連続記録"
        case .journalEntry: return "ジャーナル"
        }
    }

    var icon: String {
        switch self {
        case .habitCompleted: return "checkmark.circle.fill"
        case .habitSkipped: return "minus.circle.fill"
        case .todoCompleted: return "list.bullet.rectangle.fill"
        case .workoutLogged: return "figure.run"
        case .sleepRecorded: return "moon.fill"
        case .bathRecorded: return "drop.fill"
        case .diaryEntry: return "book.fill"
        case .reflectionDone: return "lightbulb.fill"
        case .pianoPractice: return "music.note"
        case .runSession: return "figure.run.circle.fill"
        case .achievementUnlocked: return "trophy.fill"
        case .badgeUnlocked: return "medal.fill"
        case .streakMilestone: return "flame.fill"
        case .journalEntry: return "doc.text.fill"
        }
    }

    var defaultColor: Color {
        switch self {
        case .habitCompleted: return .progressGreen
        case .habitSkipped: return .gray
        case .todoCompleted: return .turquoise
        case .workoutLogged: return .orange
        case .sleepRecorded: return .purple
        case .bathRecorded: return .blue
        case .diaryEntry: return .pink
        case .reflectionDone: return .yellow
        case .pianoPractice: return .red
        case .runSession: return .green
        case .achievementUnlocked: return .yellow
        case .badgeUnlocked: return .orange
        case .streakMilestone: return .red
        case .journalEntry: return .cyan
        }
    }
}

struct UnifiedActivityEvent: Identifiable {
    let id = UUID()
    let type: ActivityEventType
    let title: String
    let subtitle: String?
    let timestamp: Date
    let featureColor: Color
    let relatedFeatureTypes: [ActivityEventType]
    let metadata: [String: String]
    let impactScore: Int
}

enum InsightPriority: Int, Codable, Comparable {
    case low = 0, medium = 1, high = 2, urgent = 3
    static func < (lhs: InsightPriority, rhs: InsightPriority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

enum InsightCategory: String, Codable {
    case correlation, suggestion, milestone, warning, encouragement, pattern, routine

    var displayName: String {
        switch self {
        case .correlation: return "相関"
        case .suggestion: return "提案"
        case .milestone: return "節目"
        case .warning: return "注意"
        case .encouragement: return "励まし"
        case .pattern: return "傾向"
        case .routine: return "ルーティン"
        }
    }

    var icon: String {
        switch self {
        case .correlation: return "link.circle.fill"
        case .suggestion: return "lightbulb.fill"
        case .milestone: return "star.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .encouragement: return "heart.circle.fill"
        case .pattern: return "chart.line.uptrend.xyaxis"
        case .routine: return "arrow.clockwise.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .correlation: return .purple
        case .suggestion: return .turquoise
        case .milestone: return .yellow
        case .warning: return .orange
        case .encouragement: return .pink
        case .pattern: return .blue
        case .routine: return .green
        }
    }
}

struct CrossFeatureInsight: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let category: InsightCategory
    let priority: InsightPriority
    let relatedFeatures: [ActivityEventType]
    let generatedAt: Date
    let actionLabel: String?
    let actionDestination: String?
    let correlationScore: Double?
    let isDismissed: Bool
}

struct PersonalizedSuggestion: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    let icon: String
    let color: Color
    let sourceFeature: ActivityEventType
    let targetFeature: ActivityEventType
    let triggerReason: String
    let estimatedImpact: String
    let isCompleted: Bool
}

struct DailyWellnessScore {
    let date: Date
    let overallScore: Int
    let sleepScore: Int
    let activityScore: Int
    let habitScore: Int
    let mindScore: Int
    let trendDirection: TrendDirection

    enum TrendDirection: String {
        case up = "up", down = "down", flat = "flat"
        var icon: String {
            switch self { case .up: return "arrow.up.forward"; case .down: return "arrow.down.forward"; case .flat: return "arrow.right" }
        }
        var color: Color {
            switch self { case .up: return .progressGreen; case .down: return .orange; case .flat: return .gray }
        }
    }
}

struct RoutineChain: Identifiable {
    let id = UUID()
    let name: String
    let steps: [RoutineStep]
    let estimatedDurationMinutes: Int
    let optimalStartTime: DateComponents
    let benefitDescription: String
    let icon: String
    let color: Color
    var isActive: Bool
}

struct RoutineStep: Identifiable {
    let id = UUID()
    let featureType: ActivityEventType
    let name: String
    let durationMinutes: Int
    let isCompleted: Bool
    let dependsOnPrevious: Bool
    let completionHint: String?
}
