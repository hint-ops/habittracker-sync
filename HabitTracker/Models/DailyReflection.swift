import Foundation
import SwiftData

/// 一日の終わりの振り返りエントリ.
@Model
final class DailyReflection {
    var id: UUID
    var date: Date
    var moodRawValue: String

    /// 達成したこと（良かったこと）
    var highlights: String
    /// 改善点・うまくいかなかったこと
    var improvements: String
    /// 明日の目標
    var tomorrowGoal: String
    /// 感謝していること（任意）
    var gratitude: String

    /// 振り返り時の習慣達成状況スナップショット
    var completedHabits: Int
    var totalHabits: Int

    var createdAt: Date

    init(
        id: UUID = UUID(),
        date: Date = Calendar.current.startOfDay(for: Date()),
        moodRawValue: String = Mood.neutral.rawValue,
        highlights: String = "",
        improvements: String = "",
        tomorrowGoal: String = "",
        gratitude: String = "",
        completedHabits: Int = 0,
        totalHabits: Int = 0
    ) {
        self.id = id
        self.date = date
        self.moodRawValue = moodRawValue
        self.highlights = highlights
        self.improvements = improvements
        self.tomorrowGoal = tomorrowGoal
        self.gratitude = gratitude
        self.completedHabits = completedHabits
        self.totalHabits = totalHabits
        self.createdAt = Date()
    }

    @Transient
    var mood: Mood {
        get { Mood(rawValue: moodRawValue) ?? .neutral }
        set { moodRawValue = newValue.rawValue }
    }

    var completionRate: Double {
        totalHabits > 0 ? Double(completedHabits) / Double(totalHabits) : 0
    }
}
