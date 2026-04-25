import Foundation
import SwiftUI
import SwiftData

@MainActor
class HabitsViewModel: ObservableObject {
    @Published var habits: [Habit] = []
    @Published var selectedDate: Date = Date()
    
    var modelContext: ModelContext?
    
    func setup(context: ModelContext) {
        guard modelContext == nil else { return }
        modelContext = context
        loadHabits()
        observeWorkoutLogs()
    }

    private func observeWorkoutLogs() {
        NotificationCenter.default.addObserver(
            forName: .workoutLogged, object: nil, queue: .main
        ) { [weak self] note in
            guard let self else { return }
            guard let raw = note.userInfo?["type"] as? String,
                  let type = WorkoutType(rawValue: raw) else { return }
            let date = (note.userInfo?["date"] as? Date) ?? Date()
            Task { @MainActor in
                self.autoCompleteFromWorkout(type: type, on: date)
            }
        }
    }
    
    func loadHabits() {
        guard let modelContext else { return }
        let descriptor = FetchDescriptor<Habit>(sortBy: [SortDescriptor(\.sortOrder)])
        habits = (try? modelContext.fetch(descriptor)) ?? []
    }
    
    func saveHabits() {
        try? modelContext?.save()
        loadHabits()
    }
    
    func addHabit(name: String, emoji: String, color: String, targetDays: [Int]) {
        addHabit(name: name, emoji: emoji, color: color, targetDays: targetDays,
                 category: .other, reminderTime: nil, memo: nil)
    }

    func addHabit(name: String, emoji: String, color: String, targetDays: [Int],
                  category: HabitCategory, reminderTime: Date?, memo: String?,
                  moment: HabitMoment = .anytime, weeklyGoal: Int = 0) {
        guard let modelContext else { return }
        let newHabit = Habit(
            name: name, emoji: emoji, color: color, targetDays: targetDays,
            reminderTime: reminderTime,
            memo: memo,
            categoryRawValue: category.rawValue
        )
        newHabit.momentRawValue = moment.rawValue
        newHabit.weeklyGoal = weeklyGoal
        modelContext.insert(newHabit)
        saveHabits()
        syncReminder(for: newHabit)
        WidgetDataService.shared.refresh(habits: habits)
        WiFiSyncService.shared.schedulePush(context: modelContext)
    }

    /// Draftから新規作成 (schedule/icon/workout連携含む)
    func addHabit(from draft: HabitDraft) {
        guard let modelContext else { return }
        let h = Habit(
            name: draft.name,
            emoji: draft.emoji,
            color: draft.color.rawValue,
            targetDays: draft.targetDays,
            reminderTime: draft.reminderTime,
            memo: draft.memo.isEmpty ? nil : draft.memo,
            isPaused: draft.isPaused,
            categoryRawValue: draft.category.rawValue
        )
        applyDraft(draft, to: h)
        modelContext.insert(h)
        saveHabits()
        syncReminder(for: h)
        WidgetDataService.shared.refresh(habits: habits)
        WiFiSyncService.shared.schedulePush(context: modelContext)
    }

    func updateHabit(_ habit: Habit, name: String, emoji: String, targetDays: [Int]) {
        habit.name = name
        habit.emoji = emoji
        habit.targetDays = targetDays
        saveHabits()
        syncReminder(for: habit)
        WidgetDataService.shared.refresh(habits: habits)
        WiFiSyncService.shared.schedulePush(context: modelContext!)
    }

    func updateHabit(_ habit: Habit, from draft: HabitDraft) {
        applyDraft(draft, to: habit)
        saveHabits()
        syncReminder(for: habit)
        WidgetDataService.shared.refresh(habits: habits)
        WiFiSyncService.shared.schedulePush(context: modelContext!)
    }

    private func applyDraft(_ draft: HabitDraft, to h: Habit) {
        h.name = draft.name
        h.emoji = draft.emoji
        h.sfSymbolName = draft.sfSymbolName
        h.iconType = draft.iconType
        h.color = draft.color.rawValue
        h.categoryRawValue = draft.category.rawValue
        h.moment = draft.moment
        h.weeklyGoal = draft.weeklyGoal
        h.scheduleType = draft.scheduleType
        h.targetDays = draft.targetDays
        h.specificDates = draft.specificDates
        h.intervalDays = draft.intervalDays
        h.intervalAnchor = draft.intervalAnchor
        h.frequencyCount = draft.frequencyCount
        h.frequencyPeriod = draft.frequencyPeriod
        h.monthlyWeekdaySlots = draft.monthlyWeekdaySlots
        h.additionalDates = draft.additionalDates
        h.excludedDates = draft.excludedDates
        h.linkedWorkoutType = draft.linkedWorkoutType
        h.reminderTime = draft.reminderTime
        h.memo = draft.memo.isEmpty ? nil : draft.memo
        h.isPaused = draft.isPaused
    }

    func deleteHabit(_ habit: Habit) {
        NotificationService.shared.cancelHabitNotification(habitId: habit.id)
        modelContext?.delete(habit)
        saveHabits()
        WidgetDataService.shared.refresh(habits: habits)
        if let modelContext {
            WiFiSyncService.shared.schedulePush(context: modelContext)
        }
    }

    private func syncReminder(for habit: Habit) {
        NotificationService.shared.cancelHabitNotification(habitId: habit.id)
        guard !habit.isPaused, let time = habit.reminderTime else { return }
        let comps = Calendar.current.dateComponents([.hour, .minute], from: time)
        guard let hour = comps.hour, let minute = comps.minute else { return }
        NotificationService.shared.scheduleHabitReminder(
            habitId: habit.id, name: habit.name, emoji: habit.emoji,
            hour: hour, minute: minute
        )
    }
    
    func toggleHabitCompletion(_ habit: Habit) {
        guard let modelContext else { return }
        
        let today = Calendar.current.startOfDay(for: Date())
        let existingRecord = habit.records.first { record in
            Calendar.current.isDate(record.date, inSameDayAs: today)
        }
        
        if let existingRecord {
            existingRecord.completed.toggle()
        } else {
            let newRecord = HabitRecord(date: today, completed: true)
            newRecord.habit = habit
            modelContext.insert(newRecord)
        }
        
        saveHabits()
        WidgetDataService.shared.refresh(habits: habits)
        WiFiSyncService.shared.schedulePush(context: modelContext)
        
        // Haptic feedback
        let impactMed = UIImpactFeedbackGenerator(style: .medium)
        impactMed.impactOccurred()
    }
    
    func isHabitCompletedToday(_ habit: Habit) -> Bool {
        return habit.isCompletedToday()
    }
    
    var todayHabits: [Habit] {
        return habits
            .filter { $0.isTargetDay(on: selectedDate) && !$0.isPaused }
            .sorted { $0.sortOrder < $1.sortOrder }
    }

    /// 全習慣 (並び順基準). 習慣の編集や管理用.
    var allHabits: [Habit] {
        habits.sorted { $0.sortOrder < $1.sortOrder }
    }

    /// モーメント別にグルーピング (朝/昼/夜/いつでも)
    func habitsByMoment(in source: [Habit]) -> [(moment: HabitMoment, habits: [Habit])] {
        let grouped = Dictionary(grouping: source, by: { $0.moment })
        return HabitMoment.allCases
            .compactMap { m -> (HabitMoment, [Habit])? in
                guard let hs = grouped[m], !hs.isEmpty else { return nil }
                return (m, hs.sorted { $0.sortOrder < $1.sortOrder })
            }
    }

    /// 今日の完了件数
    var todayCompletedCount: Int {
        todayHabits.filter { $0.isCompletedToday() }.count
    }

    /// 今日の残り件数
    var todayRemainingCount: Int {
        todayHabits.count - todayCompletedCount
    }

    /// 全期間の完了記録数
    var totalCompletions: Int {
        habits.flatMap(\.records).filter(\.completed).count
    }
    
    func moveHabit(from source: IndexSet, to destination: Int) {
        var reordered = habits.sorted { $0.sortOrder < $1.sortOrder }
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, habit) in reordered.enumerated() {
            habit.sortOrder = index
        }
        saveHabits()
    }
    
    /// 運動記録と連携している習慣を今日完了にする
    func autoCompleteFromWorkout(type: WorkoutType, on date: Date = Date()) {
        let matched = habits.filter { !$0.isPaused && $0.linkedWorkoutType == type }
        guard !matched.isEmpty else { return }
        let day = Calendar.current.startOfDay(for: date)
        for habit in matched {
            let already = habit.records.contains {
                Calendar.current.isDate($0.date, inSameDayAs: day) && $0.completed
            }
            if already { continue }
            let rec = HabitRecord(date: day, completed: true)
            rec.habit = habit
            modelContext?.insert(rec)
        }
        saveHabits()
        WidgetDataService.shared.refresh(habits: habits)
    }

    func useSafeDay(_ habit: Habit, for date: Date = Date()) {
        guard habit.canUseSafeDay(on: date) else { return }
        let day = Calendar.current.startOfDay(for: date)
        habit.safeDates.append(day)
        saveHabits()
        WidgetDataService.shared.refresh(habits: habits)
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.success)
    }

    func toggleHabitPause(_ habit: Habit) {
        habit.isPaused.toggle()
        saveHabits()
    }
    
    func getAchievementMessage(for habit: Habit) -> String {
        if let customMessage = habit.achievementMessage, !customMessage.isEmpty {
            return customMessage
        }
        let defaultMessages = [
            "お疲れ様！素晴らしい達成です！",
            "よく頑張りました！この調子で！",
            "すごい！継続は力なり！",
            "完璧！自信を持って次へ！",
            "素晴らしい！習慣が身についています！"
        ]
        return defaultMessages.randomElement() ?? "達成おめでとう！"
    }
    
    var completionRate: Double {
        guard !todayHabits.isEmpty else { return 0 }
        let completed = todayHabits.filter { isHabitCompletedToday($0) }.count
        return Double(completed) / Double(todayHabits.count)
    }
}
