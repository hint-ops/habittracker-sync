import Foundation

struct SleepPreferences: Codable {
    var targetWakeUpTime: DateComponents
    var enableWakeUpAlarm: Bool
    var enableBedtimeReminder: Bool
    var enableOptimalSleepNotification: Bool
    var bedtimeReminderOffsetMinutes: Int
    
    init(
        targetWakeUpTime: DateComponents = DateComponents(hour: 7, minute: 0),
        enableWakeUpAlarm: Bool = true,
        enableBedtimeReminder: Bool = true,
        enableOptimalSleepNotification: Bool = true,
        bedtimeReminderOffsetMinutes: Int = 60
    ) {
        self.targetWakeUpTime = targetWakeUpTime
        self.enableWakeUpAlarm = enableWakeUpAlarm
        self.enableBedtimeReminder = enableBedtimeReminder
        self.enableOptimalSleepNotification = enableOptimalSleepNotification
        self.bedtimeReminderOffsetMinutes = bedtimeReminderOffsetMinutes
    }
    
    static let `default` = SleepPreferences()
    
    var targetWakeUpDateToday: Date? {
        Calendar.current.date(from: targetWakeUpTime)
    }
    
    var targetWakeUpDateTomorrow: Date? {
        guard let today = targetWakeUpDateToday else { return nil }
        return Calendar.current.date(byAdding: .day, value: 1, to: today)
    }
}

struct SleepRecommendation: Identifiable {
    let id = UUID()
    let recommendedHours: Double
    let targetBedTime: Date
    let targetWakeUpTime: Date
    let reasoning: String
    let badge: String
}
