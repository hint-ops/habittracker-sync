import Foundation
import EventKit
import UserNotifications

@MainActor
class CalendarService: ObservableObject {
    static let shared = CalendarService()
    
    private let eventStore = EKEventStore()
    @Published var calendarAccessGranted = false
    @Published var selectedDate: Date = Date()
    @Published var events: [EKEvent] = []
    @Published var todayEvents: [EKEvent] = []
    
    // MARK: - Calendar Permission
    func requestCalendarAccess() async -> Bool {
        do {
            let granted = try await eventStore.requestFullAccessToEvents()
            calendarAccessGranted = granted
            if granted {
                loadTodayEvents()
                loadEvents(for: selectedDate)
            }
            return granted
        } catch {
            print("[Calendar] Access error: \(error)")
            return false
        }
    }
    
    // MARK: - Load Events for Any Date
    func loadEvents(for date: Date) {
        guard calendarAccessGranted else { return }
        let cal = Calendar.current
        let start = cal.startOfDay(for: date)
        let end = cal.date(byAdding: .day, value: 1, to: start)!
        
        let predicate = eventStore.predicateForEvents(withStart: start, end: end, calendars: nil)
        events = eventStore.events(matching: predicate).sorted { $0.startDate < $1.startDate }
    }
    
    // MARK: - Load Today's Events
    func loadTodayEvents() {
        guard calendarAccessGranted else { return }
        let cal = Calendar.current
        let start = cal.startOfDay(for: Date())
        let end = cal.date(byAdding: .day, value: 1, to: start)!
        
        let predicate = eventStore.predicateForEvents(withStart: start, end: end, calendars: nil)
        todayEvents = eventStore.events(matching: predicate).sorted { $0.startDate < $1.startDate }
    }
    
    // MARK: - Load Week Events (for calendar strip)
    func loadWeekEvents(around date: Date) -> [Date: Int] {
        guard calendarAccessGranted else { return [:] }
        let cal = Calendar.current
        let start = cal.date(byAdding: .day, value: -3, to: cal.startOfDay(for: date))!
        let end = cal.date(byAdding: .day, value: 4, to: cal.startOfDay(for: date))!
        
        let predicate = eventStore.predicateForEvents(withStart: start, end: end, calendars: nil)
        let allEvents = eventStore.events(matching: predicate)
        
        var counts: [Date: Int] = [:]
        for event in allEvents {
            let day = cal.startOfDay(for: event.startDate)
            counts[day, default: 0] += 1
        }
        return counts
    }
    
    // MARK: - Add TODO to Calendar
    func addTodoToCalendar(title: String, dueDate: Date, notes: String? = nil) -> Bool {
        guard calendarAccessGranted else { return false }
        
        let event = EKEvent(eventStore: eventStore)
        event.title = "📋 \(title)"
        event.startDate = dueDate
        event.endDate = Calendar.current.date(byAdding: .hour, value: 1, to: dueDate)
        event.notes = notes
        event.calendar = eventStore.defaultCalendarForNewEvents
        
        // Add alert 30 min before
        event.addAlarm(EKAlarm(relativeOffset: -1800))
        
        do {
            try eventStore.save(event, span: .thisEvent)
            return true
        } catch {
            print("[Calendar] Save error: \(error)")
            return false
        }
    }
    
    // MARK: - Add Habit Reminder to Calendar
    func addHabitReminderToCalendar(habitName: String, emoji: String, time: Date) -> Bool {
        guard calendarAccessGranted else { return false }
        
        let event = EKEvent(eventStore: eventStore)
        event.title = "\(emoji) \(habitName)"
        event.startDate = time
        event.endDate = Calendar.current.date(byAdding: .minute, value: 15, to: time)
        event.calendar = eventStore.defaultCalendarForNewEvents
        event.addAlarm(EKAlarm(relativeOffset: 0))
        
        do {
            try eventStore.save(event, span: .thisEvent)
            return true
        } catch {
            print("[Calendar] Save error: \(error)")
            return false
        }
    }
}

// MARK: - Notification Service
class NotificationService {
    static let shared = NotificationService()

    // MARK: - Identifier prefixes
    private static let todoPrefix = "todo-"
    private static let todoBeforePrefix = "todoBefore-"
    private static let todoDaystartPrefix = "todoDayStart-"
    private static let todoOverduePrefix = "todoOverdue-"
    private static let todoRecurringPrefix = "todoRecurring-"
    private static let habitPrefix = "habit-"
    private static let morningSummaryId = "morning-summary"
    private static let bedtimeReminderId = "bedtime-reminder"
    
    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
            return granted
        } catch {
            print("[Notification] Permission error: \(error)")
            return false
        }
    }

    // MARK: - Schedule TODO Reminder (legacy simple API)
    func scheduleTodoReminder(todoId: UUID, title: String, dueDate: Date, minutesBefore: Int = 30) {
        cancelTodoNotification(todoId: todoId)
        scheduleDateTimeReminder(todoId: todoId, title: title, dueDate: dueDate, minutesBefore: minutesBefore)
    }

    // MARK: - Schedule Todo based on mode
    /// Todoの期限モードに応じて適切な通知をまとめてスケジュールする.
    func scheduleTodo(todoId: UUID, title: String,
                      dueDate: Date?, mode: TodoDueDateMode,
                      minutesBefore: Int = 30,
                      priority: TodoPriority = .medium) {
        cancelTodoNotification(todoId: todoId)
        guard let dueDate else { return }
        switch mode {
        case .none:
            break
        case .dateTime:
            scheduleDateTimeReminder(todoId: todoId, title: title, dueDate: dueDate, minutesBefore: minutesBefore)
            // 期限日朝にも通知
            if let dayStart = Calendar.current.date(bySettingHour: 8, minute: 30, second: 0, of: dueDate),
               dayStart < dueDate {
                scheduleOneShot(identifier: Self.todoDaystartPrefix + todoId.uuidString,
                                 title: "📋 今日やること",
                                 body: "\(title) の期限日です",
                                 at: dayStart)
            }
            // 期限切れお節介通知（期限後2時間）
            scheduleOverdueNag(todoId: todoId, title: title, dueDate: dueDate)
            // 高優先度は追加で煽り通知（期限30分前）
            if priority == .high {
                scheduleUrgentReminder(todoId: todoId, title: title, dueDate: dueDate)
            }
        case .allDay:
            // 当日朝8:30 に通知
            let dayStart = Calendar.current.date(bySettingHour: 8, minute: 30, second: 0, of: dueDate) ?? dueDate
            scheduleOneShot(identifier: Self.todoDaystartPrefix + todoId.uuidString,
                             title: "📋 今日の予定",
                             body: title,
                             at: dayStart)
        case .dailyRecurring:
            // 毎日その時刻に通知
            let comps = Calendar.current.dateComponents([.hour, .minute], from: dueDate)
            scheduleRecurringDaily(identifier: Self.todoRecurringPrefix + todoId.uuidString,
                                    title: "📋 TODO リマインダー",
                                    body: title,
                                    hour: comps.hour ?? 9, minute: comps.minute ?? 0)
        }
    }

    private func scheduleDateTimeReminder(todoId: UUID, title: String, dueDate: Date, minutesBefore: Int) {
        let triggerDate = Calendar.current.date(byAdding: .minute, value: -minutesBefore, to: dueDate) ?? dueDate
        guard triggerDate > Date() else { return }
        let bodyText: String
        if minutesBefore == 0 {
            bodyText = title
        } else {
            bodyText = "\(title) (期限まであと\(minutesBefore)分)"
        }
        scheduleOneShot(identifier: Self.todoBeforePrefix + todoId.uuidString,
                         title: "📋 TODO リマインダー",
                         body: bodyText,
                         at: triggerDate)
    }

    private func scheduleOneShot(identifier: String, title: String, body: String, at date: Date) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func scheduleRecurringDaily(identifier: String, title: String, body: String, hour: Int, minute: Int) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
    
    // MARK: - Schedule Habit Reminder (daily repeating)
    func scheduleHabitReminder(habitId: UUID, name: String, emoji: String, hour: Int, minute: Int) {
        let content = UNMutableNotificationContent()
        content.title = "\(emoji) 習慣リマインダー"
        content.body = "\(name) の時間です！"
        content.sound = .default
        
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(identifier: "habit-\(habitId.uuidString)", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
    
    // MARK: - Morning Summary
    func scheduleMorningSummary(hour: Int = 8, minute: Int = 0, todoCount: Int, habitCount: Int) {
        let content = UNMutableNotificationContent()
        content.title = "🌅 おはようございます！"
        content.body = "今日のTODO: \(todoCount)件 / 習慣: \(habitCount)件"
        content.sound = .default
        
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(identifier: "morning-summary", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
    
    // MARK: - Bedtime / Sleep Reminder
    /// 就寝前の睡眠記録促しを毎日スケジュールする.
    func scheduleBedtimeReminder(hour: Int, minute: Int) {
        cancelBedtimeReminder()
        scheduleRecurringDaily(identifier: Self.bedtimeReminderId,
                                title: "😴 おやすみ前に",
                                body: "今日の睡眠記録を残しておきましょう",
                                hour: hour, minute: minute)
    }

    func cancelBedtimeReminder() {
        cancelNotification(id: Self.bedtimeReminderId)
    }

    func cancelMorningSummary() {
        cancelNotification(id: Self.morningSummaryId)
    }

    // MARK: - Cancel
    func cancelNotification(id: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }
    
    func cancelTodoNotification(todoId: UUID) {
        let suffix = todoId.uuidString
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [
            Self.todoPrefix + suffix,
            Self.todoBeforePrefix + suffix,
            Self.todoDaystartPrefix + suffix,
            Self.todoOverduePrefix + suffix,
            Self.todoRecurringPrefix + suffix,
            Self.todoUrgentPrefix + suffix
        ])
    }
    
    func cancelHabitNotification(habitId: UUID) {
        cancelNotification(id: Self.habitPrefix + habitId.uuidString)
    }
    
    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    // MARK: - Smart TODO Reminders (おせっかい通知)
    private static let todoEveningSummaryId = "todo-evening-summary"
    private static let todoUrgentPrefix = "todoUrgent-"

    /// 夕方（20:00）に未完了TODOの残り件数を通知.
    func scheduleEveningTodoSummary(todoCount: Int, overdueCount: Int, highPriCount: Int) {
        guard todoCount > 0 else {
            cancelNotification(id: Self.todoEveningSummaryId)
            return
        }
        let body: String
        if overdueCount > 0 {
            body = "期限切れ \(overdueCount)件 を含む、残り \(todoCount)件。今夜のうちに片付けちゃいましょう"
        } else if highPriCount > 0 {
            body = "重要なTODOが \(highPriCount)件 残ってます。お風呂の前に1つやっちゃう？"
        } else {
            body = "今日のTODO、残り \(todoCount)件 です。無理なく進めましょう"
        }
        let content = UNMutableNotificationContent()
        content.title = "🌆 今日のTODO振り返り"
        content.body = body
        content.sound = .default
        var components = DateComponents()
        components.hour = 20
        components.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: Self.todoEveningSummaryId, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    func cancelEveningTodoSummary() {
        cancelNotification(id: Self.todoEveningSummaryId)
    }

    /// 期限が過ぎたTODOに対して1回だけプッシュ通知（期限後2時間でお節介）.
    func scheduleOverdueNag(todoId: UUID, title: String, dueDate: Date) {
        let nagDate = Calendar.current.date(byAdding: .hour, value: 2, to: dueDate) ?? dueDate
        guard nagDate > Date() else { return }
        let messages = [
            "「\(title)」が期限を過ぎてます。今からでも間に合う！",
            "\(title) をまだ終わらせてない？そろそろ焦りタイム",
            "「\(title)」が待ってます。5分だけ手をつけてみよう"
        ]
        let body = messages.randomElement() ?? messages[0]
        let content = UNMutableNotificationContent()
        content.title = "⏰ TODOが期限切れです"
        content.body = body
        content.sound = .default
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: nagDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: Self.todoOverduePrefix + todoId.uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    /// 高優先度TODOの緊急リマインダー（期限30分前に追加で煽り）.
    func scheduleUrgentReminder(todoId: UUID, title: String, dueDate: Date) {
        let urgentDate = Calendar.current.date(byAdding: .minute, value: -30, to: dueDate) ?? dueDate
        guard urgentDate > Date() else { return }
        let content = UNMutableNotificationContent()
        content.title = "🔥 緊急：TODOまもなく期限"
        content.body = "「\(title)」の期限まであと30分。今やるしかない！"
        content.sound = .default
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: urgentDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: Self.todoUrgentPrefix + todoId.uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}
