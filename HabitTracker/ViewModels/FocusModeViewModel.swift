import SwiftUI
import Combine

class FocusModeViewModel: ObservableObject {
    @Published var timerState: TimerState = .idle
    @Published var timeRemaining: TimeInterval = 25 * 60
    @Published var totalFocusTimeToday: TimeInterval = 0
    @Published var sessionsCompletedToday: Int = 0
    @Published var selectedTask: FocusTask?
    @Published var tasks: [FocusTask] = []
    @Published var isSoundEnabled = true
    @Published var isDNDEnabled = true
    @Published var selectedDuration: FocusDuration = .pomodoro
    @Published var breakTimeRemaining: TimeInterval = 5 * 60
    @Published var currentSessionLog: FocusSessionLog?
    
    private var timer: AnyCancellable?
    private let dataService = DataService.shared
    
    let availableDurations: [FocusDuration] = [.short, .pomodoro, .long, .extended]
    
    init() {
        loadTasks()
        loadTodayStats()
    }
    
    // MARK: - Timer Control
    func startFocus() {
        guard timerState == .idle || timerState == .paused else { return }
        
        if timerState == .idle {
            timeRemaining = selectedDuration.duration
            currentSessionLog = FocusSessionLog(
                taskId: selectedTask?.id,
                startTime: Date(),
                duration: selectedDuration.duration,
                isDNDEnabled: isDNDEnabled
            )
        }
        
        timerState = .focusing
        
        // Enable DND if needed
        if isDNDEnabled {
            enableDoNotDisturb()
        }
        
        // Start timer
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }
    
    func pauseFocus() {
        timerState = .paused
        timer?.cancel()
    }
    
    func stopFocus() {
        timer?.cancel()
        timerState = .idle
        timeRemaining = selectedDuration.duration
        
        // Log incomplete session if it was running
        if let session = currentSessionLog {
            var completedSession = session
            completedSession.endTime = Date()
            completedSession.completed = false
            saveSessionLog(completedSession)
        }
        
        currentSessionLog = nil
        disableDoNotDisturb()
    }
    
    func skipBreak() {
        timer?.cancel()
        timerState = .idle
        timeRemaining = selectedDuration.duration
        breakTimeRemaining = selectedDuration.breakDuration
    }
    
    private func tick() {
        if timerState == .focusing {
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                completeFocusSession()
            }
        } else if timerState == .break {
            if breakTimeRemaining > 0 {
                breakTimeRemaining -= 1
            } else {
                endBreak()
            }
        }
    }
    
    private func completeFocusSession() {
        timer?.cancel()
        sessionsCompletedToday += 1
        totalFocusTimeToday += selectedDuration.duration
        
        // Log completed session
        if var session = currentSessionLog {
            session.endTime = Date()
            session.completed = true
            saveSessionLog(session)
        }
        
        // Play completion sound
        if isSoundEnabled {
            playCompletionSound()
        }
        
        // Start break
        timerState = .break
        breakTimeRemaining = selectedDuration.breakDuration
        
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }
    
    private func endBreak() {
        timer?.cancel()
        timerState = .idle
        timeRemaining = selectedDuration.duration
        breakTimeRemaining = selectedDuration.breakDuration
        currentSessionLog = nil
        disableDoNotDisturb()
    }
    
    // MARK: - Task Management
    func addTask(name: String, emoji: String = "📚", category: FocusCategory = .work) {
        let task = FocusTask(name: name, emoji: emoji, category: category)
        tasks.append(task)
        saveTasks()
    }
    
    func deleteTask(_ task: FocusTask) {
        tasks.removeAll { $0.id == task.id }
        if selectedTask?.id == task.id {
            selectedTask = nil
        }
        saveTasks()
    }
    
    func selectTask(_ task: FocusTask) {
        selectedTask = task
    }
    
    // MARK: - Data Persistence
    private func saveTasks() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(encoded, forKey: "focusTasks")
        }
    }
    
    private func loadTasks() {
        guard let data = UserDefaults.standard.data(forKey: "focusTasks"),
              let loadedTasks = try? JSONDecoder().decode([FocusTask].self, from: data) else {
            // Default tasks
            tasks = [
                FocusTask(name: "学習・勉強", emoji: "📚", category: .learning),
                FocusTask(name: "仕事・作業", emoji: "💼", category: .work),
                FocusTask(name: "瞑想・リラックス", emoji: "🧘", category: .mindfulness),
                FocusTask(name: "創作活動", emoji: "🎨", category: .creative)
            ]
            return
        }
        tasks = loadedTasks
    }
    
    private func saveSessionLog(_ log: FocusSessionLog) {
        var logs = loadSessionLogs()
        logs.append(log)
        
        if let encoded = try? JSONEncoder().encode(logs) {
            UserDefaults.standard.set(encoded, forKey: "focusSessionLogs")
        }
    }
    
    private func loadSessionLogs() -> [FocusSessionLog] {
        guard let data = UserDefaults.standard.data(forKey: "focusSessionLogs"),
              let logs = try? JSONDecoder().decode([FocusSessionLog].self, from: data) else {
            return []
        }
        return logs
    }
    
    private func loadTodayStats() {
        let calendar = Calendar.current
        let today = Date()
        
        let logs = loadSessionLogs().filter { log in
            calendar.isDate(log.startTime, inSameDayAs: today)
        }
        
        sessionsCompletedToday = logs.filter { $0.completed }.count
        totalFocusTimeToday = logs.filter { $0.completed }.reduce(0) { $0 + $1.duration }
    }
    
    // MARK: - DND Control
    private func enableDoNotDisturb() {
        // In a real app, this would use Focus Filters API
        // For now, we'll just track the state
        print("Do Not Disturb enabled")
    }
    
    private func disableDoNotDisturb() {
        print("Do Not Disturb disabled")
    }
    
    // MARK: - Sound
    private func playCompletionSound() {
        // In a real app, this would play a sound
        // NotificationManager.shared.playSound(named: "focus_complete")
    }
    
    // MARK: - Helpers
    var progress: Double {
        return 1.0 - (timeRemaining / selectedDuration.duration)
    }
    
    var breakProgress: Double {
        return 1.0 - (breakTimeRemaining / selectedDuration.breakDuration)
    }
    
    var formattedTime: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var formattedBreakTime: String {
        let minutes = Int(breakTimeRemaining) / 60
        let seconds = Int(breakTimeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var formattedTotalFocusTime: String {
        let hours = Int(totalFocusTimeToday) / 3600
        let minutes = (Int(totalFocusTimeToday) % 3600) / 60
        if hours > 0 {
            return "\(hours)時間 \(minutes)分"
        } else {
            return "\(minutes)分"
        }
    }
}

// MARK: - Models
struct FocusTask: Identifiable, Codable {
    let id: UUID
    var name: String
    var emoji: String
    var category: FocusCategory
    var totalSessions: Int
    var totalFocusTime: TimeInterval
    
    init(id: UUID = UUID(), name: String, emoji: String, category: FocusCategory, totalSessions: Int = 0, totalFocusTime: TimeInterval = 0) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.category = category
        self.totalSessions = totalSessions
        self.totalFocusTime = totalFocusTime
    }
}

enum FocusCategory: String, Codable, CaseIterable {
    case work = "work"
    case learning = "learning"
    case mindfulness = "mindfulness"
    case creative = "creative"
    case exercise = "exercise"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .work: return "仕事"
        case .learning: return "学習"
        case .mindfulness: return "マインドフルネス"
        case .creative: return "創作"
        case .exercise: return "運動"
        case .other: return "その他"
        }
    }
    
    var color: Color {
        switch self {
        case .work: return .blue
        case .learning: return .purple
        case .mindfulness: return .indigo
        case .creative: return .pink
        case .exercise: return .green
        case .other: return .gray
        }
    }
    
    var icon: String {
        switch self {
        case .work: return "briefcase.fill"
        case .learning: return "book.fill"
        case .mindfulness: return "brain.head.profile"
        case .creative: return "paintbrush.fill"
        case .exercise: return "figure.run"
        case .other: return "tag.fill"
        }
    }
}

struct FocusDuration: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let duration: TimeInterval
    let breakDuration: TimeInterval
    let description: String
    
    static let short = FocusDuration(name: "ショート", duration: 15 * 60, breakDuration: 3 * 60, description: "15分集中 + 3分休憩")
    static let pomodoro = FocusDuration(name: "ポモドーロ", duration: 25 * 60, breakDuration: 5 * 60, description: "25分集中 + 5分休憩")
    static let long = FocusDuration(name: "ロング", duration: 45 * 60, breakDuration: 10 * 60, description: "45分集中 + 10分休憩")
    static let extended = FocusDuration(name: "エクステンデッド", duration: 60 * 60, breakDuration: 15 * 60, description: "60分集中 + 15分休憩")
    
    static var allCases: [FocusDuration] {
        return [short, pomodoro, long, extended]
    }
}

struct FocusSessionLog: Identifiable, Codable {
    let id: UUID
    let taskId: UUID?
    let startTime: Date
    var endTime: Date?
    let duration: TimeInterval
    let isDNDEnabled: Bool
    var completed: Bool
    var notes: String?
    
    init(id: UUID = UUID(), taskId: UUID?, startTime: Date, endTime: Date? = nil, duration: TimeInterval, isDNDEnabled: Bool, completed: Bool = false, notes: String? = nil) {
        self.id = id
        self.taskId = taskId
        self.startTime = startTime
        self.endTime = endTime
        self.duration = duration
        self.isDNDEnabled = isDNDEnabled
        self.completed = completed
        self.notes = notes
    }
}

enum TimerState {
    case idle, focusing, paused, `break`
    
    var displayName: String {
        switch self {
        case .idle: return "準備完了"
        case .focusing: return "集中中"
        case .paused: return "一時停止"
        case .break: return "休憩中"
        }
    }
    
    var color: Color {
        switch self {
        case .idle: return .gray
        case .focusing: return .turquoise
        case .paused: return .orange
        case .break: return .green
        }
    }
}
