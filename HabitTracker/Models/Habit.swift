import Foundation
import SwiftData
import SwiftUI

@Model
final class Habit {
    var id: UUID
    var name: String
    var emoji: String
    var color: String
    var targetDays: [Int] // 0=Sun, 1=Mon, etc.
    
    @Relationship(deleteRule: .cascade, inverse: \HabitRecord.habit)
    var records: [HabitRecord] = []
    
    var reminderTime: Date?
    var createdAt: Date
    var sortOrder: Int
    var memo: String?
    var achievementMessage: String?
    var skipDates: [Date] = []
    var isPaused: Bool
    var categoryRawValue: String

    /// 時間帯 (朝/昼/夜/いつでも)
    var momentRawValue: String = HabitMoment.anytime.rawValue
    /// 週あたりの目標回数 (0 = 目標なし, 1-7)
    var weeklyGoal: Int = 0
    /// セーフデイを使った日付 (月1回まで, ストリーク救済)
    var safeDates: [Date] = []

    // MARK: - Schedule (柔軟な実施日指定)
    /// スケジュールタイプ: weekly / specificDates / interval / frequency
    var scheduleTypeRawValue: String = HabitScheduleType.weekly.rawValue
    /// specificDates用: 実施予定の特定日付 (startOfDay)
    var specificDates: [Date] = []
    /// interval用: N日ごと (2=1日おき)
    var intervalDays: Int = 2
    /// interval用: 起点日
    var intervalAnchor: Date = Date()
    /// frequency用: 期間あたり回数 (任意の日に実施可)
    var frequencyCount: Int = 3
    /// frequency用: 期間 (week/month)
    var frequencyPeriodRawValue: String = HabitFrequencyPeriod.week.rawValue
    /// monthlyWeekday用: 第N週の曜日スロットをJSONシリアライズして格納
    var monthlyWeekdayJSON: String = "[]"
    /// 追加日付: どのスケジュールでもピン留めで加算できる日付
    var additionalDates: [Date] = []
    /// 除外日付: 予定日だが今回はスキップしたい日
    var excludedDates: [Date] = []

    // MARK: - Icon
    /// icon type: emoji / sfSymbol
    var iconTypeRawValue: String = HabitIconType.emoji.rawValue
    /// SF Symbol 名 (iconType=sfSymbolの場合のみ使用)
    var sfSymbolName: String = "star.fill"

    // MARK: - Workout 連携
    /// 連携するWorkoutType (raw)。該当運動を記録したら自動で完了
    var linkedWorkoutTypeRawValue: String?

    // MARK: - Piano 連携
    /// 連携するPianoPracticePlanのID
    var linkedPianoPlanId: UUID?

    // MARK: - Manga 連携
    /// 連携するMangaReadingPlanのID
    var linkedMangaPlanId: UUID?

    @Transient
    var scheduleType: HabitScheduleType {
        get { HabitScheduleType(rawValue: scheduleTypeRawValue) ?? .weekly }
        set { scheduleTypeRawValue = newValue.rawValue }
    }

    @Transient
    var frequencyPeriod: HabitFrequencyPeriod {
        get { HabitFrequencyPeriod(rawValue: frequencyPeriodRawValue) ?? .week }
        set { frequencyPeriodRawValue = newValue.rawValue }
    }

    @Transient
    var iconType: HabitIconType {
        get { HabitIconType(rawValue: iconTypeRawValue) ?? .emoji }
        set { iconTypeRawValue = newValue.rawValue }
    }

    @Transient
    var linkedWorkoutType: WorkoutType? {
        get { linkedWorkoutTypeRawValue.flatMap(WorkoutType.init(rawValue:)) }
        set { linkedWorkoutTypeRawValue = newValue?.rawValue }
    }

    @Transient
    var linkedPianoPlan: PianoPracticePlan? {
        get { nil } // SwiftData fetch required in context; placeholder for binding logic
        set { linkedPianoPlanId = newValue?.id }
    }

    @Transient
    var linkedMangaPlan: MangaReadingPlan? {
        get { nil } // SwiftData fetch required in context; placeholder for binding logic
        set { linkedMangaPlanId = newValue?.id }
    }

    @Transient
    var monthlyWeekdaySlots: [MonthlyWeekdaySlot] {
        get {
            guard let data = monthlyWeekdayJSON.data(using: .utf8) else { return [] }
            return (try? JSONDecoder().decode([MonthlyWeekdaySlot].self, from: data)) ?? []
        }
        set {
            if let data = try? JSONEncoder().encode(newValue),
               let str = String(data: data, encoding: .utf8) {
                monthlyWeekdayJSON = str
            }
        }
    }

    @Transient
    var category: HabitCategory {
        get { HabitCategory(rawValue: categoryRawValue) ?? .other }
        set { categoryRawValue = newValue.rawValue }
    }

    @Transient
    var moment: HabitMoment {
        get { HabitMoment(rawValue: momentRawValue) ?? .anytime }
        set { momentRawValue = newValue.rawValue }
    }
    
    init(id: UUID = UUID(), name: String, emoji: String, color: String, targetDays: [Int], reminderTime: Date? = nil, sortOrder: Int = 0, memo: String? = nil, achievementMessage: String? = nil, skipDates: [Date] = [], isPaused: Bool = false, categoryRawValue: String = HabitCategory.other.rawValue, linkedPianoPlanId: UUID? = nil, linkedMangaPlanId: UUID? = nil) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.color = color
        self.targetDays = targetDays
        self.reminderTime = reminderTime
        self.createdAt = Date()
        self.sortOrder = sortOrder
        self.memo = memo
        self.achievementMessage = achievementMessage
        self.skipDates = skipDates
        self.isPaused = isPaused
        self.categoryRawValue = categoryRawValue
        self.linkedPianoPlanId = linkedPianoPlanId
        self.linkedMangaPlanId = linkedMangaPlanId
    }
    
    var streak: Int {
        calculateStreak()
    }
    
    var completionRate: Double {
        guard !records.isEmpty else { return 0 }
        let completed = records.filter { $0.completed }.count
        return Double(completed) / Double(records.count)
    }
    
    // MARK: - Schedule Evaluation

    /// 指定日が「実施予定日」か判定 (スケジュールタイプ対応)
    func isTargetDay(on date: Date) -> Bool {
        let cal = Calendar.current
        let day = cal.startOfDay(for: date)

        // 除外日付: 最優先で非ターゲット化
        if excludedDates.contains(where: { cal.isDate($0, inSameDayAs: day) }) {
            return false
        }
        // 追加日付: 常にターゲット化
        if additionalDates.contains(where: { cal.isDate($0, inSameDayAs: day) }) {
            return true
        }

        switch scheduleType {
        case .weekly:
            let weekday = cal.component(.weekday, from: day) - 1
            return targetDays.contains(weekday)
        case .specificDates:
            return specificDates.contains { cal.isDate($0, inSameDayAs: day) }
        case .interval:
            let anchor = cal.startOfDay(for: intervalAnchor)
            guard let diff = cal.dateComponents([.day], from: anchor, to: day).day else { return false }
            let step = max(1, intervalDays)
            return diff >= 0 && diff % step == 0
        case .frequency:
            return true
        case .monthlyWeekday:
            let weekday = cal.component(.weekday, from: day) - 1
            let weekOfMonth = Self.weekOfMonth(for: day, calendar: cal)
            return monthlyWeekdaySlots.contains { slot in
                slot.weekday == weekday && slot.week == weekOfMonth
            }
        }
    }

    /// 指定日の「月内第何週目」を返す (1〜5, 5=最終週)
    static func weekOfMonth(for date: Date, calendar: Calendar = .current) -> Int {
        let day = calendar.component(.day, from: date)
        let base = (day - 1) / 7 + 1 // 1,2,3,4,5
        // 最終週を 5 に統一 (第5週を5と呼ぶ)
        return min(base, 5)
    }

    private func calculateStreak() -> Int {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let completedDays = Set(records.filter(\.completed).map { cal.startOfDay(for: $0.date) })
        let safeDaysSet = Set(safeDates.map { cal.startOfDay(for: $0) })

        switch scheduleType {
        case .frequency:
            // 頻度タイプ: 直近の期間単位で連続達成数を数える
            return frequencyStreak(today: today, completedDays: completedDays)
        default:
            break
        }

        var streak = 0
        var cursor: Date = today

        if !completedDays.contains(today) && !safeDaysSet.contains(today) {
            guard let yesterday = cal.date(byAdding: .day, value: -1, to: today) else { return 0 }
            cursor = yesterday
        }

        while completedDays.contains(cursor) || safeDaysSet.contains(cursor) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: cursor) else { break }
            // Skip non-target days without penalty
            if !isTargetDay(on: prev) {
                cursor = prev
                continue
            }
            cursor = prev
        }
        return streak
    }

    /// 頻度タイプ用ストリーク: 直近の期間を遡って目標達成していた期間数を数える
    private func frequencyStreak(today: Date, completedDays: Set<Date>) -> Int {
        let cal = Calendar.current
        let component: Calendar.Component = frequencyPeriod == .week ? .weekOfYear : .month
        var periodStart: Date = {
            if frequencyPeriod == .week {
                let weekday = cal.component(.weekday, from: today) - 1
                return cal.date(byAdding: .day, value: -weekday, to: today) ?? today
            } else {
                let comps = cal.dateComponents([.year, .month], from: today)
                return cal.date(from: comps) ?? today
            }
        }()
        var streak = 0
        while true {
            let periodEnd = cal.date(byAdding: component, value: 1, to: periodStart) ?? periodStart
            let count = completedDays.filter { $0 >= periodStart && $0 < periodEnd }.count
            if count >= frequencyCount {
                streak += 1
                periodStart = cal.date(byAdding: component, value: -1, to: periodStart) ?? periodStart
            } else {
                break
            }
        }
        return streak
    }

    /// 今月セーフデイを使用済みか
    var safeDayUsedThisMonth: Bool {
        let cal = Calendar.current
        let now = Date()
        return safeDates.contains { cal.isDate($0, equalTo: now, toGranularity: .month) }
    }

    /// セーフデイ使用可能か
    func canUseSafeDay(on date: Date = Date()) -> Bool {
        let cal = Calendar.current
        let day = cal.startOfDay(for: date)
        guard isTargetDay(on: day), !isPaused else { return false }
        let alreadyCompleted = records.contains { cal.isDate($0.date, inSameDayAs: day) && $0.completed }
        if alreadyCompleted { return false }
        return !safeDayUsedThisMonth
    }
    
    func isCompletedToday() -> Bool {
        let today = Calendar.current.startOfDay(for: Date())
        return records.contains { record in
            Calendar.current.isDate(record.date, inSameDayAs: today) && record.completed
        }
    }

    /// 過去最高ストリーク
    var bestStreak: Int {
        let completedDays = records.filter { $0.completed }
            .map { Calendar.current.startOfDay(for: $0.date) }
            .sorted()
        guard !completedDays.isEmpty else { return 0 }
        var best = 1
        var current = 1
        for i in 1..<completedDays.count {
            if let diff = Calendar.current.dateComponents([.day], from: completedDays[i-1], to: completedDays[i]).day, diff == 1 {
                current += 1
                best = max(best, current)
            } else if completedDays[i] != completedDays[i-1] {
                current = 1
            }
        }
        return best
    }

    /// 今週の完了数 (日〜土)
    var thisWeekCompletionCount: Int {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let weekday = cal.component(.weekday, from: today) - 1
        let weekStart = cal.date(byAdding: .day, value: -weekday, to: today) ?? today
        return records.filter {
            $0.completed && $0.date >= weekStart && $0.date < cal.date(byAdding: .day, value: 7, to: weekStart)!
        }.count
    }

    enum HeatCell { case notTarget, notCompleted, completed, safeDay }

    /// 直近weeks週のヒートマップデータ
    func heatmapCells(weeks: Int = 12) -> [Date: HeatCell] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let totalDays = weeks * 7
        guard let start = cal.date(byAdding: .day, value: -(totalDays - 1), to: today) else { return [:] }

        let completedDays = Set(records.filter(\.completed).map { cal.startOfDay(for: $0.date) })
        let recordedDays = Set(records.map { cal.startOfDay(for: $0.date) })
        let safeDaysSet = Set(safeDates.map { cal.startOfDay(for: $0) })

        var result: [Date: HeatCell] = [:]
        for i in 0..<totalDays {
            guard let day = cal.date(byAdding: .day, value: i, to: start) else { continue }
            let isTarget = isTargetDay(on: day)
            if !isTarget {
                result[day] = .notTarget
            } else if safeDaysSet.contains(day) {
                result[day] = .safeDay
            } else if completedDays.contains(day) {
                result[day] = .completed
            } else if recordedDays.contains(day) || day < today {
                result[day] = .notCompleted
            } else {
                result[day] = .notTarget
            }
        }
        return result
    }

    /// 直近12週の日毎完了マップ (ヒートマップ用)
    /// - Returns: [日付(startOfDay): 完了かどうか(nil=対象外, false=未完了, true=完了)]
    func heatmapData(weeks: Int = 12) -> [Date: Bool?] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let totalDays = weeks * 7
        guard let start = cal.date(byAdding: .day, value: -(totalDays - 1), to: today) else { return [:] }

        // 完了日のセット
        let completedDays = Set(records.filter(\.completed).map { cal.startOfDay(for: $0.date) })
        // 記録（未完了も）がある日
        let recordedDays = Set(records.map { cal.startOfDay(for: $0.date) })

        var result: [Date: Bool?] = [:]
        for i in 0..<totalDays {
            guard let day = cal.date(byAdding: .day, value: i, to: start) else { continue }
            let isTarget = isTargetDay(on: day)
            if !isTarget {
                result[day] = nil
            } else if completedDays.contains(day) {
                result[day] = true
            } else if recordedDays.contains(day) || day < today {
                result[day] = false
            } else {
                result[day] = nil // まだ未来
            }
        }
        return result
    }

    /// マイルストーン候補（ストリーク記念）
    static let milestones: [Int] = [3, 7, 14, 30, 60, 100, 200, 365]

    /// 今ストリークがマイルストーン（ちょうど到達）かどうか
    var justReachedMilestone: Int? {
        Self.milestones.first(where: { $0 == streak })
    }
}

@Model
final class HabitRecord {
    var id: UUID
    var date: Date
    var completed: Bool
    var note: String?
    
    var habit: Habit?
    
    init(id: UUID = UUID(), date: Date, completed: Bool, note: String? = nil) {
        self.id = id
        self.date = date
        self.completed = completed
        self.note = note
    }
}

// MARK: - Schedule Type (柔軟な実施日指定)
enum HabitScheduleType: String, CaseIterable, Codable {
    case weekly          // 曜日指定 (既存の targetDays を使用)
    case specificDates   // 特定日付のみをピック
    case interval        // N日ごと
    case frequency       // 期間(週/月)あたり N回 (任意の日)
    case monthlyWeekday  // 月内N週目の曜日 (例: 第2・第4月曜)

    var displayName: String {
        switch self {
        case .weekly: return "曜日指定"
        case .specificDates: return "特定日付のみ"
        case .interval: return "N日ごと"
        case .frequency: return "頻度 (回/期間)"
        case .monthlyWeekday: return "第N週の曜日"
        }
    }

    var shortName: String {
        switch self {
        case .weekly: return "曜日"
        case .specificDates: return "日付"
        case .interval: return "間隔"
        case .frequency: return "頻度"
        case .monthlyWeekday: return "月N週"
        }
    }

    var icon: String {
        switch self {
        case .weekly: return "calendar"
        case .specificDates: return "calendar.badge.plus"
        case .interval: return "repeat"
        case .frequency: return "number.circle"
        case .monthlyWeekday: return "calendar.badge.clock"
        }
    }

    var subtitle: String {
        switch self {
        case .weekly: return "毎週同じ曜日"
        case .specificDates: return "選んだ日だけ"
        case .interval: return "起点から N 日ごと"
        case .frequency: return "週or月にN回自由に"
        case .monthlyWeekday: return "第1〜第5週の曜日"
        }
    }
}

/// 月内N週目の曜日指定 (例: week=2, weekday=1 は第2月曜)
struct MonthlyWeekdaySlot: Codable, Hashable {
    /// 1〜5 (5=最終週相当)
    var week: Int
    /// 0=日,1=月,...,6=土
    var weekday: Int
}

enum HabitFrequencyPeriod: String, CaseIterable, Codable {
    case week, month
    var displayName: String { self == .week ? "週" : "月" }
}

// MARK: - Icon Type
enum HabitIconType: String, CaseIterable, Codable {
    case emoji, sfSymbol
    var displayName: String { self == .emoji ? "絵文字" : "アイコン" }
}

// MARK: - Moment (時間帯)
enum HabitMoment: String, CaseIterable, Codable {
    case morning = "morning"
    case afternoon = "afternoon"
    case evening = "evening"
    case anytime = "anytime"

    var displayName: String {
        switch self {
        case .morning: return "朝"
        case .afternoon: return "昼"
        case .evening: return "夜"
        case .anytime: return "いつでも"
        }
    }

    var emoji: String {
        switch self {
        case .morning: return "🌅"
        case .afternoon: return "☀️"
        case .evening: return "🌙"
        case .anytime: return "✨"
        }
    }

    var icon: String {
        switch self {
        case .morning: return "sunrise.fill"
        case .afternoon: return "sun.max.fill"
        case .evening: return "moon.stars.fill"
        case .anytime: return "sparkles"
        }
    }

    var color: Color {
        switch self {
        case .morning: return Color(red: 255/255, green: 177/255, blue: 95/255)
        case .afternoon: return Color(red: 255/255, green: 209/255, blue: 102/255)
        case .evening: return Color(red: 127/255, green: 110/255, blue: 214/255)
        case .anytime: return Color(red: 69/255, green: 183/255, blue: 209/255)
        }
    }

    var order: Int {
        switch self {
        case .morning: return 0
        case .afternoon: return 1
        case .evening: return 2
        case .anytime: return 3
        }
    }
}

enum HabitColor: String, CaseIterable {
    case turquoise = "turquoise"
    case pink = "pink"
    case purple = "purple"
    case orange = "orange"
    case green = "green"
    case blue = "blue"
    
    var swiftUIColor: Color {
        switch self {
        case .turquoise: return Color(red: 69/255, green: 183/255, blue: 209/255)
        case .pink: return Color(red: 255/255, green: 107/255, blue: 107/255)
        case .purple: return Color(red: 155/255, green: 89/255, blue: 182/255)
        case .orange: return Color(red: 230/255, green: 126/255, blue: 34/255)
        case .green: return Color(red: 46/255, green: 204/255, blue: 113/255)
        case .blue: return Color(red: 52/255, green: 152/255, blue: 219/255)
        }
    }
}

enum HabitCategory: String, Codable, CaseIterable {
    case health = "健康"
    case fitness = "フィットネス"
    case productivity = "生産性"
    case learning = "学習"
    case mindfulness = "マインドフルネス"
    case social = "社交"
    case finance = "財務"
    case creative = "創造性"
    case work = "仕事"
    case lifestyle = "生活"
    case other = "その他"
    
    var emoji: String {
        switch self {
        case .health: return "❤️"
        case .fitness: return "💪"
        case .productivity: return "⚡️"
        case .learning: return "📚"
        case .mindfulness: return "🧘"
        case .social: return "🤝"
        case .finance: return "💰"
        case .creative: return "🎨"
        case .work: return "💼"
        case .lifestyle: return "🏠"
        case .other: return "✨"
        }
    }
    
    var icon: String {
        switch self {
        case .health: return "heart.fill"
        case .fitness: return "figure.run"
        case .productivity: return "bolt.fill"
        case .learning: return "book.fill"
        case .mindfulness: return "brain.head.profile"
        case .social: return "person.2.fill"
        case .finance: return "dollarsign.circle.fill"
        case .creative: return "paintbrush.fill"
        case .work: return "briefcase.fill"
        case .lifestyle: return "house.fill"
        case .other: return "star.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .health: return .red
        case .fitness: return .orange
        case .productivity: return .blue
        case .learning: return .purple
        case .mindfulness: return .indigo
        case .social: return .green
        case .finance: return .yellow
        case .creative: return .pink
        case .work: return .blue
        case .lifestyle: return .teal
        case .other: return .gray
        }
    }
}
