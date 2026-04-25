import Foundation
import SwiftUI

/// アプリ全体の通知設定 (就寝リマインダー、朝サマリー等).
/// UserDefaults 永続化.
final class NotificationSettings: ObservableObject {
    static let shared = NotificationSettings()

    // MARK: Keys
    private enum Keys {
        static let bedtimeEnabled = "notif.bedtimeEnabled"
        static let bedtimeHour = "notif.bedtimeHour"
        static let bedtimeMinute = "notif.bedtimeMinute"
        static let morningEnabled = "notif.morningEnabled"
        static let morningHour = "notif.morningHour"
        static let morningMinute = "notif.morningMinute"
        static let eveningTodoEnabled = "notif.eveningTodoEnabled"
    }

    // MARK: Bedtime reminder (就寝前に睡眠記録を促す)
    @AppStorage(Keys.bedtimeEnabled) var bedtimeEnabled: Bool = false
    @AppStorage(Keys.bedtimeHour) var bedtimeHour: Int = 22
    @AppStorage(Keys.bedtimeMinute) var bedtimeMinute: Int = 30

    // MARK: Morning summary (朝のTODO/習慣サマリー)
    @AppStorage(Keys.morningEnabled) var morningEnabled: Bool = false
    @AppStorage(Keys.morningHour) var morningHour: Int = 8
    @AppStorage(Keys.morningMinute) var morningMinute: Int = 0

    // MARK: Evening TODO summary (夕方のTODO残りお節介通知)
    @AppStorage(Keys.eveningTodoEnabled) var eveningTodoEnabled: Bool = false

    /// 設定を通知センターに反映する.
    func applyBedtime() {
        if bedtimeEnabled {
            NotificationService.shared.scheduleBedtimeReminder(hour: bedtimeHour, minute: bedtimeMinute)
        } else {
            NotificationService.shared.cancelBedtimeReminder()
        }
    }

    func applyMorning(todoCount: Int = 0, habitCount: Int = 0) {
        if morningEnabled {
            NotificationService.shared.scheduleMorningSummary(
                hour: morningHour, minute: morningMinute,
                todoCount: todoCount, habitCount: habitCount
            )
        } else {
            NotificationService.shared.cancelMorningSummary()
        }
    }

    func applyEveningTodoSummary(todoCount: Int = 0, overdueCount: Int = 0, highPriCount: Int = 0) {
        if eveningTodoEnabled {
            NotificationService.shared.scheduleEveningTodoSummary(
                todoCount: todoCount, overdueCount: overdueCount, highPriCount: highPriCount
            )
        } else {
            NotificationService.shared.cancelEveningTodoSummary()
        }
    }

    /// アプリ再起動時に自動通知をすべて再設定.
    func reapplyScheduledNotifications() {
        applyBedtime()
        // 朝サマリーは件数情報が必要なので、件数が0でも簡易版でOK
        applyMorning()
        // 夕方TODOサマリーも再設定
        applyEveningTodoSummary()
        // スマート通知（習慣・睡眠・お風呂等）も再設定
        SmartNotificationManager.shared.scheduleSmartNotifications()
        // パーソナライズされた睡眠通知も再設定
        if let data = UserDefaults.standard.data(forKey: "sleepPreferences"),
           let prefs = try? JSONDecoder().decode(SleepPreferences.self, from: data) {
            SmartNotificationManager.shared.schedulePersonalizedSleepNotifications(preferences: prefs)
        }
    }
}
