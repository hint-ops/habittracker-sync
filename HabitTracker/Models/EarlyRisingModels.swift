import Foundation
import SwiftUI

// MARK: - Early Rising Support
struct EarlyRisingTracker: Identifiable, Codable {
    let id: UUID
    var targetWakeUpTime: Date
    var currentStreak: Int
    var longestStreak: Int
    var totalEarlyRises: Int
    var records: [EarlyRisingRecord]
    var bedTimeGoal: Date?
    var sleepDurationGoal: Int // minutes
    var alarmSound: String
    var smartAlarmEnabled: Bool
    
    init(id: UUID = UUID(), targetWakeUpTime: Date, bedTimeGoal: Date? = nil) {
        self.id = id
        self.targetWakeUpTime = targetWakeUpTime
        self.currentStreak = 0
        self.longestStreak = 0
        self.totalEarlyRises = 0
        self.records = []
        self.bedTimeGoal = bedTimeGoal
        self.sleepDurationGoal = 480 // 8 hours default
        self.alarmSound = " birds"
        self.smartAlarmEnabled = true
    }
}

struct EarlyRisingRecord: Identifiable, Codable {
    let id: UUID
    var date: Date
    var wakeUpTime: Date
    var targetTime: Date
    var bedTime: Date?
    var mood: WakeUpMood
    var energyLevel: Int // 1-5
    var notes: String
    var challenges: [MorningChallenge]
    var completed: Bool
    
    var isOnTime: Bool {
        let calendar = Calendar.current
        return calendar.compare(wakeUpTime, to: targetTime, toGranularity: .minute) != .orderedDescending
    }
    
    var sleepDuration: TimeInterval? {
        guard let bedTime = bedTime else { return nil }
        return wakeUpTime.timeIntervalSince(bedTime)
    }
}

enum WakeUpMood: String, Codable, CaseIterable {
    case refreshed = "refreshed"
    case good = "good"
    case tired = "tired"
    case exhausted = "exhausted"
    
    var emoji: String {
        switch self {
        case .refreshed: return "🌟"
        case .good: return "😊"
        case .tired: return "😴"
        case .exhausted: return "😫"
        }
    }
    
    var displayName: String {
        switch self {
        case .refreshed: return "スッキリ"
        case .good: return "良い"
        case .tired: return "眠い"
        case .exhausted: return "疲れた"
        }
    }
}

// MARK: - Morning Challenges
struct MorningChallenge: Identifiable, Codable {
    let id: UUID
    var type: MorningChallengeType
    var isCompleted: Bool
    var completedAt: Date?
    var points: Int
}

enum MorningChallengeType: String, Codable, CaseIterable {
    case stretch = "stretch"
    case drinkWater = "drinkWater"
    case meditate = "meditate"
    case sunlight = "sunlight"
    case coldShower = "coldShower"
    case journal = "journal"
    case breakfast = "breakfast"
    case exercise = "exercise"
    
    var displayName: String {
        switch self {
        case .stretch: return "朝ストレッチ"
        case .drinkWater: return "水を飲む"
        case .meditate: return "朝瞑想"
        case .sunlight: return "日光浴"
        case .coldShower: return "冷水シャワー"
        case .journal: return "朝日記"
        case .breakfast: return "朝食"
        case .exercise: return "軽い運動"
        }
    }
    
    var emoji: String {
        switch self {
        case .stretch: return "🧘"
        case .drinkWater: return "💧"
        case .meditate: return "🧠"
        case .sunlight: return "☀️"
        case .coldShower: return "🚿"
        case .journal: return "📓"
        case .breakfast: return "🍳"
        case .exercise: return "🏃"
        }
    }
    
    var description: String {
        switch self {
        case .stretch: return "5分間の朝ストレッチで体を目覚めさせよう"
        case .drinkWater: return "朝一杯の水で代謝を活性化"
        case .meditate: return "10分間の瞑想で心を整える"
        case .sunlight: return "15分間の日光浴で体内時計をリセット"
        case .coldShower: return "30秒の冷水シャワーでシャッキリ！"
        case .journal: return "3行の朝日記で今日の目標を整理"
        case .breakfast: return "栄養満点の朝食でエネルギーチャージ"
        case .exercise: return "20分の軽い運動で脳を活性化"
        }
    }
    
    var points: Int {
        switch self {
        case .stretch: return 10
        case .drinkWater: return 5
        case .meditate: return 20
        case .sunlight: return 15
        case .coldShower: return 25
        case .journal: return 10
        case .breakfast: return 10
        case .exercise: return 20
        }
    }
    
    var duration: Int { // seconds
        switch self {
        case .stretch: return 300
        case .drinkWater: return 60
        case .meditate: return 600
        case .sunlight: return 900
        case .coldShower: return 30
        case .journal: return 300
        case .breakfast: return 900
        case .exercise: return 1200
        }
    }
}

// MARK: - Morning Routine Templates
struct MorningRoutineTemplate {
    static let energizedMorning = [
        MorningChallengeType.drinkWater,
        .stretch,
        .sunlight,
        .breakfast
    ]
    
    static let mindfulMorning = [
        MorningChallengeType.meditate,
        .journal,
        .stretch,
        .breakfast
    ]
    
    static let activeMorning = [
        MorningChallengeType.exercise,
        .coldShower,
        .breakfast,
        .sunlight
    ]
    
    static let allTemplates: [(String, String, [MorningChallengeType])] = [
        ("エネルギーチャージ", "⚡", energizedMorning),
        ("マインドフル", "🧘", mindfulMorning),
        ("アクティブ", "🔥", activeMorning)
    ]
}

// MARK: - Sleep Analysis
struct SleepAnalysis: Codable {
    var averageSleepDuration: TimeInterval
    var averageBedTime: Date
    var averageWakeTime: Date
    var sleepConsistency: Double // 0-1
    var qualityTrend: [SleepQualityData]
    var recommendations: [String]
}

struct SleepQualityData: Identifiable, Codable {
    let id: UUID
    var date: Date
    var duration: TimeInterval
    var quality: Int // 1-5
    
    init(id: UUID = UUID(), date: Date, duration: TimeInterval, quality: Int) {
        self.id = id
        self.date = date
        self.duration = duration
        self.quality = quality
    }
}

// MARK: - Smart Alarm Settings
struct SmartAlarmSettings: Codable {
    var wakeUpWindow: Int // minutes before target time
    var alarmSounds: [String]
    var vibrationPattern: VibrationPattern
    var snoozeEnabled: Bool
    var snoozeDuration: Int // minutes
}

enum VibrationPattern: String, Codable, CaseIterable {
    case gentle = "gentle"
    case normal = "normal"
    case strong = "strong"
    case progressive = "progressive"
    
    var displayName: String {
        switch self {
        case .gentle: return "優しい"
        case .normal: return "普通"
        case .strong: return "強い"
        case .progressive: return "徐々に強く"
        }
    }
}

// MARK: - Motivational Quotes for Morning
struct MorningMotivation {
    static let quotes = [
        "早起きは三文の徳",
        "朝の1時間は夜の2時間に相当する",
        "今日という日は残りの人生の最初の日",
        "早起きの鳥は虫を捕らえる",
        "朝の成功が1日の成功を決める",
        "完璧な朝が完璧な1日を作る",
        "早起きする人は成功に近づく",
        "朝の静寂が最高のアイデアを生む",
        "目覚めた瞬間が人生のスタート",
        "朝の習慣が人生の質を決める"
    ]
    
    static let benefits = [
        ("生産性向上", "朝は集中力が高く、重要な仕事を進めやすい"),
        ("メンタルヘルス", "朝の余裕がストレスを軽減する"),
        ("創造性", "朝の静寂が創造的思考を促進する"),
        ("規則正しい生活", "体内時計が整い、睡眠の質が向上する"),
        ("時間の余裕", "朝の準備時間が増え、慌てなくなる")
    ]
    
    static func randomQuote() -> String {
        return quotes.randomElement() ?? quotes[0]
    }
}

// MARK: - Early Rising Stats
struct EarlyRisingStats: Codable {
    var totalDaysTracked: Int
    var onTimePercentage: Double
    var averageWakeTime: Date
    var bestStreak: Int
    var totalPoints: Int
    
    var level: Int {
        return totalPoints / 100 + 1
    }
    
    var title: String {
        switch level {
        case 1: return "朝活ビギナー"
        case 2: return "早起き見習い"
        case 3: return "朝活達人"
        case 4: return "早起きマスター"
        case 5...: return "朝活レジェンド"
        default: return "朝活ビギナー"
        }
    }
}
