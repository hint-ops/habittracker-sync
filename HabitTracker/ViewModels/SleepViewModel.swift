import Foundation
import SwiftUI
import UserNotifications

class SleepViewModel: ObservableObject {
    @Published var records: [SleepRecord] = []
    @Published var showAddSheet = false
    @Published var showEditSheet = false
    
    // Sleep timer
    @Published var isSleeping = false
    @Published var sleepStartTime: Date?
    @Published var showWakeUpSheet = false
    @Published var wakeUpQuality: SleepQuality = .good
    
    // Add form
    @Published var newBedTime: Date = Calendar.current.date(bySettingHour: 23, minute: 0, second: 0, of: Date()) ?? Date()
    @Published var newWakeTime: Date = Calendar.current.date(bySettingHour: 7, minute: 0, second: 0, of: Date()) ?? Date()
    @Published var newQuality: SleepQuality = .good
    @Published var newNotes: String = ""
    
    // Edit form
    @Published var editingRecord: SleepRecord?
    @Published var editBedTime: Date = Date()
    @Published var editWakeTime: Date = Date()
    @Published var editQuality: SleepQuality = .good
    @Published var editNotes: String = ""
    
    private let storageKey = "sleepRecords"
    private let sleepTimerKey = "sleepTimerStartTime"
    private let preferencesKey = "sleepPreferences"
    
    @Published var preferences: SleepPreferences = .default
    @Published var showPreferencesSheet = false
    
    init() {
        loadRecords()
        restoreSleepTimer()
        loadPreferences()
    }
    
    // MARK: - Sleep Preferences
    private func loadPreferences() {
        if let data = UserDefaults.standard.data(forKey: preferencesKey),
           let decoded = try? JSONDecoder().decode(SleepPreferences.self, from: data) {
            preferences = decoded
        }
    }
    
    func savePreferences() {
        if let data = try? JSONEncoder().encode(preferences) {
            UserDefaults.standard.set(data, forKey: preferencesKey)
        }
        SmartNotificationManager.shared.schedulePersonalizedSleepNotifications(preferences: preferences)
    }
    
    // MARK: - Sleep Recommendation
    var todayRecommendation: SleepRecommendation? {
        guard let targetWakeUp = preferences.targetWakeUpDateTomorrow else { return nil }
        let hours = recommendedSleepHours
        let bedTime = Calendar.current.date(byAdding: .hour, value: -Int(hours), to: targetWakeUp) ?? targetWakeUp
        
        let (reason, badge) = recommendationDetails
        return SleepRecommendation(
            recommendedHours: hours,
            targetBedTime: bedTime,
            targetWakeUpTime: targetWakeUp,
            reasoning: reason,
            badge: badge
        )
    }
    
    var recommendedSleepHours: Double {
        let baseHours: Double = 7.5
        guard !last3Days.isEmpty else { return baseHours }
        
        let recent = last3Days
        let avgDuration = recent.map(\.durationHours).reduce(0, +) / Double(recent.count)
        let avgQuality = recent.map { $0.quality.score }.reduce(0, +) / Double(recent.count)
        
        var adjustment: Double = 0
        
        if avgQuality <= 1.5 {
            adjustment += 1.0
        } else if avgQuality <= 2.5 {
            adjustment += 0.5
        } else if avgQuality >= 3.5 && avgDuration >= 7.5 {
            adjustment -= 0.5
        }
        
        if avgDuration < 6 {
            adjustment += 0.5
        } else if avgDuration > 9 && avgQuality >= 3.5 {
            adjustment -= 0.5
        }
        
        if currentStreak >= 5 && avgQuality >= 3.5 {
            adjustment -= 0.5
        }
        
        let result = baseHours + adjustment
        return max(6.0, min(9.5, result))
    }
    
    private var recommendationDetails: (String, String) {
        let hours = recommendedSleepHours
        if hours >= 9 { return ("最近の睡眠質が低いようです。今日は多めに休みましょう", "回復モード") }
        if hours <= 6.5 { return ("睡眠リズムが安定しています。コンパクトに休めばOK", "軽快モード") }
        return ("標準的な睡眠時間を推奨します", "標準モード")
    }
    
    var last3Days: [SleepRecord] {
        let threeDaysAgo = Calendar.current.date(byAdding: .day, value: -3, to: Date())!
        return records.filter { $0.wakeTime >= threeDaysAgo }.sorted { $0.wakeTime > $1.wakeTime }
    }
    
    var formattedTargetWakeUpTime: String {
        let h = preferences.targetWakeUpTime.hour ?? 7
        let m = preferences.targetWakeUpTime.minute ?? 0
        return String(format: "%02d:%02d", h, m)
    }
    
    // MARK: - Sleep Timer
    func startSleepTimer() {
        let now = Date()
        sleepStartTime = now
        isSleeping = true
        UserDefaults.standard.set(now.timeIntervalSince1970, forKey: sleepTimerKey)
        scheduleWakeUpNotifications()
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
    }
    
    func stopSleepTimer(quality: SleepQuality) {
        guard let start = sleepStartTime else { return }
        let record = SleepRecord(bedTime: start, wakeTime: Date(), quality: quality)
        records.append(record)
        saveRecords()
        
        isSleeping = false
        sleepStartTime = nil
        UserDefaults.standard.removeObject(forKey: sleepTimerKey)
        cancelWakeUpNotifications()
        showWakeUpSheet = false
        
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
    }
    
    func cancelSleepTimer() {
        isSleeping = false
        sleepStartTime = nil
        UserDefaults.standard.removeObject(forKey: sleepTimerKey)
        cancelWakeUpNotifications()
    }
    
    private func restoreSleepTimer() {
        let ts = UserDefaults.standard.double(forKey: sleepTimerKey)
        if ts > 0 {
            sleepStartTime = Date(timeIntervalSince1970: ts)
            isSleeping = true
        }
    }
    
    var elapsedSleepTime: String {
        guard let start = sleepStartTime else { return "" }
        let interval = Date().timeIntervalSince(start)
        let h = Int(interval) / 3600
        let m = (Int(interval) % 3600) / 60
        return "\(h)時間\(m)分"
    }
    
    // MARK: - Notifications
    private func scheduleWakeUpNotifications() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
        
        // Schedule reminder notifications at common wake times
        let wakeHours = [6, 7, 8, 9]
        for (i, hour) in wakeHours.enumerated() {
            let content = UNMutableNotificationContent()
            content.title = "おはようございます! ☀️"
            content.body = "起きたらタップして睡眠を記録しましょう"
            content.sound = .default
            content.categoryIdentifier = "WAKE_UP"
            
            var dateComponents = DateComponents()
            dateComponents.hour = hour
            dateComponents.minute = 0
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
            let request = UNNotificationRequest(identifier: "wakeUp_\(i)", content: content, trigger: trigger)
            center.add(request)
        }
    }
    
    private func cancelWakeUpNotifications() {
        let ids = (0..<4).map { "wakeUp_\($0)" }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }
    
    // MARK: - Motivation / Streaks
    var currentStreak: Int {
        let cal = Calendar.current
        var streak = 0
        var checkDate = cal.startOfDay(for: Date())
        
        while true {
            let hasRecord = records.contains { cal.isDate($0.wakeTime, inSameDayAs: checkDate) }
            if hasRecord {
                streak += 1
                guard let prev = cal.date(byAdding: .day, value: -1, to: checkDate) else { break }
                checkDate = prev
            } else {
                break
            }
        }
        return streak
    }
    
    var sleepScore: Int {
        guard !last7Days.isEmpty else { return 0 }
        let durationScore = min(averageDuration / 8.0, 1.0) * 40
        let qualityScore = (averageQualityScore / 4.0) * 40
        let consistencyScore = min(Double(last7Days.count) / 7.0, 1.0) * 20
        return Int(durationScore + qualityScore + consistencyScore)
    }
    
    var motivationMessage: String {
        let score = sleepScore
        let streak = currentStreak
        
        if isSleeping { return "おやすみなさい… 良い夢を 🌙" }
        if streak == 0 && records.isEmpty { return "最初の睡眠を記録してみましょう!" }
        
        if score >= 80 {
            let msgs = ["素晴らしい睡眠リズム! 💫", "完璧な睡眠習慣です! ✨", "この調子を維持しよう! 🌟"]
            return msgs[streak % msgs.count]
        } else if score >= 50 {
            let msgs = ["いい感じ! もう少しで理想的 🙌", "順調に改善中! 💪", "睡眠の質を上げていこう 🌈"]
            return msgs[streak % msgs.count]
        } else {
            let msgs = ["少しずつ改善していこう 🌱", "今日こそ早めに寝よう 🛌", "まずは7時間を目指そう 🎯"]
            return msgs[streak % msgs.count]
        }
    }
    
    // MARK: - Computed
    var recentRecords: [SleepRecord] {
        records.sorted { $0.wakeTime > $1.wakeTime }
    }
    
    var last7Days: [SleepRecord] {
        let sevenDaysAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        return records.filter { $0.wakeTime >= sevenDaysAgo }.sorted { $0.wakeTime > $1.wakeTime }
    }
    
    var averageDuration: Double {
        guard !last7Days.isEmpty else { return 0 }
        return last7Days.map { $0.durationHours }.reduce(0, +) / Double(last7Days.count)
    }
    
    var averageQualityScore: Double {
        guard !last7Days.isEmpty else { return 0 }
        let scores = last7Days.map { record -> Double in
            switch record.quality {
            case .great: return 4
            case .good: return 3
            case .fair: return 2
            case .poor: return 1
            }
        }
        return scores.reduce(0, +) / Double(scores.count)
    }
    
    var averageBedTime: String {
        guard !last7Days.isEmpty else { return "--:--" }
        let totalMinutes = last7Days.map { record -> Int in
            let comps = Calendar.current.dateComponents([.hour, .minute], from: record.bedTime)
            var mins = (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
            if mins < 720 { mins += 1440 }
            return mins
        }.reduce(0, +)
        var avgMins = totalMinutes / last7Days.count
        if avgMins >= 1440 { avgMins -= 1440 }
        let h = avgMins / 60
        let m = avgMins % 60
        return String(format: "%02d:%02d", h, m)
    }
    
    var averageWakeTime: String {
        guard !last7Days.isEmpty else { return "--:--" }
        let totalMinutes = last7Days.map { record -> Int in
            let comps = Calendar.current.dateComponents([.hour, .minute], from: record.wakeTime)
            return (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
        }.reduce(0, +)
        let avgMins = totalMinutes / last7Days.count
        let h = avgMins / 60
        let m = avgMins % 60
        return String(format: "%02d:%02d", h, m)
    }
    
    // MARK: - CRUD
    func addRecord() {
        let record = SleepRecord(
            bedTime: newBedTime,
            wakeTime: newWakeTime,
            quality: newQuality,
            notes: newNotes
        )
        records.append(record)
        saveRecords()
        resetAddForm()
        showAddSheet = false
    }
    
    func deleteRecord(_ record: SleepRecord) {
        records.removeAll { $0.id == record.id }
        saveRecords()
    }
    
    func startEdit(_ record: SleepRecord) {
        editingRecord = record
        editBedTime = record.bedTime
        editWakeTime = record.wakeTime
        editQuality = record.quality
        editNotes = record.notes
        showEditSheet = true
    }
    
    func saveEdit() {
        guard let editing = editingRecord,
              let index = records.firstIndex(where: { $0.id == editing.id }) else { return }
        records[index] = SleepRecord(
            id: editing.id,
            bedTime: editBedTime,
            wakeTime: editWakeTime,
            quality: editQuality,
            notes: editNotes
        )
        saveRecords()
        editingRecord = nil
        showEditSheet = false
    }
    
    func resetAddForm() {
        newBedTime = Calendar.current.date(bySettingHour: 23, minute: 0, second: 0, of: Date()) ?? Date()
        newWakeTime = Calendar.current.date(bySettingHour: 7, minute: 0, second: 0, of: Date()) ?? Date()
        newQuality = .good
        newNotes = ""
    }
    
    // MARK: - Persistence
    private func saveRecords() {
        if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    
    private func loadRecords() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([SleepRecord].self, from: data) {
            records = decoded
        }
    }
}
