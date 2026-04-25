import Foundation

// MARK: - Legacy Codable models matching the original UserDefaults JSON format
// These are used ONLY for reading existing data during migration to SwiftData.

struct LegacyHabit: Identifiable, Codable {
    let id: UUID
    var name: String
    var emoji: String
    var color: String
    var targetDays: [Int]
    var records: [LegacyHabitRecord]
    var reminderTime: Date?
    var createdAt: Date
    var sortOrder: Int
    var memo: String?
    var achievementMessage: String?
    var skipDates: [Date]
    var isPaused: Bool
    var category: HabitCategory
}

struct LegacyHabitRecord: Identifiable, Codable {
    let id: UUID
    var habitId: UUID
    var date: Date
    var completed: Bool
    var note: String?
}

struct LegacyTodo: Identifiable, Codable {
    let id: UUID
    var title: String
    var memo: String
    var isCompleted: Bool
    var priority: TodoPriority
    var category: TodoCategory
    var dueDate: Date?
    var createdAt: Date
    var completedAt: Date?
    var subtasks: [LegacySubtask]
    var tags: [String]
}

struct LegacySubtask: Identifiable, Codable {
    let id: UUID
    var title: String
    var isCompleted: Bool
}

struct LegacyWorkoutRecord: Identifiable, Codable {
    let id: UUID
    var date: Date
    var type: WorkoutType
    var duration: Int
    var intensity: WorkoutIntensity
    var calories: Int?
    var notes: String
}

struct LegacyDiaryEntry: Identifiable, Codable {
    let id: UUID
    var date: Date
    var content: String
    var mood: Mood
    var tags: [String]
    var createdAt: Date
    var updatedAt: Date
    var photoData: [Data]
    var stamps: [LegacyDiaryStamp]
    var voiceMemoData: Data?
    var drawingData: Data?
    var location: String?
    var weather: WeatherType?
}

struct LegacyDiaryStamp: Identifiable, Codable {
    let id: UUID
    var emoji: String
    var x: Double
    var y: Double
    var scale: Double
    var rotation: Double
}

struct LegacyUserStats: Codable {
    var totalHabitsCompleted: Int
    var currentStreak: Int
    var longestStreak: Int
    var perfectWeeks: Int
    var perfectMonths: Int
    var totalPoints: Int
    var lastActiveDate: Date?
}

struct LegacyBadge: Identifiable, Codable {
    let id: UUID
    var type: BadgeType
    var unlockedAt: Date?
    var progress: Double
}

struct LegacyAchievement: Identifiable, Codable {
    let id: UUID
    var title: String
    var description: String
    var emoji: String
    var unlockedAt: Date?
    var points: Int
}

struct LegacyDailyLoginBonus: Identifiable, Codable {
    let id: UUID
    var day: Int
    var reward: Int
    var isClaimed: Bool
    var claimDate: Date?
}

struct LegacyDailyMission: Identifiable, Codable {
    let id: UUID
    var type: MissionType
    var title: String
    var description: String
    var target: Int
    var current: Int
    var reward: Int
    var isCompleted: Bool
    var completedAt: Date?
    var emoji: String
}

struct LegacyWeeklyChallenge: Identifiable, Codable {
    let id: UUID
    var title: String
    var description: String
    var type: ChallengeType
    var target: Int
    var current: Int
    var reward: Int
    var isCompleted: Bool
    var endDate: Date
    var emoji: String
}

struct LegacyHeatmapData: Identifiable, Codable {
    let id: UUID
    var date: Date
    var intensity: Int
    var completedHabits: Int
    var totalHabits: Int
}
