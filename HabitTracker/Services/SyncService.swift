import Foundation
import SwiftData
import SwiftUI
import UniformTypeIdentifiers

// MARK: - DTOs (Common JSON format shared with Web)

struct HabitBackupDTO: Codable {
    let id: UUID
    let name: String
    let emoji: String
    let category: String
    let targetDays: [Int]
}

struct HabitRecordBackupDTO: Codable {
    let id: UUID
    let habitId: UUID
    let date: String // ISO date yyyy-MM-dd
    let completed: Bool
}

struct TodoBackupDTO: Codable {
    let id: UUID
    let title: String
    let isCompleted: Bool
    let priority: String
    let dueDate: String?
}

struct DiaryBackupDTO: Codable {
    let id: UUID
    let date: String // ISO date yyyy-MM-dd
    let body: String
    let moods: [String]
    let tags: [String]
}

struct ProfileBackupDTO: Codable {
    let name: String
    let emoji: String
    let tagline: String
    let xp: Int
}

struct BackupPayload: Codable {
    let version: Int
    let exportedAt: String
    let source: String
    let habits: [HabitBackupDTO]
    let records: [HabitRecordBackupDTO]
    let todos: [TodoBackupDTO]
    let diary: [DiaryBackupDTO]
    let profile: ProfileBackupDTO
    // Extended sync models (v2+)
    let runSessions: [RunSessionBackupDTO]?
    let runPlans: [RunPlanBackupDTO]?
    let pianoPlans: [PianoPlanBackupDTO]?
    let pianoPieces: [PianoPieceBackupDTO]?
    let pianoExercises: [PianoExerciseBackupDTO]?
    let pianoSteps: [PianoStepBackupDTO]?
    let pianoLogs: [PianoLogBackupDTO]?
    let mangaPlans: [MangaPlanBackupDTO]?
    let mangaVolumes: [MangaVolumeBackupDTO]?
    let mangaLogs: [MangaLogBackupDTO]?
    let bucketList: [BucketListBackupDTO]?
    let liquidContexts: [LiquidContextBackupDTO]?
    let liquidEntries: [LiquidEntryBackupDTO]?
    let secretZoneEntries: [SecretZoneEntryBackupDTO]?
    let secretZoneNotes: [SecretZoneNoteBackupDTO]?
    let workoutRecords: [WorkoutRecordBackupDTO]?
    let dailyReflections: [DailyReflectionBackupDTO]?
    let scholarshipTodos: [ScholarshipTodoBackupDTO]?
}

// MARK: - Sync Service

@MainActor
class SyncService: ObservableObject {
    static let shared = SyncService()
    private let dateFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withFullDate, .withDashSeparatorInDate]
        return f
    }()
    private let simpleDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    // MARK: - Export

    func exportToURL(modelContext: ModelContext) throws -> URL {
        let payload = try buildPayload(modelContext: modelContext)
        let data = try JSONEncoder().encode(payload)
        let filename = "habittracker_backup_\(simpleDateFormatter.string(from: Date())).json"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try data.write(to: url)
        return url
    }

    func buildPayload(modelContext: ModelContext) throws -> BackupPayload {
        let habitsFetch = FetchDescriptor<Habit>()
        let allHabits = try modelContext.fetch(habitsFetch)

        let todosFetch = FetchDescriptor<Todo>()
        let allTodos = try modelContext.fetch(todosFetch)

        let diaryFetch = FetchDescriptor<DiaryEntry>()
        let allDiary = try modelContext.fetch(diaryFetch)

        let profileFetch = FetchDescriptor<UserProfile>()
        let profiles = try modelContext.fetch(profileFetch)
        let profile = profiles.first ?? UserProfile()

        let statsFetch = FetchDescriptor<UserStats>()
        let statsArray = try modelContext.fetch(statsFetch)
        let stats = statsArray.first ?? UserStats()

        var habitDTOs: [HabitBackupDTO] = []
        var recordDTOs: [HabitRecordBackupDTO] = []

        for habit in allHabits {
            habitDTOs.append(HabitBackupDTO(
                id: habit.id,
                name: habit.name,
                emoji: habit.emoji,
                category: habit.categoryRawValue,
                targetDays: habit.targetDays
            ))
            for record in habit.records {
                recordDTOs.append(HabitRecordBackupDTO(
                    id: record.id,
                    habitId: habit.id,
                    date: simpleDateFormatter.string(from: record.date),
                    completed: record.completed
                ))
            }
        }

        let todoDTOs = allTodos.map { todo in
            TodoBackupDTO(
                id: todo.id,
                title: todo.title,
                isCompleted: todo.isCompleted,
                priority: todo.priorityRawValue,
                dueDate: todo.dueDate.map { simpleDateFormatter.string(from: $0) }
            )
        }

        let diaryDTOs = allDiary.map { entry in
            DiaryBackupDTO(
                id: entry.id,
                date: simpleDateFormatter.string(from: entry.date),
                body: entry.content,
                moods: [entry.mood.emoji],
                tags: entry.tags
            )
        }

        let profileDTO = ProfileBackupDTO(
            name: profile.name,
            emoji: profile.emojiAvatar,
            tagline: profile.tagline ?? "",
            xp: stats.totalPoints
        )

        // Extended models fetch
        let runSessions = try modelContext.fetch(FetchDescriptor<RunSession>())
        let runPlans = try modelContext.fetch(FetchDescriptor<RunningTrainingPlan>())
        let pPlans = try modelContext.fetch(FetchDescriptor<PianoPracticePlan>())
        let pPieces = try modelContext.fetch(FetchDescriptor<PianoTargetPiece>())
        let pExercises = try modelContext.fetch(FetchDescriptor<PianoBasicExercise>())
        let pSteps = try modelContext.fetch(FetchDescriptor<PianoPracticeStep>())
        let pLogs = try modelContext.fetch(FetchDescriptor<PianoDailyLog>())
        let mPlans = try modelContext.fetch(FetchDescriptor<MangaReadingPlan>())
        let mVolumes = try modelContext.fetch(FetchDescriptor<MangaVolume>())
        let mLogs = try modelContext.fetch(FetchDescriptor<MangaReadingLog>())
        let bList = try modelContext.fetch(FetchDescriptor<BucketListItem>())
        let lContexts = try modelContext.fetch(FetchDescriptor<LiquidSelfContext>())
        let lEntries = try modelContext.fetch(FetchDescriptor<LiquidSelfEntry>())
        let sEntries = try modelContext.fetch(FetchDescriptor<SecretZoneEntry>())
        let sNotes = try modelContext.fetch(FetchDescriptor<SecretZoneNote>())
        let wRecords = try modelContext.fetch(FetchDescriptor<WorkoutRecord>())
        let dReflections = try modelContext.fetch(FetchDescriptor<DailyReflection>())
        let sTodos = try modelContext.fetch(FetchDescriptor<ScholarshipTodo>())

        let runSessionDTOs = runSessions.map { s in
            RunSessionBackupDTO(
                id: s.id,
                startDate: ISO8601DateFormatter().string(from: s.startDate),
                endDate: s.endDate.map { ISO8601DateFormatter().string(from: $0) },
                duration: s.duration, totalDistance: s.totalDistance,
                elevationGain: s.elevationGain, elevationLoss: s.elevationLoss,
                calories: s.calories, avgHeartRate: s.avgHeartRate, maxHeartRate: s.maxHeartRate,
                steps: s.steps, notes: s.notes, weather: s.weather,
                activityTypeRaw: s.activityTypeRaw,
                routeData: s.routeData.flatMap { String(data: $0, encoding: .utf8) },
                splitsData: s.splitsData.flatMap { String(data: $0, encoding: .utf8) },
                updatedAt: ISO8601DateFormatter().string(from: Date())
            )
        }

        let runPlanDTOs = runPlans.map { p in
            RunPlanBackupDTO(
                id: p.id, name: p.name,
                targetDistanceMeters: p.targetDistanceMeters,
                targetDurationSeconds: p.targetDurationSeconds,
                baselineDistanceMeters: p.baselineDistanceMeters,
                baselineDurationSeconds: p.baselineDurationSeconds,
                startDate: ISO8601DateFormatter().string(from: p.startDate),
                endDate: ISO8601DateFormatter().string(from: p.endDate),
                scheduleJSON: p.scheduleJSON,
                isActive: p.isActive, isCompleted: p.isCompleted,
                currentWeek: p.currentWeek,
                updatedAt: ISO8601DateFormatter().string(from: Date())
            )
        }

        let pianoPlanDTOs = pPlans.map { PianoPlanBackupDTO(id: $0.id, name: $0.name, isActive: $0.isActive, linkedHabitId: $0.linkedHabitId, updatedAt: ISO8601DateFormatter().string(from: Date())) }
        let pianoPieceDTOs = pPieces.map { PianoPieceBackupDTO(id: $0.id, planId: $0.plan?.id ?? UUID(), title: $0.title, composer: $0.composer, difficulty: $0.difficulty, isCompleted: $0.isCompleted, order: $0.order, notes: $0.notes, targetDate: $0.targetDate.map { simpleDateFormatter.string(from: $0) }, updatedAt: ISO8601DateFormatter().string(from: Date())) }
        let pianoExerciseDTOs = pExercises.map { PianoExerciseBackupDTO(id: $0.id, planId: $0.plan?.id ?? UUID(), name: $0.name, categoryRawValue: $0.categoryRawValue, durationMinutes: $0.durationMinutes, frequencyPerWeek: $0.frequencyPerWeek, isActive: $0.isActive, order: $0.order, notes: $0.notes, updatedAt: ISO8601DateFormatter().string(from: Date())) }
        let pianoStepDTOs = pSteps.map { PianoStepBackupDTO(id: $0.id, planId: $0.plan?.id ?? UUID(), title: $0.title, descriptionText: $0.descriptionText, isCompleted: $0.isCompleted, order: $0.order, targetDate: $0.targetDate.map { simpleDateFormatter.string(from: $0) }, completedDate: $0.completedDate.map { simpleDateFormatter.string(from: $0) }, updatedAt: ISO8601DateFormatter().string(from: Date())) }
        let pianoLogDTOs = pLogs.map { PianoLogBackupDTO(id: $0.id, date: simpleDateFormatter.string(from: $0.date), exercisedItems: $0.exercisedItems, practicedPieces: $0.practicedPieces, durationMinutes: $0.durationMinutes, notes: $0.notes, isLinkedToHabit: $0.isLinkedToHabit, updatedAt: ISO8601DateFormatter().string(from: Date())) }

        let mangaPlanDTOs = mPlans.map { MangaPlanBackupDTO(id: $0.id, name: $0.name, author: $0.author, startDate: simpleDateFormatter.string(from: $0.startDate), targetEndDate: $0.targetEndDate.map { simpleDateFormatter.string(from: $0) }, isActive: $0.isActive, dailyTargetVolumes: $0.dailyTargetVolumes, linkedHabitId: $0.linkedHabitId, updatedAt: ISO8601DateFormatter().string(from: Date())) }
        let mangaVolumeDTOs = mVolumes.map { MangaVolumeBackupDTO(id: $0.id, planId: $0.plan?.id ?? UUID(), volumeNumber: $0.volumeNumber, title: $0.title, isCompleted: $0.isCompleted, completedDate: $0.completedDate.map { simpleDateFormatter.string(from: $0) }, order: $0.order, notes: $0.notes, totalEpisodes: $0.totalEpisodes, completedEpisodes: $0.completedEpisodes, updatedAt: ISO8601DateFormatter().string(from: Date())) }
        let mangaLogDTOs = mLogs.map { MangaLogBackupDTO(id: $0.id, planId: $0.plan?.id ?? UUID(), date: simpleDateFormatter.string(from: $0.date), volumeNumbers: $0.volumeNumbers, notes: $0.notes, durationMinutes: $0.durationMinutes, updatedAt: ISO8601DateFormatter().string(from: Date())) }

        let bucketListDTOs = bList.map { BucketListBackupDTO(id: $0.id, title: $0.title, details: $0.details, isCompleted: $0.isCompleted, targetDate: $0.targetDate.map { simpleDateFormatter.string(from: $0) }, completedAt: $0.completedAt.map { simpleDateFormatter.string(from: $0) }, priority: $0.priority.rawValue, category: $0.category.rawValue, updatedAt: ISO8601DateFormatter().string(from: Date())) }
        let liquidContextDTOs = lContexts.map { LiquidContextBackupDTO(id: $0.id, name: $0.name, colorHex: $0.colorHex, order: $0.order, updatedAt: ISO8601DateFormatter().string(from: Date())) }
        let liquidEntryDTOs = lEntries.map { LiquidEntryBackupDTO(id: $0.id, date: simpleDateFormatter.string(from: $0.date), contextId: $0.context?.id ?? UUID(), moodRawValue: $0.moodRawValue, energy: $0.energy, notes: $0.notes, updatedAt: ISO8601DateFormatter().string(from: Date())) }
        let secretZoneEntryDTOs = sEntries.map { SecretZoneEntryBackupDTO(id: $0.id, date: simpleDateFormatter.string(from: $0.date), title: $0.title, content: $0.content, moodRawValue: $0.moodRawValue, updatedAt: ISO8601DateFormatter().string(from: Date())) }
        let secretZoneNoteDTOs = sNotes.map { SecretZoneNoteBackupDTO(id: $0.id, entryId: $0.entry?.id ?? UUID(), content: $0.content, updatedAt: ISO8601DateFormatter().string(from: Date())) }
        let workoutRecordDTOs = wRecords.map { WorkoutRecordBackupDTO(id: $0.id, date: simpleDateFormatter.string(from: $0.date), typeRawValue: $0.typeRawValue, durationMinutes: $0.durationMinutes, calories: $0.calories, notes: $0.notes, updatedAt: ISO8601DateFormatter().string(from: Date())) }
        let dailyReflectionDTOs = dReflections.map { DailyReflectionBackupDTO(id: $0.id, date: simpleDateFormatter.string(from: $0.date), wins: $0.wins, improvements: $0.improvements, gratitude: $0.gratitude, tomorrowsGoal: $0.tomorrowsGoal, updatedAt: ISO8601DateFormatter().string(from: Date())) }
        let scholarshipTodoDTOs = sTodos.map { ScholarshipTodoBackupDTO(id: $0.id, title: $0.title, deadline: $0.deadline.map { simpleDateFormatter.string(from: $0) }, statusRawValue: $0.statusRawValue, amount: $0.amount, url: $0.url, notes: $0.notes, isCompleted: $0.isCompleted, updatedAt: ISO8601DateFormatter().string(from: Date())) }

        return BackupPayload(
            version: 2,
            exportedAt: ISO8601DateFormatter().string(from: Date()),
            source: "ios",
            habits: habitDTOs,
            records: recordDTOs,
            todos: todoDTOs,
            diary: diaryDTOs,
            profile: profileDTO,
            runSessions: runSessionDTOs,
            runPlans: runPlanDTOs,
            pianoPlans: pianoPlanDTOs,
            pianoPieces: pianoPieceDTOs,
            pianoExercises: pianoExerciseDTOs,
            pianoSteps: pianoStepDTOs,
            pianoLogs: pianoLogDTOs,
            mangaPlans: mangaPlanDTOs,
            mangaVolumes: mangaVolumeDTOs,
            mangaLogs: mangaLogDTOs,
            bucketList: bucketListDTOs,
            liquidContexts: liquidContextDTOs,
            liquidEntries: liquidEntryDTOs,
            secretZoneEntries: secretZoneEntryDTOs,
            secretZoneNotes: secretZoneNoteDTOs,
            workoutRecords: workoutRecordDTOs,
            dailyReflections: dailyReflectionDTOs,
            scholarshipTodos: scholarshipTodoDTOs
        )
    }

    // MARK: - Upload (Push to server)

    func uploadPayload(to serverURL: String, userId: String, modelContext: ModelContext) async throws {
        let payload = try buildPayload(modelContext: modelContext)
        let json = try JSONEncoder().encode(payload)

        guard let url = URL(string: "\(serverURL)/sync/\(userId)") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = json

        let (_, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
    }

    // MARK: - Import (Merge: updates existing, inserts new, never deletes local-only data)

    func importFromURL(_ url: URL, modelContext: ModelContext) throws {
        let data = try Data(contentsOf: url)
        let payload = try JSONDecoder().decode(BackupPayload.self, from: data)

        guard payload.version >= 1 else {
            throw SyncError.unsupportedVersion
        }

        // --- Load existing data ---
        let existingHabits = try modelContext.fetch(FetchDescriptor<Habit>())
        let existingRecords = try modelContext.fetch(FetchDescriptor<HabitRecord>())
        let existingTodos = try modelContext.fetch(FetchDescriptor<Todo>())
        let existingDiary = try modelContext.fetch(FetchDescriptor<DiaryEntry>())

        var habitMap: [UUID: Habit] = Dictionary(uniqueKeysWithValues: existingHabits.map { ($0.id, $0) })
        var recordMap: [UUID: HabitRecord] = Dictionary(uniqueKeysWithValues: existingRecords.map { ($0.id, $0) })
        var todoMap: [UUID: Todo] = Dictionary(uniqueKeysWithValues: existingTodos.map { ($0.id, $0) })
        var diaryMap: [UUID: DiaryEntry] = Dictionary(uniqueKeysWithValues: existingDiary.map { ($0.id, $0) })

        // --- Merge Habits ---
        for dto in payload.habits {
            if let existing = habitMap[dto.id] {
                existing.name = dto.name
                existing.emoji = dto.emoji
                existing.targetDays = dto.targetDays
                existing.categoryRawValue = dto.category
            } else {
                let habit = Habit(
                    id: dto.id,
                    name: dto.name,
                    emoji: dto.emoji,
                    color: "#45B7D1",
                    targetDays: dto.targetDays,
                    categoryRawValue: dto.category
                )
                modelContext.insert(habit)
                habitMap[dto.id] = habit
            }
        }

        // --- Merge Records ---
        for dto in payload.records {
            let date = simpleDateFormatter.date(from: dto.date) ?? Date()
            if let existing = recordMap[dto.id] {
                existing.date = date
                existing.completed = dto.completed
                if let habit = habitMap[dto.habitId] {
                    existing.habit = habit
                }
            } else {
                guard let habit = habitMap[dto.habitId] else { continue }
                let record = HabitRecord(
                    id: dto.id,
                    date: date,
                    completed: dto.completed
                )
                record.habit = habit
                modelContext.insert(record)
                recordMap[dto.id] = record
            }
        }

        // --- Merge Todos ---
        for dto in payload.todos {
            if let existing = todoMap[dto.id] {
                existing.title = dto.title
                existing.isCompleted = dto.isCompleted
                existing.priorityRawValue = dto.priority
                if dto.isCompleted && existing.completedAt == nil {
                    existing.completedAt = Date()
                }
                existing.dueDate = dto.dueDate.flatMap { simpleDateFormatter.date(from: $0) }
            } else {
                let todo = Todo(
                    id: dto.id,
                    title: dto.title,
                    memo: "",
                    priorityRawValue: dto.priority,
                    categoryRawValue: "other",
                    dueDate: dto.dueDate.flatMap { simpleDateFormatter.date(from: $0) }
                )
                if dto.isCompleted {
                    todo.isCompleted = true
                    todo.completedAt = Date()
                }
                modelContext.insert(todo)
                todoMap[dto.id] = todo
            }
        }

        // --- Merge Diary ---
        for dto in payload.diary {
            let date = simpleDateFormatter.date(from: dto.date) ?? Date()
            if let existing = diaryMap[dto.id] {
                existing.date = date
                existing.content = dto.body
                existing.tags = dto.tags
            } else {
                let entry = DiaryEntry(
                    id: dto.id,
                    date: date,
                    content: dto.body,
                    tags: dto.tags
                )
                modelContext.insert(entry)
                diaryMap[dto.id] = entry
            }
        }

        // --- Merge Profile ---
        let profileFetch = FetchDescriptor<UserProfile>()
        let existingProfiles = try modelContext.fetch(profileFetch)
        if let existing = existingProfiles.first {
            existing.name = payload.profile.name
            existing.emojiAvatar = payload.profile.emoji
            existing.tagline = payload.profile.tagline
        } else {
            let newProfile = UserProfile(
                id: UUID(),
                name: payload.profile.name,
                emojiAvatar: payload.profile.emoji,
                tagline: payload.profile.tagline
            )
            modelContext.insert(newProfile)
        }

        // --- Merge XP into UserStats ---
        let statsFetch = FetchDescriptor<UserStats>()
        let existingStats = try modelContext.fetch(statsFetch)
        if let existing = existingStats.first {
            existing.totalPoints = payload.profile.xp
        } else {
            let newStats = UserStats()
            newStats.totalPoints = payload.profile.xp
            modelContext.insert(newStats)
        }

        // --- Merge Run Sessions ---
        if let dtos = payload.runSessions {
            let existing = try modelContext.fetch(FetchDescriptor<RunSession>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.startDate = simpleDateFormatter.date(from: dto.startDate) ?? e.startDate
                    e.duration = dto.duration
                    e.totalDistance = dto.totalDistance
                    e.notes = dto.notes
                } else {
                    let s = RunSession()
                    s.id = dto.id
                    s.startDate = simpleDateFormatter.date(from: dto.startDate) ?? Date()
                    s.duration = dto.duration
                    s.totalDistance = dto.totalDistance
                    s.notes = dto.notes
                    modelContext.insert(s)
                    map[dto.id] = s
                }
            }
        }

        // --- Merge Run Plans ---
        if let dtos = payload.runPlans {
            let existing = try modelContext.fetch(FetchDescriptor<RunningTrainingPlan>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.name = dto.name
                    e.targetDistanceMeters = dto.targetDistanceMeters
                    e.isActive = dto.isActive
                } else {
                    let p = RunningTrainingPlan()
                    p.id = dto.id
                    p.name = dto.name
                    p.targetDistanceMeters = dto.targetDistanceMeters
                    p.isActive = dto.isActive
                    modelContext.insert(p)
                    map[dto.id] = p
                }
            }
        }

        // --- Merge Piano Plans ---
        if let dtos = payload.pianoPlans {
            let existing = try modelContext.fetch(FetchDescriptor<PianoPracticePlan>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.name = dto.name
                    e.isActive = dto.isActive
                } else {
                    let p = PianoPracticePlan()
                    p.id = dto.id
                    p.name = dto.name
                    p.isActive = dto.isActive
                    modelContext.insert(p)
                    map[dto.id] = p
                }
            }
        }

        // --- Merge Piano Pieces ---
        if let dtos = payload.pianoPieces {
            let existing = try modelContext.fetch(FetchDescriptor<PianoTargetPiece>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            let planMap = Dictionary(uniqueKeysWithValues: (try modelContext.fetch(FetchDescriptor<PianoPracticePlan>())).map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.title = dto.title
                    e.isCompleted = dto.isCompleted
                } else {
                    let p = PianoTargetPiece()
                    p.id = dto.id
                    p.title = dto.title
                    p.isCompleted = dto.isCompleted
                    p.plan = planMap[dto.planId]
                    modelContext.insert(p)
                    map[dto.id] = p
                }
            }
        }

        // --- Merge Piano Exercises ---
        if let dtos = payload.pianoExercises {
            let existing = try modelContext.fetch(FetchDescriptor<PianoBasicExercise>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            let planMap = Dictionary(uniqueKeysWithValues: (try modelContext.fetch(FetchDescriptor<PianoPracticePlan>())).map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.name = dto.name
                    e.isActive = dto.isActive
                } else {
                    let p = PianoBasicExercise()
                    p.id = dto.id
                    p.name = dto.name
                    p.isActive = dto.isActive
                    p.plan = planMap[dto.planId]
                    modelContext.insert(p)
                    map[dto.id] = p
                }
            }
        }

        // --- Merge Piano Steps ---
        if let dtos = payload.pianoSteps {
            let existing = try modelContext.fetch(FetchDescriptor<PianoPracticeStep>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            let planMap = Dictionary(uniqueKeysWithValues: (try modelContext.fetch(FetchDescriptor<PianoPracticePlan>())).map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.title = dto.title
                    e.isCompleted = dto.isCompleted
                } else {
                    let p = PianoPracticeStep()
                    p.id = dto.id
                    p.title = dto.title
                    p.isCompleted = dto.isCompleted
                    p.plan = planMap[dto.planId]
                    modelContext.insert(p)
                    map[dto.id] = p
                }
            }
        }

        // --- Merge Piano Logs ---
        if let dtos = payload.pianoLogs {
            let existing = try modelContext.fetch(FetchDescriptor<PianoDailyLog>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.durationMinutes = dto.durationMinutes
                    e.notes = dto.notes
                } else {
                    let p = PianoDailyLog()
                    p.id = dto.id
                    p.durationMinutes = dto.durationMinutes
                    p.notes = dto.notes
                    modelContext.insert(p)
                    map[dto.id] = p
                }
            }
        }

        // --- Merge Manga Plans ---
        if let dtos = payload.mangaPlans {
            let existing = try modelContext.fetch(FetchDescriptor<MangaReadingPlan>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.name = dto.name
                    e.isActive = dto.isActive
                } else {
                    let m = MangaReadingPlan()
                    m.id = dto.id
                    m.name = dto.name
                    m.isActive = dto.isActive
                    modelContext.insert(m)
                    map[dto.id] = m
                }
            }
        }

        // --- Merge Manga Volumes ---
        if let dtos = payload.mangaVolumes {
            let existing = try modelContext.fetch(FetchDescriptor<MangaVolume>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            let planMap = Dictionary(uniqueKeysWithValues: (try modelContext.fetch(FetchDescriptor<MangaReadingPlan>())).map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.volumeNumber = dto.volumeNumber
                    e.isCompleted = dto.isCompleted
                } else {
                    let m = MangaVolume()
                    m.id = dto.id
                    m.volumeNumber = dto.volumeNumber
                    m.isCompleted = dto.isCompleted
                    m.plan = planMap[dto.planId]
                    modelContext.insert(m)
                    map[dto.id] = m
                }
            }
        }

        // --- Merge Manga Logs ---
        if let dtos = payload.mangaLogs {
            let existing = try modelContext.fetch(FetchDescriptor<MangaReadingLog>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            let planMap = Dictionary(uniqueKeysWithValues: (try modelContext.fetch(FetchDescriptor<MangaReadingPlan>())).map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.durationMinutes = dto.durationMinutes
                    e.notes = dto.notes
                } else {
                    let m = MangaReadingLog()
                    m.id = dto.id
                    m.durationMinutes = dto.durationMinutes
                    m.notes = dto.notes
                    m.plan = planMap[dto.planId]
                    modelContext.insert(m)
                    map[dto.id] = m
                }
            }
        }

        // --- Merge Bucket List ---
        if let dtos = payload.bucketList {
            let existing = try modelContext.fetch(FetchDescriptor<BucketListItem>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.title = dto.title
                    e.isCompleted = dto.isCompleted
                } else {
                    let b = BucketListItem()
                    b.id = dto.id
                    b.title = dto.title
                    b.isCompleted = dto.isCompleted
                    modelContext.insert(b)
                    map[dto.id] = b
                }
            }
        }

        // --- Merge Liquid Contexts ---
        if let dtos = payload.liquidContexts {
            let existing = try modelContext.fetch(FetchDescriptor<LiquidSelfContext>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.name = dto.name
                    e.colorHex = dto.colorHex
                } else {
                    let l = LiquidSelfContext()
                    l.id = dto.id
                    l.name = dto.name
                    l.colorHex = dto.colorHex
                    modelContext.insert(l)
                    map[dto.id] = l
                }
            }
        }

        // --- Merge Liquid Entries ---
        if let dtos = payload.liquidEntries {
            let existing = try modelContext.fetch(FetchDescriptor<LiquidSelfEntry>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.energy = dto.energy
                    e.notes = dto.notes
                } else {
                    let l = LiquidSelfEntry()
                    l.id = dto.id
                    l.energy = dto.energy
                    l.notes = dto.notes
                    modelContext.insert(l)
                    map[dto.id] = l
                }
            }
        }

        // --- Merge Secret Zone Entries ---
        if let dtos = payload.secretZoneEntries {
            let existing = try modelContext.fetch(FetchDescriptor<SecretZoneEntry>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.title = dto.title
                    e.content = dto.content
                } else {
                    let s = SecretZoneEntry()
                    s.id = dto.id
                    s.title = dto.title
                    s.content = dto.content
                    modelContext.insert(s)
                    map[dto.id] = s
                }
            }
        }

        // --- Merge Secret Zone Notes ---
        if let dtos = payload.secretZoneNotes {
            let existing = try modelContext.fetch(FetchDescriptor<SecretZoneNote>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            let entryMap = Dictionary(uniqueKeysWithValues: (try modelContext.fetch(FetchDescriptor<SecretZoneEntry>())).map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.content = dto.content
                } else {
                    let s = SecretZoneNote()
                    s.id = dto.id
                    s.content = dto.content
                    s.entry = entryMap[dto.entryId]
                    modelContext.insert(s)
                    map[dto.id] = s
                }
            }
        }

        // --- Merge Workout Records ---
        if let dtos = payload.workoutRecords {
            let existing = try modelContext.fetch(FetchDescriptor<WorkoutRecord>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.durationMinutes = dto.durationMinutes
                    e.calories = dto.calories
                } else {
                    let w = WorkoutRecord()
                    w.id = dto.id
                    w.durationMinutes = dto.durationMinutes
                    w.calories = dto.calories
                    modelContext.insert(w)
                    map[dto.id] = w
                }
            }
        }

        // --- Merge Daily Reflections ---
        if let dtos = payload.dailyReflections {
            let existing = try modelContext.fetch(FetchDescriptor<DailyReflection>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.wins = dto.wins
                    e.improvements = dto.improvements
                    e.gratitude = dto.gratitude
                    e.tomorrowsGoal = dto.tomorrowsGoal ?? ""
                } else {
                    let d = DailyReflection()
                    d.id = dto.id
                    d.wins = dto.wins
                    d.improvements = dto.improvements
                    d.gratitude = dto.gratitude
                    d.tomorrowsGoal = dto.tomorrowsGoal ?? ""
                    modelContext.insert(d)
                    map[dto.id] = d
                }
            }
        }

        // --- Merge Scholarship Todos ---
        if let dtos = payload.scholarshipTodos {
            let existing = try modelContext.fetch(FetchDescriptor<ScholarshipTodo>())
            var map = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
            for dto in dtos {
                if let e = map[dto.id] {
                    e.title = dto.title
                    e.isCompleted = dto.isCompleted
                } else {
                    let s = ScholarshipTodo()
                    s.id = dto.id
                    s.title = dto.title
                    s.isCompleted = dto.isCompleted
                    modelContext.insert(s)
                    map[dto.id] = s
                }
            }
        }

        try modelContext.save()
    }
}

// MARK: - Extended DTOs

struct RunSessionBackupDTO: Codable {
    let id: UUID
    let startDate: String
    let endDate: String?
    let duration: Double
    let totalDistance: Double
    let elevationGain: Double
    let elevationLoss: Double
    let calories: Double
    let avgHeartRate: Double
    let maxHeartRate: Double
    let steps: Int
    let notes: String
    let weather: String
    let activityTypeRaw: String
    let routeData: String?
    let splitsData: String?
    let updatedAt: String?
}

struct RunPlanBackupDTO: Codable {
    let id: UUID
    let name: String
    let targetDistanceMeters: Double
    let targetDurationSeconds: Double
    let baselineDistanceMeters: Double
    let baselineDurationSeconds: Double
    let startDate: String?
    let endDate: String?
    let scheduleJSON: String
    let isActive: Bool
    let isCompleted: Bool
    let currentWeek: Int
    let updatedAt: String?
}

struct PianoPlanBackupDTO: Codable {
    let id: UUID
    let name: String
    let isActive: Bool
    let linkedHabitId: UUID?
    let updatedAt: String?
}

struct PianoPieceBackupDTO: Codable {
    let id: UUID
    let planId: UUID
    let title: String
    let composer: String?
    let difficulty: String?
    let isCompleted: Bool
    let order: Int
    let notes: String?
    let targetDate: String?
    let updatedAt: String?
}

struct PianoExerciseBackupDTO: Codable {
    let id: UUID
    let planId: UUID
    let name: String
    let categoryRawValue: String
    let durationMinutes: Int
    let frequencyPerWeek: Int
    let isActive: Bool
    let order: Int
    let notes: String?
    let updatedAt: String?
}

struct PianoStepBackupDTO: Codable {
    let id: UUID
    let planId: UUID
    let title: String
    let descriptionText: String?
    let isCompleted: Bool
    let order: Int
    let targetDate: String?
    let completedDate: String?
    let updatedAt: String?
}

struct PianoLogBackupDTO: Codable {
    let id: UUID
    let date: String
    let exercisedItems: [String]
    let practicedPieces: [String]
    let durationMinutes: Int
    let notes: String?
    let isLinkedToHabit: Bool
    let updatedAt: String?
}

struct MangaPlanBackupDTO: Codable {
    let id: UUID
    let name: String
    let author: String?
    let startDate: String?
    let targetEndDate: String?
    let isActive: Bool
    let dailyTargetVolumes: Int
    let linkedHabitId: UUID?
    let updatedAt: String?
}

struct MangaVolumeBackupDTO: Codable {
    let id: UUID
    let planId: UUID
    let volumeNumber: Int
    let title: String?
    let isCompleted: Bool
    let completedDate: String?
    let order: Int
    let notes: String?
    let totalEpisodes: Int
    let completedEpisodes: Int
    let updatedAt: String?
}

struct MangaLogBackupDTO: Codable {
    let id: UUID
    let planId: UUID
    let date: String
    let volumeNumbers: [Int]
    let notes: String?
    let durationMinutes: Int
    let updatedAt: String?
}

struct BucketListBackupDTO: Codable {
    let id: UUID
    let title: String
    let details: String
    let isCompleted: Bool
    let targetDate: String?
    let completedAt: String?
    let priority: String
    let category: String
    let updatedAt: String?
}

struct LiquidContextBackupDTO: Codable {
    let id: UUID
    let name: String
    let colorHex: String
    let order: Int
    let updatedAt: String?
}

struct LiquidEntryBackupDTO: Codable {
    let id: UUID
    let date: String
    let contextId: UUID
    let moodRawValue: String
    let energy: Int
    let notes: String
    let updatedAt: String?
}

struct SecretZoneEntryBackupDTO: Codable {
    let id: UUID
    let date: String
    let title: String
    let content: String
    let moodRawValue: String
    let updatedAt: String?
}

struct SecretZoneNoteBackupDTO: Codable {
    let id: UUID
    let entryId: UUID
    let content: String
    let updatedAt: String?
}

struct WorkoutRecordBackupDTO: Codable {
    let id: UUID
    let date: String
    let typeRawValue: String
    let durationMinutes: Int
    let calories: Double
    let notes: String?
    let updatedAt: String?
}

struct DailyReflectionBackupDTO: Codable {
    let id: UUID
    let date: String
    let wins: [String]
    let improvements: [String]
    let gratitude: [String]
    let tomorrowsGoal: String?
    let updatedAt: String?
}

struct ScholarshipTodoBackupDTO: Codable {
    let id: UUID
    let title: String
    let deadline: String?
    let statusRawValue: String
    let amount: Double?
    let url: String?
    let notes: String?
    let isCompleted: Bool
    let updatedAt: String?
}

enum SyncError: Error, LocalizedError {
    case unsupportedVersion
    case missingHabitReference

    var errorDescription: String? {
        switch self {
        case .unsupportedVersion:
            return "未対応のバックアップバージョンです"
        case .missingHabitReference:
            return "習慣データの参照が見つかりません"
        }
    }
}
