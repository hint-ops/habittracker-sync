import Foundation
import SwiftUI

class DataService {
    static let shared = DataService()
    private let defaults = UserDefaults.standard
    
    private let habitsKey = "habits"
    private let todosKey = "todos"
    private let workoutsKey = "workouts"
    private let mealsKey = "meals"
    private let diaryKey = "diary"
    private let userStatsKey = "userStats"
    private let badgesKey = "badges"
    private let achievementsKey = "achievements"
    private let loginBonusKey = "loginBonus"
    private let missionsKey = "missions"
    private let challengesKey = "challenges"
    private let heatmapKey = "heatmap"
    
    // MARK: - Habits (stubbed - now using SwiftData)
    func saveHabits(_ habits: [Habit]) { }
    func loadHabits() -> [Habit] { return [] }
    
    // MARK: - Todos (stubbed - now using SwiftData)
    func saveTodos(_ todos: [Todo]) { }
    func loadTodos() -> [Todo] { return [] }
    
    // MARK: - Workouts (stubbed - now using SwiftData)
    func saveWorkouts(_ workouts: [WorkoutRecord]) { }
    func loadWorkouts() -> [WorkoutRecord] { return [] }
    
    // MARK: - Meals (stubbed - type not available)
    func saveMeals(_ meals: [Any]) { }
    func loadMeals() -> [Any] { return [] }
    
    // MARK: - Diary (stubbed - now using SwiftData)
    func saveDiaryEntries(_ entries: [DiaryEntry]) { }
    func loadDiaryEntries() -> [DiaryEntry] { return [] }
    
    private let workoutPlansKey = "workoutPlans"
    private let workoutLogsKey = "workoutLogs"
    private let personalRecordsKey = "personalRecords"

    // MARK: - Workout Plans
    func saveWorkoutPlans(_ plans: [WorkoutPlan]) {
        if let data = try? JSONEncoder().encode(plans) {
            defaults.set(data, forKey: workoutPlansKey)
        }
    }

    func loadWorkoutPlans() -> [WorkoutPlan] {
        guard let data = defaults.data(forKey: workoutPlansKey) else { return [] }
        return (try? JSONDecoder().decode([WorkoutPlan].self, from: data)) ?? []
    }

    // MARK: - Workout Logs
    func saveWorkoutLogs(_ logs: [WorkoutLog]) {
        if let data = try? JSONEncoder().encode(logs) {
            defaults.set(data, forKey: workoutLogsKey)
        }
    }

    func loadWorkoutLogs() -> [WorkoutLog] {
        guard let data = defaults.data(forKey: workoutLogsKey) else { return [] }
        return (try? JSONDecoder().decode([WorkoutLog].self, from: data)) ?? []
    }

    // MARK: - Personal Records
    func savePersonalRecords(_ records: [PersonalRecord]) {
        if let data = try? JSONEncoder().encode(records) {
            defaults.set(data, forKey: personalRecordsKey)
        }
    }

    func loadPersonalRecords() -> [PersonalRecord] {
        guard let data = defaults.data(forKey: personalRecordsKey) else { return [] }
        return (try? JSONDecoder().decode([PersonalRecord].self, from: data)) ?? []
    }
    
    // MARK: - Gamification (stubbed - now using SwiftData)
    func saveUserStats(_ stats: UserStats) { }
    func loadUserStats() -> UserStats? { return nil }
    func saveBadges(_ badges: [Badge]) { }
    func loadBadges() -> [Badge] { return [] }
    func saveAchievements(_ achievements: [Achievement]) { }
    func loadAchievements() -> [Achievement] { return [] }
    
    // MARK: - Daily Login Bonus (stubbed - now using SwiftData)
    func saveLoginBonuses(_ bonuses: [DailyLoginBonus]) { }
    func loadLoginBonuses() -> [DailyLoginBonus] { return [] }
    
    // MARK: - Daily Missions (stubbed - now using SwiftData)
    func saveMissions(_ missions: [DailyMission]) { }
    func loadMissions() -> [DailyMission] { return [] }
    
    // MARK: - Weekly Challenges (stubbed - now using SwiftData)
    func saveChallenges(_ challenges: [WeeklyChallenge]) { }
    func loadChallenges() -> [WeeklyChallenge] { return [] }
    
    // MARK: - Heatmap (stubbed - now using SwiftData)
    func saveHeatmapData(_ data: [HeatmapData]) { }
    func loadHeatmapData() -> [HeatmapData] { return [] }

    // MARK: - Workout Records
    func loadWorkoutRecords() -> [WorkoutRecord] { return [] }

    // MARK: - Sleep / Bath Records
    private let sleepRecordsKey = "sleepRecords"
    private let bathRecordsKey = "bathRecords"

    func loadSleepRecords() -> [SleepRecord] {
        guard let data = defaults.data(forKey: sleepRecordsKey) else { return [] }
        return (try? JSONDecoder().decode([SleepRecord].self, from: data)) ?? []
    }

    func loadBathRecords() -> [BathRecord] {
        guard let data = defaults.data(forKey: bathRecordsKey) else { return [] }
        return (try? JSONDecoder().decode([BathRecord].self, from: data)) ?? []
    }

    // MARK: - Meal/Meditation stubbed
    func loadMealRecords() -> [Any] { return [] }
    func loadMeditationSessions() -> [Any] { return [] }

    // MARK: - Study Support
    private let coursesKey = "studyCourses"
    private let gmailTasksKey = "gmailTasks"
    private let studySessionsKey = "studySessions"
    private let studyConfigKey = "studySupportConfig"

    func saveCourses(_ courses: [Course]) {
        // Stubbed - Course is now a SwiftData @Model, persistence handled by modelContext
    }

    func loadCourses() -> [Course] {
        // Stubbed - Course is now a SwiftData @Model, loaded via @Query
        return []
    }

    func saveGmailTasks(_ tasks: [GmailTask]) {
        if let data = try? JSONEncoder().encode(tasks) {
            defaults.set(data, forKey: gmailTasksKey)
        }
    }

    func loadGmailTasks() -> [GmailTask] {
        guard let data = defaults.data(forKey: gmailTasksKey) else { return [] }
        return (try? JSONDecoder().decode([GmailTask].self, from: data)) ?? []
    }

    func saveStudySession(_ session: StudySession) {
        var sessions = loadStudySessions()
        sessions.append(session)
        if let data = try? JSONEncoder().encode(sessions) {
            defaults.set(data, forKey: studySessionsKey)
        }
    }

    func saveStudySessions(_ sessions: [StudySession]) {
        if let data = try? JSONEncoder().encode(sessions) {
            defaults.set(data, forKey: studySessionsKey)
        }
    }

    func loadStudySessions() -> [StudySession] {
        guard let data = defaults.data(forKey: studySessionsKey) else { return [] }
        return (try? JSONDecoder().decode([StudySession].self, from: data)) ?? []
    }

    func saveStudySupportConfig(_ config: StudySupportConfig) {
        if let data = try? JSONEncoder().encode(config) {
            defaults.set(data, forKey: studyConfigKey)
        }
    }

    func loadStudySupportConfig() -> StudySupportConfig {
        guard let data = defaults.data(forKey: studyConfigKey) else { return .default }
        return (try? JSONDecoder().decode(StudySupportConfig.self, from: data)) ?? .default
    }

    // MARK: - Todo helpers for Study Support
    func saveTodo(_ todo: Todo) {
        // This would integrate with the main Todo system
        // For now, it's a placeholder
    }

    // MARK: - User Activity Pattern (for SmartNotificationManager)
    private let userActivityPatternKey = "userActivityPattern"

    func saveUserActivityPattern(_ pattern: UserActivityPattern) {
        if let data = try? JSONEncoder().encode(pattern) {
            defaults.set(data, forKey: userActivityPatternKey)
        }
    }

    func loadUserActivityPattern() -> UserActivityPattern? {
        guard let data = defaults.data(forKey: userActivityPatternKey) else { return nil }
        return try? JSONDecoder().decode(UserActivityPattern.self, from: data)
    }
}
