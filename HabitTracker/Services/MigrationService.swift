import Foundation
import SwiftData
import SwiftUI

@MainActor
class MigrationService {
    static let shared = MigrationService()
    private let defaults = UserDefaults.standard
    private let migrationKey = "hasCompletedSwiftDataMigration"
    private let journalMigrationKey = "hasCompletedJournalMigration"

    var hasMigrated: Bool {
        defaults.bool(forKey: migrationKey)
    }

    var hasMigratedJournal: Bool {
        defaults.bool(forKey: journalMigrationKey)
    }

    func migrateIfNeeded(modelContext: ModelContext) {
        guard !hasMigrated else { return }

        print("[Migration] Starting UserDefaults → SwiftData migration...")

        migrateHabits(context: modelContext)
        migrateTodos(context: modelContext)
        migrateWorkouts(context: modelContext)
        migrateDiaryEntries(context: modelContext)
        migrateUserStats(context: modelContext)
        migrateBadges(context: modelContext)
        migrateAchievements(context: modelContext)
        migrateLoginBonuses(context: modelContext)
        migrateMissions(context: modelContext)
        migrateChallenges(context: modelContext)
        migrateHeatmapData(context: modelContext)

        do {
            try modelContext.save()
            defaults.set(true, forKey: migrationKey)
            print("[Migration] Migration completed successfully!")
        } catch {
            print("[Migration] Failed to save: \(error)")
        }
    }

    /// JournalEntry → DiaryEntry への移行（ジャーナル廃止に伴う統合）
    func migrateJournalToDiaryIfNeeded(modelContext: ModelContext) {
        guard !hasMigratedJournal else { return }

        print("[Migration] Starting Journal → Diary migration...")

        migrateJournalEntries(context: modelContext)

        do {
            try modelContext.save()
            defaults.set(true, forKey: journalMigrationKey)
            print("[Migration] Journal → Diary migration completed!")
        } catch {
            print("[Migration] Failed to save journal migration: \(error)")
        }
    }

    /// 初期時間割データの投入（初回のみ）
    private let defaultCoursesKey = "hasInsertedDefaultCourses"

    func insertDefaultCoursesIfNeeded(modelContext: ModelContext) {
        guard !defaults.bool(forKey: defaultCoursesKey) else { return }

        print("[Migration] Inserting default courses...")

        // Check if courses already exist
        let descriptor = FetchDescriptor<Course>()
        if let existing = try? modelContext.fetch(descriptor), !existing.isEmpty {
            print("[Migration] Courses already exist, skipping default insertion")
            defaults.set(true, forKey: defaultCoursesKey)
            return
        }

        // Insert default courses from the image
        let defaultCourses = DefaultCourseData.createDefaultCourses()
        for course in defaultCourses {
            modelContext.insert(course)
        }

        do {
            try modelContext.save()
            defaults.set(true, forKey: defaultCoursesKey)
            print("[Migration] Inserted \(defaultCourses.count) default courses")
        } catch {
            print("[Migration] Failed to insert default courses: \(error)")
        }
    }
    
    // MARK: - Habits
    private func migrateHabits(context: ModelContext) {
        guard let data = defaults.data(forKey: "habits"),
              let legacyHabits = try? JSONDecoder().decode([LegacyHabit].self, from: data) else {
            print("[Migration] No habits to migrate")
            return
        }
        
        for legacy in legacyHabits {
            let habit = Habit(
                id: legacy.id,
                name: legacy.name,
                emoji: legacy.emoji,
                color: legacy.color,
                targetDays: legacy.targetDays,
                reminderTime: legacy.reminderTime,
                sortOrder: legacy.sortOrder,
                memo: legacy.memo,
                achievementMessage: legacy.achievementMessage,
                skipDates: legacy.skipDates,
                isPaused: legacy.isPaused,
                categoryRawValue: legacy.category.rawValue
            )
            habit.createdAt = legacy.createdAt
            context.insert(habit)
            
            for legacyRecord in legacy.records {
                let record = HabitRecord(
                    id: legacyRecord.id,
                    date: legacyRecord.date,
                    completed: legacyRecord.completed,
                    note: legacyRecord.note
                )
                record.habit = habit
                context.insert(record)
            }
        }
        print("[Migration] Migrated \(legacyHabits.count) habits")
    }
    
    // MARK: - Todos
    private func migrateTodos(context: ModelContext) {
        guard let data = defaults.data(forKey: "todos"),
              let legacyTodos = try? JSONDecoder().decode([LegacyTodo].self, from: data) else {
            print("[Migration] No todos to migrate")
            return
        }
        
        for legacy in legacyTodos {
            let todo = Todo(
                id: legacy.id,
                title: legacy.title,
                memo: legacy.memo,
                priorityRawValue: legacy.priority.rawValue,
                categoryRawValue: legacy.category.rawValue,
                dueDate: legacy.dueDate
            )
            todo.isCompleted = legacy.isCompleted
            todo.createdAt = legacy.createdAt
            todo.completedAt = legacy.completedAt
            todo.tags = legacy.tags
            context.insert(todo)
            
            for legacySub in legacy.subtasks {
                let subtask = Subtask(
                    id: legacySub.id,
                    title: legacySub.title,
                    isCompleted: legacySub.isCompleted
                )
                subtask.todo = todo
                context.insert(subtask)
            }
        }
        print("[Migration] Migrated \(legacyTodos.count) todos")
    }
    
    // MARK: - Workouts
    private func migrateWorkouts(context: ModelContext) {
        guard let data = defaults.data(forKey: "workouts"),
              let legacyWorkouts = try? JSONDecoder().decode([LegacyWorkoutRecord].self, from: data) else {
            print("[Migration] No workouts to migrate")
            return
        }
        
        for legacy in legacyWorkouts {
            let workout = WorkoutRecord(
                id: legacy.id,
                date: legacy.date,
                typeRawValue: legacy.type.rawValue,
                duration: legacy.duration,
                intensityRawValue: legacy.intensity.rawValue,
                calories: legacy.calories,
                notes: legacy.notes
            )
            context.insert(workout)
        }
        print("[Migration] Migrated \(legacyWorkouts.count) workouts")
    }
    
    // MARK: - Diary Entries
    private func migrateDiaryEntries(context: ModelContext) {
        guard let data = defaults.data(forKey: "diary"),
              let legacyEntries = try? JSONDecoder().decode([LegacyDiaryEntry].self, from: data) else {
            print("[Migration] No diary entries to migrate")
            return
        }
        
        for legacy in legacyEntries {
            let entry = DiaryEntry(
                id: legacy.id,
                date: legacy.date,
                content: legacy.content,
                moodRawValue: legacy.mood.rawValue,
                tags: legacy.tags,
                photoData: legacy.photoData
            )
            entry.createdAt = legacy.createdAt
            entry.updatedAt = legacy.updatedAt
            entry.voiceMemoData = legacy.voiceMemoData
            entry.drawingData = legacy.drawingData
            entry.location = legacy.location
            entry.weatherRawValue = legacy.weather?.rawValue
            context.insert(entry)
            
            for legacyStamp in legacy.stamps {
                let stamp = DiaryStamp(
                    id: legacyStamp.id,
                    emoji: legacyStamp.emoji,
                    x: legacyStamp.x,
                    y: legacyStamp.y,
                    scale: legacyStamp.scale,
                    rotation: legacyStamp.rotation
                )
                stamp.entry = entry
                context.insert(stamp)
            }
        }
        print("[Migration] Migrated \(legacyEntries.count) diary entries")
    }
    
    // MARK: - User Stats
    private func migrateUserStats(context: ModelContext) {
        guard let data = defaults.data(forKey: "userStats"),
              let legacy = try? JSONDecoder().decode(LegacyUserStats.self, from: data) else {
            print("[Migration] No user stats to migrate")
            return
        }
        
        let stats = UserStats()
        stats.totalHabitsCompleted = legacy.totalHabitsCompleted
        stats.currentStreak = legacy.currentStreak
        stats.longestStreak = legacy.longestStreak
        stats.perfectWeeks = legacy.perfectWeeks
        stats.perfectMonths = legacy.perfectMonths
        stats.totalPoints = legacy.totalPoints
        stats.lastActiveDate = legacy.lastActiveDate
        context.insert(stats)
        print("[Migration] Migrated user stats")
    }
    
    // MARK: - Badges
    private func migrateBadges(context: ModelContext) {
        guard let data = defaults.data(forKey: "badges"),
              let legacyBadges = try? JSONDecoder().decode([LegacyBadge].self, from: data) else {
            print("[Migration] No badges to migrate")
            return
        }
        
        for legacy in legacyBadges {
            let badge = Badge(
                typeRawValue: legacy.type.rawValue,
                progress: legacy.progress
            )
            badge.id = legacy.id
            badge.unlockedAt = legacy.unlockedAt
            context.insert(badge)
        }
        print("[Migration] Migrated \(legacyBadges.count) badges")
    }
    
    // MARK: - Achievements
    private func migrateAchievements(context: ModelContext) {
        guard let data = defaults.data(forKey: "achievements"),
              let legacyAchievements = try? JSONDecoder().decode([LegacyAchievement].self, from: data) else {
            print("[Migration] No achievements to migrate")
            return
        }
        
        for legacy in legacyAchievements {
            let achievement = Achievement(
                id: legacy.id,
                title: legacy.title,
                detailDescription: legacy.description,
                emoji: legacy.emoji,
                unlockedAt: legacy.unlockedAt,
                points: legacy.points
            )
            context.insert(achievement)
        }
        print("[Migration] Migrated \(legacyAchievements.count) achievements")
    }
    
    // MARK: - Login Bonuses
    private func migrateLoginBonuses(context: ModelContext) {
        guard let data = defaults.data(forKey: "loginBonus"),
              let legacyBonuses = try? JSONDecoder().decode([LegacyDailyLoginBonus].self, from: data) else {
            print("[Migration] No login bonuses to migrate")
            return
        }
        
        for legacy in legacyBonuses {
            let bonus = DailyLoginBonus(
                id: legacy.id,
                day: legacy.day,
                reward: legacy.reward,
                isClaimed: legacy.isClaimed,
                claimDate: legacy.claimDate
            )
            context.insert(bonus)
        }
        print("[Migration] Migrated \(legacyBonuses.count) login bonuses")
    }
    
    // MARK: - Daily Missions
    private func migrateMissions(context: ModelContext) {
        guard let data = defaults.data(forKey: "missions"),
              let legacyMissions = try? JSONDecoder().decode([LegacyDailyMission].self, from: data) else {
            print("[Migration] No missions to migrate")
            return
        }
        
        for legacy in legacyMissions {
            let mission = DailyMission(
                id: legacy.id,
                typeRawValue: legacy.type.rawValue,
                title: legacy.title,
                detailDescription: legacy.description,
                target: legacy.target,
                current: legacy.current,
                reward: legacy.reward,
                isCompleted: legacy.isCompleted,
                completedAt: legacy.completedAt,
                emoji: legacy.emoji
            )
            context.insert(mission)
        }
        print("[Migration] Migrated \(legacyMissions.count) missions")
    }
    
    // MARK: - Weekly Challenges
    private func migrateChallenges(context: ModelContext) {
        guard let data = defaults.data(forKey: "challenges"),
              let legacyChallenges = try? JSONDecoder().decode([LegacyWeeklyChallenge].self, from: data) else {
            print("[Migration] No challenges to migrate")
            return
        }
        
        for legacy in legacyChallenges {
            let challenge = WeeklyChallenge(
                id: legacy.id,
                title: legacy.title,
                detailDescription: legacy.description,
                typeRawValue: legacy.type.rawValue,
                target: legacy.target,
                current: legacy.current,
                reward: legacy.reward,
                isCompleted: legacy.isCompleted,
                endDate: legacy.endDate,
                emoji: legacy.emoji
            )
            context.insert(challenge)
        }
        print("[Migration] Migrated \(legacyChallenges.count) challenges")
    }
    
    // MARK: - Heatmap Data
    private func migrateHeatmapData(context: ModelContext) {
        guard let data = defaults.data(forKey: "heatmap"),
              let legacyHeatmap = try? JSONDecoder().decode([LegacyHeatmapData].self, from: data) else {
            print("[Migration] No heatmap data to migrate")
            return
        }
        
        for legacy in legacyHeatmap {
            let heatmap = HeatmapData(
                id: legacy.id,
                date: legacy.date,
                intensity: legacy.intensity,
                completedHabits: legacy.completedHabits,
                totalHabits: legacy.totalHabits
            )
            context.insert(heatmap)
        }
        print("[Migration] Migrated \(legacyHeatmap.count) heatmap entries")
    }

    // MARK: - Journal → Diary Migration
    private func migrateJournalEntries(context: ModelContext) {
        let descriptor = FetchDescriptor<JournalEntry>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        guard let journalEntries = try? context.fetch(descriptor), !journalEntries.isEmpty else {
            print("[Migration] No journal entries to migrate")
            return
        }

        let calendar = Calendar.current

        for journal in journalEntries {
            let dayStart = calendar.startOfDay(for: journal.date)
            let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? journal.date

            // 同日の既存日記を検索
            let diaryDescriptor = FetchDescriptor<DiaryEntry>(
                predicate: #Predicate { $0.date >= dayStart && $0.date < dayEnd }
            )
            let existingDiaries = (try? context.fetch(diaryDescriptor)) ?? []

            // JournalMood → Mood の変換
            let mood = mapJournalMoodToMood(journal.mood)

            // コンテンツの構築
            var contentLines: [String] = []
            contentLines.append("【旧ジャーナル】\(journal.title)")
            contentLines.append("")
            contentLines.append(journal.content)

            if !journal.aiSummary.isEmpty {
                contentLines.append("")
                contentLines.append("【AI要約】")
                contentLines.append(journal.aiSummary)
            }

            let migratedContent = contentLines.joined(separator: "\n")

            if let existingDiary = existingDiaries.first {
                // 既存の日記がある場合は末尾に追記
                existingDiary.content += "\n\n---\n\n" + migratedContent
                // タグをマージ
                let mergedTags = Array(Set(existingDiary.tags + journal.tags))
                existingDiary.tags = mergedTags
                existingDiary.updatedAt = Date()
                print("[Migration] Appended journal '\(journal.title)' to existing diary on \(dayStart)")
            } else {
                // 新規日記を作成
                let newEntry = DiaryEntry(
                    id: journal.id,
                    date: journal.date,
                    content: migratedContent,
                    moodRawValue: mood.rawValue,
                    tags: journal.tags,
                    photoData: []
                )
                newEntry.createdAt = journal.createdAt
                newEntry.updatedAt = journal.updatedAt
                context.insert(newEntry)
                print("[Migration] Created new diary from journal '\(journal.title)' on \(dayStart)")
            }
        }

        print("[Migration] Migrated \(journalEntries.count) journal entries to diary")
    }

    private func mapJournalMoodToMood(_ journalMood: JournalMood) -> Mood {
        switch journalMood {
        case .great: return .amazing
        case .good: return .good
        case .neutral: return .neutral
        case .low: return .bad
        case .bad: return .terrible
        }
    }
}
