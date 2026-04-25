import Foundation
import SwiftUI

class BathViewModel: ObservableObject {
    @Published var records: [BathRecord] = []
    @Published var showAddSheet = false
    @Published var showEditSheet = false
    
    // Bath timer
    @Published var isBathing = false
    @Published var bathStartTime: Date?
    @Published var showFinishSheet = false
    
    // Add form
    @Published var newStartTime: Date = Calendar.current.date(bySettingHour: 21, minute: 30, second: 0, of: Date()) ?? Date()
    @Published var newEndTime: Date = Calendar.current.date(bySettingHour: 22, minute: 0, second: 0, of: Date()) ?? Date()
    @Published var newTemperature: String = ""
    @Published var newSatisfaction: BathSatisfaction = .good
    @Published var newNotes: String = ""
    
    // Edit form
    @Published var editingRecord: BathRecord?
    @Published var editStartTime: Date = Date()
    @Published var editEndTime: Date = Date()
    @Published var editTemperature: String = ""
    @Published var editSatisfaction: BathSatisfaction = .good
    @Published var editNotes: String = ""
    
    private let storageKey = "bathRecords"
    private let bathTimerKey = "bathTimerStartTime"
    
    init() {
        loadRecords()
        restoreBathTimer()
    }
    
    // MARK: - Bath Timer
    func startBathTimer() {
        let now = Date()
        bathStartTime = now
        isBathing = true
        UserDefaults.standard.set(now.timeIntervalSince1970, forKey: bathTimerKey)
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
    }
    
    func stopBathTimer(satisfaction: BathSatisfaction) {
        guard let start = bathStartTime else { return }
        let temp = Int(newTemperature)
        let record = BathRecord(startTime: start, endTime: Date(), temperature: temp, satisfaction: satisfaction, notes: newNotes)
        records.append(record)
        saveRecords()
        
        isBathing = false
        bathStartTime = nil
        UserDefaults.standard.removeObject(forKey: bathTimerKey)
        showFinishSheet = false
        resetAddForm()
        
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
    }
    
    func cancelBathTimer() {
        isBathing = false
        bathStartTime = nil
        UserDefaults.standard.removeObject(forKey: bathTimerKey)
    }
    
    private func restoreBathTimer() {
        let ts = UserDefaults.standard.double(forKey: bathTimerKey)
        if ts > 0 {
            bathStartTime = Date(timeIntervalSince1970: ts)
            isBathing = true
        }
    }
    
    var elapsedBathTime: String {
        guard let start = bathStartTime else { return "" }
        let interval = Date().timeIntervalSince(start)
        let m = Int(interval) / 60
        let s = Int(interval) % 60
        return "\(m)分\(s)秒"
    }
    
    // MARK: - Early Bath Timing
    private let idealBathHour = 21
    private let idealBathMinute = 0
    
    var idealBathTime: Date {
        Calendar.current.date(bySettingHour: idealBathHour, minute: idealBathMinute, second: 0, of: Date()) ?? Date()
    }
    
    var idealBathTimeFormatted: String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: idealBathTime)
    }
    
    var todayBathStartTime: Date? {
        let cal = Calendar.current
        return records.filter { cal.isDate($0.startTime, inSameDayAs: Date()) }
            .sorted { $0.startTime > $1.startTime }
            .first?.startTime
    }
    
    var todayBathStartTimeFormatted: String? {
        guard let time = todayBathStartTime else { return nil }
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: time)
    }
    
    var isBathTimeGood: Bool {
        guard let start = todayBathStartTime else { return false }
        return start < idealBathTime
    }
    
    var bathTimingMessage: String? {
        guard let start = todayBathStartTime else { return nil }
        let diffMins = Int(abs(start.timeIntervalSince(idealBathTime)) / 60)
        if start < idealBathTime {
            return "目標より\(diffMins)分早く入浴しました！👏"
        } else {
            return "目標より\(diffMins)分遅れました。明日はもう少し早く！"
        }
    }
    
    var timeUntilIdealBath: String {
        let now = Date()
        let diff = idealBathTime.timeIntervalSince(now)
        if diff > 0 {
            let h = Int(diff) / 3600
            let m = (Int(diff) % 3600) / 60
            if h > 0 {
                return "目標まであと\(h)時間\(m)分"
            } else {
                return "目標まであと\(m)分"
            }
        } else {
            let past = Int(abs(diff)) / 60
            return "目標時間を\(past)分過ぎています"
        }
    }
    
    // MARK: - Stats
    var last7Days: [BathRecord] {
        let sevenDaysAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        return records.filter { $0.endTime >= sevenDaysAgo }.sorted { $0.endTime > $1.endTime }
    }
    
    var averageDurationMinutes: Double {
        guard !last7Days.isEmpty else { return 0 }
        return Double(last7Days.map { $0.durationMinutes }.reduce(0, +)) / Double(last7Days.count)
    }
    
    var averageSatisfactionScore: Double {
        guard !last7Days.isEmpty else { return 0 }
        let scores = last7Days.map { record -> Double in
            switch record.satisfaction {
            case .great: return 4
            case .good: return 3
            case .fair: return 2
            case .poor: return 1
            }
        }
        return scores.reduce(0, +) / Double(scores.count)
    }
    
    var bathScore: Int {
        guard !last7Days.isEmpty else { return 0 }
        let durationScore = min(averageDurationMinutes / 20.0, 1.0) * 30
        let satScore = (averageSatisfactionScore / 4.0) * 30
        let timingScore = averageTimingScore
        return min(Int(durationScore + satScore + timingScore), 100)
    }
    
    private var averageTimingScore: Double {
        let cal = Calendar.current
        let todayStart = cal.startOfDay(for: Date())
        guard let idealToday = cal.date(bySettingHour: idealBathHour, minute: idealBathMinute, second: 0, of: todayStart) else { return 0 }
        
        let scores = last7Days.compactMap { record -> Double? in
            let diffHours = idealToday.timeIntervalSince(record.startTime) / 3600
            if diffHours >= 0 {
                return min(diffHours / 3.0, 1.0) * 40
            } else {
                return max(40 + diffHours * 15, 0)
            }
        }
        guard !scores.isEmpty else { return 0 }
        return scores.reduce(0, +) / Double(scores.count)
    }
    
    var motivationMessage: String {
        if isBathing { return "リラックスして… 良いお風呂を 🛁" }
        if records.isEmpty { return "最初の入浴を記録してみましょう!" }
        if let start = todayBathStartTime {
            if isBathTimeGood {
                let mins = Int(idealBathTime.timeIntervalSince(start) / 60)
                return "今日は目標より\(mins)分早く入浴しました！すばらしい �"
            } else {
                let mins = Int(start.timeIntervalSince(idealBathTime) / 60)
                return "明日は\(mins)分早く入浴を目指しましょう 🌙"
            }
        }
        let now = Date()
        let diff = idealBathTime.timeIntervalSince(now)
        if diff > 0 {
            let h = Int(diff) / 3600
            let m = (Int(diff) % 3600) / 60
            if h > 0 {
                return "目標入浴時間\(idealBathTimeFormatted)まであと\(h)時間\(m)分です 🛁"
            } else {
                return "目標入浴時間\(idealBathTimeFormatted)まであと\(m)分です �"
            }
        } else {
            let past = Int(abs(diff)) / 60
            return "目標時間\(idealBathTimeFormatted)を\(past)分過ぎています。早めに入浴を！"
        }
    }
    
    // MARK: - CRUD
    func addRecord() {
        let temp = Int(newTemperature)
        let record = BathRecord(
            startTime: newStartTime,
            endTime: newEndTime,
            temperature: temp,
            satisfaction: newSatisfaction,
            notes: newNotes
        )
        records.append(record)
        saveRecords()
        resetAddForm()
        showAddSheet = false
    }
    
    func deleteRecord(_ record: BathRecord) {
        records.removeAll { $0.id == record.id }
        saveRecords()
    }
    
    func startEdit(_ record: BathRecord) {
        editingRecord = record
        editStartTime = record.startTime
        editEndTime = record.endTime
        editTemperature = record.temperature.map(String.init) ?? ""
        editSatisfaction = record.satisfaction
        editNotes = record.notes
        showEditSheet = true
    }
    
    func saveEdit() {
        guard let editing = editingRecord,
              let index = records.firstIndex(where: { $0.id == editing.id }) else { return }
        records[index] = BathRecord(
            id: editing.id,
            startTime: editStartTime,
            endTime: editEndTime,
            temperature: Int(editTemperature),
            satisfaction: editSatisfaction,
            notes: editNotes
        )
        saveRecords()
        editingRecord = nil
        showEditSheet = false
    }
    
    func resetAddForm() {
        newStartTime = Calendar.current.date(bySettingHour: 21, minute: 30, second: 0, of: Date()) ?? Date()
        newEndTime = Calendar.current.date(bySettingHour: 22, minute: 0, second: 0, of: Date()) ?? Date()
        newTemperature = ""
        newSatisfaction = .good
        newNotes = ""
    }
    
    // MARK: - Persistence
    private func saveRecords() {
        if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    
    func loadRecords() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([BathRecord].self, from: data) {
            records = decoded
        }
    }
}
