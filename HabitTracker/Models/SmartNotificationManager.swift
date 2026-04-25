import Foundation
import UserNotifications
import SwiftUI
import CoreLocation

class SmartNotificationManager: NSObject, ObservableObject {
    static let shared = SmartNotificationManager()
    @Published var isAuthorized = false
    @Published var scheduledNotifications: [SmartNotification] = []
    
    private let center = UNUserNotificationCenter.current()
    private let dataService = DataService.shared
    private let locationManager = CLLocationManager()
    
    private override init() {
        super.init()
        locationManager.delegate = self
        center.delegate = self
        checkAuthorizationStatus()
        loadScheduledNotifications()
    }
    
    // MARK: - Authorization
    func requestAuthorization() {
        center.requestAuthorization(options: [.alert, .sound, .badge, .provisional]) { [weak self] granted, error in
            DispatchQueue.main.async {
                self?.isAuthorized = granted
                if granted {
                    self?.registerNotificationCategories()
                }
            }
        }
    }
    
    func checkAuthorizationStatus() {
        center.getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                self?.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }
    
    private func registerNotificationCategories() {
        // Habit completion category
        let completeAction = UNNotificationAction(
            identifier: "COMPLETE_ACTION",
            title: "完了",
            options: .foreground
        )
        
        let snoozeAction = UNNotificationAction(
            identifier: "SNOOZE_ACTION",
            title: "10分後に再通知",
            options: []
        )
        
        let habitCategory = UNNotificationCategory(
            identifier: "HABIT_CATEGORY",
            actions: [completeAction, snoozeAction],
            intentIdentifiers: [],
            options: []
        )
        
        // Workout reminder category
        let workoutAction = UNNotificationAction(
            identifier: "WORKOUT_ACTION",
            title: "運動を記録",
            options: .foreground
        )
        
        let workoutCategory = UNNotificationCategory(
            identifier: "WORKOUT_CATEGORY",
            actions: [workoutAction],
            intentIdentifiers: [],
            options: []
        )

        // Sleep reminder category
        let sleepRecordAction = UNNotificationAction(
            identifier: "SLEEP_RECORD_ACTION",
            title: "睡眠を記録",
            options: .foreground
        )
        let sleepSnoozeAction = UNNotificationAction(
            identifier: "SLEEP_SNOOZE_ACTION",
            title: "あと10分",
            options: []
        )
        let sleepCategory = UNNotificationCategory(
            identifier: "SLEEP_CATEGORY",
            actions: [sleepRecordAction, sleepSnoozeAction],
            intentIdentifiers: [],
            options: []
        )

        // Bath reminder category
        let bathRecordAction = UNNotificationAction(
            identifier: "BATH_RECORD_ACTION",
            title: "お風呂を記録",
            options: .foreground
        )
        let bathSnoozeAction = UNNotificationAction(
            identifier: "BATH_SNOOZE_ACTION",
            title: "あと10分",
            options: []
        )
        let bathCategory = UNNotificationCategory(
            identifier: "BATH_CATEGORY",
            actions: [bathRecordAction, bathSnoozeAction],
            intentIdentifiers: [],
            options: []
        )
        
        // Bath routine category (pre/post bath flow)
        let bathRoutineAction = UNNotificationAction(
            identifier: "BATH_ROUTINE_ACTION",
            title: "ルーティンを見る",
            options: .foreground
        )
        let bathRoutineSnoozeAction = UNNotificationAction(
            identifier: "BATH_ROUTINE_SNOOZE_ACTION",
            title: "あと15分",
            options: []
        )
        let bathRoutineCategory = UNNotificationCategory(
            identifier: "BATH_ROUTINE_CATEGORY",
            actions: [bathRoutineAction, bathRoutineSnoozeAction],
            intentIdentifiers: [],
            options: []
        )

        center.setNotificationCategories([habitCategory, workoutCategory, sleepCategory, bathCategory, bathRoutineCategory])
    }
    
    // MARK: - Smart Notifications
    func scheduleSmartNotifications() {
        guard isAuthorized else { return }

        // Cancel existing notifications
        center.removeAllPendingNotificationRequests()

        // Core reminders
        scheduleHabitReminders()
        scheduleOptimalWorkoutReminders()
        scheduleMealReminders()
        scheduleMindfulnessReminders()

        // Daily life rhythm reminders
        scheduleMorningRoutineReminders()
        scheduleHydrationReminders()
        scheduleCaffeineCutoff()
        scheduleBathReminders()
        scheduleBedtimeRoutineReminders()
        scheduleScreenTimeReminders()
    }
    
    private func scheduleHabitReminders() {
        let habits = dataService.loadHabits().filter { !$0.isPaused }
        
        for habit in habits {
            // Find optimal time for this habit based on user patterns
            let pattern = dataService.loadUserActivityPattern()
            let optimalHour = pattern?.mostProductiveHour ?? 9
            
            var dateComponents = DateComponents()
            dateComponents.hour = optimalHour
            dateComponents.minute = 0
            
            let content = UNMutableNotificationContent()
            content.title = "習慣の時間です 🎯"
            content.body = "\(habit.name)を完了しましょう！\(habit.streak > 0 ? "現在\(habit.streak)日連続達成中！" : "")"
            content.sound = .default
            content.categoryIdentifier = "HABIT_CATEGORY"
            content.userInfo = ["habitId": habit.id.uuidString]
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(
                identifier: "habit_\(habit.id)",
                content: content,
                trigger: trigger
            )
            
            center.add(request)
            
            // Add to scheduled list
            let notification = SmartNotification(
                id: "habit_\(habit.id)",
                title: content.title,
                body: content.body,
                scheduledTime: optimalHour,
                type: .habitReminder,
                category: .habitStreak
            )
            addToScheduled(notification)
        }
    }
    
    private func scheduleOptimalWorkoutReminders() {
        let pattern = dataService.loadUserActivityPattern()
        
        // Schedule workout reminder at user's most active time
        let preferredHour = pattern?.mostProductiveHour ?? 18
        
        var dateComponents = DateComponents()
        dateComponents.hour = preferredHour
        dateComponents.minute = 0
        dateComponents.weekday = 2 // Monday
        
        let content = UNMutableNotificationContent()
        content.title = "運動の時間です 💪"
        content.body = "今週も体を動かしましょう！おすすめ：30分の有酸素運動"
        content.sound = .default
        content.categoryIdentifier = "WORKOUT_CATEGORY"
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: "workout_reminder",
            content: content,
            trigger: trigger
        )
        
        center.add(request)
        
        let notification = SmartNotification(
            id: "workout_reminder",
            title: content.title,
            body: content.body,
            scheduledTime: preferredHour,
            type: .workoutReminder,
            category: .workout
        )
        addToScheduled(notification)
    }
    
    private func scheduleSleepReminders() {
        let sleepTimes = [
            (hour: 21, minute: 0, id: "sleep_reminder_1", title: "そろそろ就寝の時間です 🌙", body: "良質な睡眠のために、スマホを置いてリラックスしましょう"),
            (hour: 21, minute: 30, id: "sleep_reminder_2", title: "そろそろ就寝の時間です 🌙", body: "まだ起きている？明日のためにそろそろ布団へ"),
            (hour: 22, minute: 0, id: "sleep_reminder_3", title: "そろそろ就寝の時間です 🌙", body: "遅くなってきました。睡眠記録も忘れずに"),
            (hour: 22, minute: 30, id: "sleep_reminder_4", title: "もうすぐ深夜です 🌙", body: "この時間に眠ると回復力がアップします"),
            (hour: 23, minute: 0, id: "sleep_reminder_5", title: "そろそろ眠りましょう 🌙", body: "睡眠記録をつけて、今日はゆっくり休みましょう")
        ]

        for item in sleepTimes {
            var dateComponents = DateComponents()
            dateComponents.hour = item.hour
            dateComponents.minute = item.minute

            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = item.body
            content.sound = .default
            content.categoryIdentifier = "SLEEP_CATEGORY"
            content.userInfo = ["targetView": "sleepRecord"]

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(
                identifier: item.id,
                content: content,
                trigger: trigger
            )

            center.add(request)

            let notification = SmartNotification(
                id: item.id,
                title: content.title,
                body: content.body,
                scheduledTime: item.hour,
                type: .sleepReminder,
                category: .sleep
            )
            addToScheduled(notification)
        }
    }
    
    private func scheduleMealReminders() {
        // Breakfast reminder
        let breakfastContent = UNMutableNotificationContent()
        breakfastContent.title = "朝食の時間です 🌅"
        breakfastContent.body = "1日を始めるために栄養のある朝食を取りましょう"
        breakfastContent.sound = .default
        
        var breakfastTime = DateComponents()
        breakfastTime.hour = 8
        breakfastTime.minute = 0
        
        let breakfastTrigger = UNCalendarNotificationTrigger(dateMatching: breakfastTime, repeats: true)
        let breakfastRequest = UNNotificationRequest(
            identifier: "breakfast_reminder",
            content: breakfastContent,
            trigger: breakfastTrigger
        )
        center.add(breakfastRequest)
        
        // Lunch reminder
        let lunchContent = UNMutableNotificationContent()
        lunchContent.title = "昼食の時間です 🍽️"
        lunchContent.body = "昼休みを取って、栄養バランスの取れた食事を"
        lunchContent.sound = .default
        
        var lunchTime = DateComponents()
        lunchTime.hour = 12
        lunchTime.minute = 0
        
        let lunchTrigger = UNCalendarNotificationTrigger(dateMatching: lunchTime, repeats: true)
        let lunchRequest = UNNotificationRequest(
            identifier: "lunch_reminder",
            content: lunchContent,
            trigger: lunchTrigger
        )
        center.add(lunchRequest)
        
        // Dinner reminder
        let dinnerContent = UNMutableNotificationContent()
        dinnerContent.title = "夕食の時間です 🌆"
        dinnerContent.body = "1日の締めくくりに、ゆっくりと食事を楽しみましょう"
        dinnerContent.sound = .default
        
        var dinnerTime = DateComponents()
        dinnerTime.hour = 19
        dinnerTime.minute = 0
        
        let dinnerTrigger = UNCalendarNotificationTrigger(dateMatching: dinnerTime, repeats: true)
        let dinnerRequest = UNNotificationRequest(
            identifier: "dinner_reminder",
            content: dinnerContent,
            trigger: dinnerTrigger
        )
        center.add(dinnerRequest)
    }
    
    private func scheduleMindfulnessReminders() {
        // Morning meditation
        let morningContent = UNMutableNotificationContent()
        morningContent.title = "朝の瞑想時間です 🧘‍♀️"
        morningContent.body = "1日を穏やかに始めるため、5分間の呼吸瞑想を試してみませんか？"
        morningContent.sound = .default
        
        var morningTime = DateComponents()
        morningTime.hour = 7
        morningTime.minute = 0
        
        let morningTrigger = UNCalendarNotificationTrigger(dateMatching: morningTime, repeats: true)
        let morningRequest = UNNotificationRequest(
            identifier: "morning_meditation",
            content: morningContent,
            trigger: morningTrigger
        )
        center.add(morningRequest)
        
        // Evening meditation
        let eveningContent = UNMutableNotificationContent()
        eveningContent.title = "1日を振り返る時間です 🌙"
        eveningContent.body = "寝る前に10分の瞑想で心を落ち着けましょう"
        eveningContent.sound = .default
        
        var eveningTime = DateComponents()
        eveningTime.hour = 22
        eveningTime.minute = 0
        
        let eveningTrigger = UNCalendarNotificationTrigger(dateMatching: eveningTime, repeats: true)
        let eveningRequest = UNNotificationRequest(
            identifier: "evening_meditation",
            content: eveningContent,
            trigger: eveningTrigger
        )
        center.add(eveningRequest)
    }

    // MARK: - Morning Routine Reminders
    private func scheduleMorningRoutineReminders() {
        let stretchContent = UNMutableNotificationContent()
        stretchContent.title = "朝のストレッチを 🌅"
        stretchContent.body = "1日の体の目覚めに、股関節と肩甲骨のストレッチを3分だけ"
        stretchContent.sound = .default

        var stretchTime = DateComponents()
        stretchTime.hour = 7
        stretchTime.minute = 30

        schedule(content: stretchContent, time: stretchTime, id: "morning_stretch",
                 type: .morningRoutine, category: .morningRoutine)

        let sunContent = UNMutableNotificationContent()
        sunContent.title = "朝の光を浴びましょう ☀️"
        sunContent.body = "15分の日光で体内時計をリセット。コーヒー前に"
        sunContent.sound = .default

        var sunTime = DateComponents()
        sunTime.hour = 8
        sunTime.minute = 0

        schedule(content: sunContent, time: sunTime, id: "morning_sunlight",
                 type: .morningRoutine, category: .morningRoutine)
    }

    // MARK: - Hydration Reminders
    private func scheduleHydrationReminders() {
        let morningWater = UNMutableNotificationContent()
        morningWater.title = "目覚めの水分補給 💧"
        morningWater.body = "寝ている間に失われた水分。起きてすぐに200mlの水を"
        morningWater.sound = .default

        var mTime = DateComponents()
        mTime.hour = 7
        mTime.minute = 15

        schedule(content: morningWater, time: mTime, id: "hydration_morning",
                 type: .hydrationReminder, category: .hydration)

        let lunchWater = UNMutableNotificationContent()
        lunchWater.title = "水分補給の時間です 💧"
        lunchWater.body = "昼食前に1杯の水。代謝と脳の働きを助けます"
        lunchWater.sound = .default

        var lTime = DateComponents()
        lTime.hour = 11
        lTime.minute = 45

        schedule(content: lunchWater, time: lTime, id: "hydration_lunch",
                 type: .hydrationReminder, category: .hydration)

        let afternoonWater = UNMutableNotificationContent()
        afternoonWater.title = "午後の水分補給 💧"
        afternoonWater.body = "集中力が落ちている時は脱水かも。水分を取りましょう"
        afternoonWater.sound = .default

        var aTime = DateComponents()
        aTime.hour = 15
        aTime.minute = 0

        schedule(content: afternoonWater, time: aTime, id: "hydration_afternoon",
                 type: .hydrationReminder, category: .hydration)
    }

    // MARK: - Caffeine Cutoff
    private func scheduleCaffeineCutoff() {
        let content = UNMutableNotificationContent()
        content.title = "カフェインはここまで ☕"
        content.body = "午後2時を過ぎたカフェインは睡眠の質を下げます。ハーブティーに切り替え"
        content.sound = .default

        var time = DateComponents()
        time.hour = 14
        time.minute = 0

        schedule(content: content, time: time, id: "caffeine_cutoff",
                 type: .caffeineCutoff, category: .caffeine)
    }

    // MARK: - Bath Reminders
    private func scheduleBathReminders() {
        // Bath routine notification (pre-bath flow: workout check -> bath -> post-bath stretch)
        let bathRoutineTimes = [
            (hour: 20, minute: 30, id: "bath_routine_1", title: "お風呂の時間です 🛁", body: "筋トレは済ませましたか？まず柔軟をしてからお風呂へ。タップでルーチンを確認"),
            (hour: 21, minute: 0, id: "bath_routine_2", title: "そろそろお風呂へ 🛁", body: "筋トレ後はお風呂で回復。入浴後も柔軟を忘れずに。ルーチンを確認しましょう"),
            (hour: 21, minute: 30, id: "bath_routine_3", title: "夜のルーチンの時間です 🌙", body: "今日の運動→お風呂→柔軟の流れを確認。タップでスムーズに進めましょう")
        ]

        for item in bathRoutineTimes {
            var time = DateComponents()
            time.hour = item.hour
            time.minute = item.minute

            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = item.body
            content.sound = .default
            content.categoryIdentifier = "BATH_ROUTINE_CATEGORY"
            content.userInfo = ["targetView": "bathRoutine"]

            let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
            let request = UNNotificationRequest(identifier: item.id, content: content, trigger: trigger)
            center.add(request)

            let notification = SmartNotification(
                id: item.id,
                title: content.title,
                body: content.body,
                scheduledTime: item.hour,
                type: .bathRoutine,
                category: .bathRoutine
            )
            addToScheduled(notification)
        }

        // Legacy simple bath reminders
        let bathTimes = [
            (hour: 20, minute: 45, id: "bath_reminder_1", title: "お風呂前の柔軟をしましょう 🤸", body: "筋肉をほぐしてから入浴すると、回復効果が高まります"),
            (hour: 22, minute: 0, id: "bath_reminder_4", title: "お風呂上がりの柔軟も忘れずに 🧘", body: "温まった体でストレッチすると柔軟性がアップ。記録も忘れずに")
        ]

        for item in bathTimes {
            var time = DateComponents()
            time.hour = item.hour
            time.minute = item.minute

            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = item.body
            content.sound = .default
            content.categoryIdentifier = "BATH_CATEGORY"
            content.userInfo = ["targetView": "bathRecord"]

            let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
            let request = UNNotificationRequest(identifier: item.id, content: content, trigger: trigger)
            center.add(request)

            let notification = SmartNotification(
                id: item.id,
                title: content.title,
                body: content.body,
                scheduledTime: item.hour,
                type: .bathReminder,
                category: .bath
            )
            addToScheduled(notification)
        }
    }

    // MARK: - Bedtime Routine Reminders
    private func scheduleBedtimeRoutineReminders() {
        let screenContent = UNMutableNotificationContent()
        screenContent.title = "ブルーライトを切りましょう 📱"
        screenContent.body = "寝る1時間前はスマホを離れて。副交感神経を優位にする時間"
        screenContent.sound = .default

        var screenTime = DateComponents()
        screenTime.hour = 22
        screenTime.minute = 30

        schedule(content: screenContent, time: screenTime, id: "bedtime_screen_cutoff",
                 type: .bedtimeRoutine, category: .bedtimeRoutine)

        let sleepContent = UNMutableNotificationContent()
        sleepContent.title = "そろそろ就寝の時間です 🌙"
        sleepContent.body = "良質な睡眠のために、スマホを置いてリラックスしましょう"
        sleepContent.sound = .default

        var sleepTime = DateComponents()
        sleepTime.hour = 23
        sleepTime.minute = 0

        schedule(content: sleepContent, time: sleepTime, id: "bedtime_sleep",
                 type: .bedtimeRoutine, category: .bedtimeRoutine)
    }

    // MARK: - Screen Time Reminders
    private func scheduleScreenTimeReminders() {
        let middayContent = UNMutableNotificationContent()
        middayContent.title = "20-20-20ルールの時間 👀"
        middayContent.body = "20分スクリーンを見たら、20フィート先を20秒見る。目を守りましょう"
        middayContent.sound = .default

        var middayTime = DateComponents()
        middayTime.hour = 13
        middayTime.minute = 0

        schedule(content: middayContent, time: middayTime, id: "screen_midday",
                 type: .screenTime, category: .screenTime)

        let eveningContent = UNMutableNotificationContent()
        eveningContent.title = "スクリーンから離れましょう 🌙"
        eveningContent.body = "夕方の1時間は紙の本や散歩に。ドーパミン回復の時間です"
        eveningContent.sound = .default

        var eveningTime = DateComponents()
        eveningTime.hour = 19
        eveningTime.minute = 0

        schedule(content: eveningContent, time: eveningTime, id: "screen_evening",
                 type: .screenTime, category: .screenTime)
    }

    // MARK: - Helper
    private func schedule(content: UNMutableNotificationContent, time: DateComponents, id: String, type: NotificationType, category: SmartNotificationCategory) {
        let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        center.add(request)

        let notification = SmartNotification(
            id: id,
            title: content.title,
            body: content.body,
            scheduledTime: time.hour ?? 0,
            type: type,
            category: category
        )
        addToScheduled(notification)
    }

    // MARK: - Context-Aware Notifications
    func scheduleLocationBasedReminder(for location: String, habitId: String) {
        guard isAuthorized else { return }
        
        // Request location authorization if needed
        locationManager.requestWhenInUseAuthorization()
        
        // This would be triggered when user enters a specific location
        // Implementation depends on specific use cases
    }
    
    func sendImmediateNotification(title: String, body: String, category: SmartNotificationCategory) {
        guard isAuthorized else { return }
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.badge = 1
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil // Immediate
        )
        
        center.add(request)
    }
    
    // MARK: - Notification Management
    func cancelNotification(withId id: String) {
        center.removePendingNotificationRequests(withIdentifiers: [id])
        scheduledNotifications.removeAll { $0.id == id }
        saveScheduledNotifications()
    }
    
    func cancelAllNotifications() {
        center.removeAllPendingNotificationRequests()
        scheduledNotifications.removeAll()
        saveScheduledNotifications()
    }
    
    private func addToScheduled(_ notification: SmartNotification) {
        if !scheduledNotifications.contains(where: { $0.id == notification.id }) {
            scheduledNotifications.append(notification)
            saveScheduledNotifications()
        }
    }
    
    private func saveScheduledNotifications() {
        if let encoded = try? JSONEncoder().encode(scheduledNotifications) {
            UserDefaults.standard.set(encoded, forKey: "scheduledNotifications")
        }
    }
    
    private func loadScheduledNotifications() {
        guard let data = UserDefaults.standard.data(forKey: "scheduledNotifications"),
              let notifications = try? JSONDecoder().decode([SmartNotification].self, from: data) else {
            return
        }
        scheduledNotifications = notifications
    }
    
    // MARK: - Personalized Sleep Notifications
    func schedulePersonalizedSleepNotifications(preferences: SleepPreferences) {
        guard isAuthorized else { return }
        
        let center = UNUserNotificationCenter.current()
        
        let prefIds = [
            "personalized_wake_up",
            "personalized_bedtime_reminder",
            "personalized_bedtime",
            "sleep_score_reminder"
        ]
        center.removePendingNotificationRequests(withIdentifiers: prefIds)
        
        guard let wakeUpHour = preferences.targetWakeUpTime.hour,
              let wakeUpMinute = preferences.targetWakeUpTime.minute else { return }
        
        if preferences.enableWakeUpAlarm {
            var wakeComponents = DateComponents()
            wakeComponents.hour = wakeUpHour
            wakeComponents.minute = wakeUpMinute
            
            let wakeContent = UNMutableNotificationContent()
            wakeContent.title = "おはようございます! ☀️"
            wakeContent.body = "設定時刻になりました。睡眠記録をつけて1日を始めましょう"
            wakeContent.sound = .default
            wakeContent.categoryIdentifier = "SLEEP_CATEGORY"
            wakeContent.userInfo = ["targetView": "sleepRecord"]
            
            let wakeTrigger = UNCalendarNotificationTrigger(dateMatching: wakeComponents, repeats: true)
            let wakeRequest = UNNotificationRequest(
                identifier: "personalized_wake_up",
                content: wakeContent,
                trigger: wakeTrigger
            )
            center.add(wakeRequest)
        }
        
        if preferences.enableBedtimeReminder {
            let reminderMinutes = preferences.bedtimeReminderOffsetMinutes
            var reminderHour = wakeUpHour - 8
            var reminderMinute = wakeUpMinute - reminderMinutes
            while reminderMinute < 0 {
                reminderMinute += 60
                reminderHour -= 1
            }
            while reminderHour < 0 {
                reminderHour += 24
            }
            
            var reminderComponents = DateComponents()
            reminderComponents.hour = reminderHour
            reminderComponents.minute = reminderMinute
            
            let reminderContent = UNMutableNotificationContent()
            reminderContent.title = "そろそろ就寝の準備を 🌙"
            reminderContent.body = "目標起床時刻まであと\(reminderMinutes)分くらいで就寝の時間です。リラックスしましょう"
            reminderContent.sound = .default
            reminderContent.categoryIdentifier = "SLEEP_CATEGORY"
            reminderContent.userInfo = ["targetView": "sleepRecord"]
            
            let reminderTrigger = UNCalendarNotificationTrigger(dateMatching: reminderComponents, repeats: true)
            let reminderRequest = UNNotificationRequest(
                identifier: "personalized_bedtime_reminder",
                content: reminderContent,
                trigger: reminderTrigger
            )
            center.add(reminderRequest)
        }
        
        if preferences.enableOptimalSleepNotification {
            var bedHour = wakeUpHour - 8
            let bedMinute = wakeUpMinute
            while bedHour < 0 {
                bedHour += 24
            }
            
            var bedComponents = DateComponents()
            bedComponents.hour = bedHour
            bedComponents.minute = bedMinute
            
            let bedContent = UNMutableNotificationContent()
            bedContent.title = "最適就寝時刻です 🌙"
            bedContent.body = "8時間睡眠で目標時刻に起きるには、今から布団に入りましょう"
            bedContent.sound = .default
            bedContent.categoryIdentifier = "SLEEP_CATEGORY"
            bedContent.userInfo = ["targetView": "sleepRecord"]
            
            let bedTrigger = UNCalendarNotificationTrigger(dateMatching: bedComponents, repeats: true)
            let bedRequest = UNNotificationRequest(
                identifier: "personalized_bedtime",
                content: bedContent,
                trigger: bedTrigger
            )
            center.add(bedRequest)
        }
    }
    
    // MARK: - Smart Timing Analysis
    func analyzeAndUpdateOptimalTimes() {
        let habits = dataService.loadHabits()
        let workouts = dataService.loadWorkoutRecords()
        
        // Analyze when user is most active
        var hourCounts: [Int: Int] = [:]
        
        // Count habit completions by hour
        for habit in habits {
            for record in habit.records {
                let hour = Calendar.current.component(.hour, from: record.date)
                hourCounts[hour, default: 0] += 1
            }
        }
        
        // Find the most productive hour
        let mostProductiveHour = hourCounts.max { $0.value < $1.value }?.key ?? 9
        
        // Update activity pattern
        let pattern = UserActivityPattern(
            mostProductiveHour: mostProductiveHour,
            mostConsistentDay: "Monday",
            averageHabitCompletionRate: 0.75,
            weeklyWorkoutFrequency: Double(workouts.count) / 7.0,
            averageSleepHours: 7.0,
            mindfulnessSessionAverage: 10.0,
            streakHighScore: habits.map { $0.streak }.max() ?? 0,
            lastAnalyzed: Date()
        )
        
        dataService.saveUserActivityPattern(pattern)
        
        // Reschedule notifications with new optimal times
        scheduleSmartNotifications()
    }

    // MARK: - Cross-Feature Smart Notifications
    func scheduleCrossFeatureReminders(
        sleepRecords: [SleepRecord],
        bathRecords: [BathRecord],
        habits: [Habit],
        workouts: [WorkoutRecord]
    ) {
        guard isAuthorized else { return }
        let cal = Calendar.current

        // 睡眠が悪い日は翌朝、瞑想と軽いストレッチを提案
        let recentPoorSleep = sleepRecords
            .filter { $0.quality.score <= 2 }
            .sorted { $0.wakeTime > $1.wakeTime }
            .prefix(1)
            .first
        if let poorSleep = recentPoorSleep,
           cal.isDate(poorSleep.wakeTime, inSameDayAs: Date()) {
            var comp = DateComponents()
            comp.hour = 7
            comp.minute = 30
            let content = UNMutableNotificationContent()
            content.title = "昨日は眠れなかった？ 🌿"
            content.body = "睡眠ログから回復を促進。朝の5分間ストレッチと深呼吸で副交感神経を整えましょう"
            content.sound = .default
            content.categoryIdentifier = "HABIT_CATEGORY"
            schedule(content: content, time: comp, id: "cross_feature_recovery_morning", type: .aiInsight, category: .mindfulness)
        }

        // お風呂後の睡眠促進通知（入浴記録がある日の90分後に就寝提案）
        let todayBath = bathRecords.filter { cal.isDate($0.endTime, inSameDayAs: Date()) }
        if let lastBath = todayBath.max(by: { $0.endTime < $1.endTime }),
           sleepRecords.filter({ cal.isDate($0.bedTime, inSameDayAs: Date()) }).isEmpty {
            let bathEnd = lastBath.endTime
            let reminder = cal.date(byAdding: .minute, value: 90, to: bathEnd)!
            var comp = cal.dateComponents([.hour, .minute], from: reminder)
            if comp.hour != nil {
                let content = UNMutableNotificationContent()
                content.title = "お風呂上がりの黄金タイム 🛁→🌙"
                content.body = "入浴から90分経過。体温が下がり、睡眠ホルモン（メラトニン）が分泌されやすい時間帯です。布団へ向かいましょう"
                content.sound = .default
                content.categoryIdentifier = "SLEEP_CATEGORY"
                content.userInfo = ["targetView": "sleepRecord"]
                schedule(content: content, time: comp, id: "cross_feature_bath_to_sleep", type: .aiInsight, category: .sleep)
            }
        }

        // 習慣連続達成時に日記/振り返りを促進
        let maxStreak = habits.map { $0.streak }.max() ?? 0
        if maxStreak > 0 && maxStreak % 7 == 0 {
            var comp = DateComponents()
            comp.hour = 21
            comp.minute = 0
            let content = UNMutableNotificationContent()
            content.title = "\(maxStreak)日連続達成！📝"
            content.body = "習慣を継続できています。この節目に短い振り返りを書くと、次の目標が見えてきます"
            content.sound = .default
            let request = UNNotificationRequest(
                identifier: "cross_feature_streak_reflection_\(maxStreak)",
                content: content,
                trigger: UNCalendarNotificationTrigger(dateMatching: comp, repeats: false)
            )
            center.add(request)
        }

        // ワークアウト後の入浴促進
        let todayWorkout = workouts.filter { cal.isDate($0.date, inSameDayAs: Date()) }
        if !todayWorkout.isEmpty && todayBath.isEmpty {
            var comp = DateComponents()
            comp.hour = 20
            comp.minute = 30
            let content = UNMutableNotificationContent()
            content.title = "運動後の回復タイム 💪→🛁"
            content.body = "今日運動を記録しました。筋肉回復のためにお風呂で温まり、ストレッチも忘れずに"
            content.sound = .default
            content.categoryIdentifier = "BATH_CATEGORY"
            content.userInfo = ["targetView": "bathRecord"]
            schedule(content: content, time: comp, id: "cross_feature_workout_to_bath", type: .aiInsight, category: .bath)
        }
    }
}

// MARK: - Supporting Types
struct UserActivityPattern: Codable {
    var mostProductiveHour: Int
    var mostConsistentDay: String
    var averageHabitCompletionRate: Double
    var weeklyWorkoutFrequency: Double
    var averageSleepHours: Double
    var mindfulnessSessionAverage: Double
    var streakHighScore: Int
    var lastAnalyzed: Date
}

enum SmartNotificationCategory: String, Codable {
    case habitStreak
    case workout
    case sleep
    case meal
    case mindfulness
    case productivity
    case achievement
    case general
    case bath            // お風呂
    case bathRoutine     // お風呂ルーチン（筋トレ→お風呂→柔軟）
    case hydration       // 水分補給
    case bedtimeRoutine  // 就寝準備
    case caffeine        // カフェイン
    case morningRoutine  // 朝の日課
    case screenTime      // スクリーンタイム
}

// MARK: - SmartNotification Model
struct SmartNotification: Identifiable, Codable {
    let id: String
    let title: String
    let body: String
    let scheduledTime: Int
    let type: NotificationType
    let category: SmartNotificationCategory
    let createdAt: Date

    init(id: String, title: String, body: String, scheduledTime: Int, type: NotificationType, category: SmartNotificationCategory, createdAt: Date = Date()) {
        self.id = id
        self.title = title
        self.body = body
        self.scheduledTime = scheduledTime
        self.type = type
        self.category = category
        self.createdAt = createdAt
    }
}

enum NotificationType: String, Codable {
    case habitReminder
    case workoutReminder
    case mealReminder
    case sleepReminder
    case mindfulnessReminder
    case locationBased
    case achievement
    case aiInsight
    case bathReminder        // お風呂
    case bathRoutine         // お風呂ルーチン（筋トレ→お風呂→柔軟）
    case hydrationReminder   // 水分補給
    case bedtimeRoutine      // 就寝準備
    case caffeineCutoff      // カフェイン制限
    case morningRoutine      // 朝の日課
    case screenTime          // スクリーンタイム
}

// MARK: - CLLocationManagerDelegate
extension SmartNotificationManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        // Trigger location-based notification
        if region.identifier == "gym_region" {
            sendImmediateNotification(
                title: "ジムに到着しました 💪",
                body: "トレーニングを記録しましょう！",
                category: .workout
            )
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
        // Handle exit if needed
    }
}

// MARK: - Notification Navigation Extension
extension Notification.Name {
    static let navigateFromNotification = Notification.Name("navigateFromNotification")
}

// MARK: - UNUserNotificationCenterDelegate
extension SmartNotificationManager: UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Show notification even when app is in foreground
        completionHandler([.banner, .sound, .badge])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let actionIdentifier = response.actionIdentifier
        let notificationId = response.notification.request.identifier
        let userInfo = response.notification.request.content.userInfo

        switch actionIdentifier {
        case "COMPLETE_ACTION":
            if let habitId = userInfo["habitId"] as? String {
                NotificationCenter.default.post(name: .navigateFromNotification, object: nil, userInfo: ["targetView": "habit", "habitId": habitId])
            }
        case "SNOOZE_ACTION", "SLEEP_SNOOZE_ACTION", "BATH_SNOOZE_ACTION":
            let newContent = response.notification.request.content.mutableCopy() as! UNMutableNotificationContent
            newContent.body = "再通知：\(newContent.body)"
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 600, repeats: false)
            let request = UNNotificationRequest(identifier: notificationId + "_snooze", content: newContent, trigger: trigger)
            center.add(request)
        case "WORKOUT_ACTION":
            NotificationCenter.default.post(name: .navigateFromNotification, object: nil, userInfo: ["targetView": "workout"])
        case "SLEEP_RECORD_ACTION":
            NotificationCenter.default.post(name: .navigateFromNotification, object: nil, userInfo: ["targetView": "sleepRecord"])
        case "BATH_RECORD_ACTION":
            NotificationCenter.default.post(name: .navigateFromNotification, object: nil, userInfo: ["targetView": "bathRecord"])
        case "BATH_ROUTINE_ACTION":
            NotificationCenter.default.post(name: .navigateFromNotification, object: nil, userInfo: ["targetView": "bathRoutine"])
        case "BATH_ROUTINE_SNOOZE_ACTION":
            let newContent = response.notification.request.content.mutableCopy() as! UNMutableNotificationContent
            newContent.body = "再通知：\(newContent.body)"
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 900, repeats: false)
            let request = UNNotificationRequest(identifier: notificationId + "_snooze", content: newContent, trigger: trigger)
            center.add(request)
        case UNNotificationDefaultActionIdentifier:
            // User tapped the notification banner
            if let targetView = userInfo["targetView"] as? String {
                NotificationCenter.default.post(name: .navigateFromNotification, object: nil, userInfo: ["targetView": targetView])
            }
        default:
            break
        }

        completionHandler()
    }
}
