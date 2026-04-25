import Foundation
import SwiftUI

// MARK: - Workout Plan
struct WorkoutPlan: Identifiable, Codable {
    let id: UUID
    var name: String
    var description: String
    var exercises: [WorkoutExercise]
    var schedule: [Weekday]
    var difficulty: WorkoutDifficulty
    var goal: WorkoutGoal
    var createdAt: Date
    var isActive: Bool
    
    init(id: UUID = UUID(), name: String, description: String, exercises: [WorkoutExercise], schedule: [Weekday] = [], difficulty: WorkoutDifficulty = .beginner, goal: WorkoutGoal = .general) {
        self.id = id
        self.name = name
        self.description = description
        self.exercises = exercises
        self.schedule = schedule
        self.difficulty = difficulty
        self.goal = goal
        self.createdAt = Date()
        self.isActive = true
    }
}

enum Weekday: String, Codable, CaseIterable {
    case monday = "monday"
    case tuesday = "tuesday"
    case wednesday = "wednesday"
    case thursday = "thursday"
    case friday = "friday"
    case saturday = "saturday"
    case sunday = "sunday"
    
    var displayName: String {
        switch self {
        case .monday: return "月曜日"
        case .tuesday: return "火曜日"
        case .wednesday: return "水曜日"
        case .thursday: return "木曜日"
        case .friday: return "金曜日"
        case .saturday: return "土曜日"
        case .sunday: return "日曜日"
        }
    }
    
    var shortName: String {
        switch self {
        case .monday: return "月"
        case .tuesday: return "火"
        case .wednesday: return "水"
        case .thursday: return "木"
        case .friday: return "金"
        case .saturday: return "土"
        case .sunday: return "日"
        }
    }
}

enum WorkoutDifficulty: String, Codable, CaseIterable {
    case beginner = "beginner"
    case intermediate = "intermediate"
    case advanced = "advanced"
    
    var displayName: String {
        switch self {
        case .beginner: return "初級"
        case .intermediate: return "中級"
        case .advanced: return "上級"
        }
    }
}

enum WorkoutGoal: String, Codable, CaseIterable {
    case muscleGain = "muscleGain"
    case fatLoss = "fatLoss"
    case general = "general"
    case endurance = "endurance"
    case strength = "strength"
    
    var displayName: String {
        switch self {
        case .muscleGain: return "筋肉増強"
        case .fatLoss: return "脂肪燃焼"
        case .general: return "一般健康"
        case .endurance: return "持久力"
        case .strength: return "筋力"
        }
    }
}

// MARK: - Type Alias for Convenience
typealias Exercise = WorkoutExercise

// MARK: - Workout Exercise
struct WorkoutExercise: Identifiable, Codable {
    let id: UUID
    var name: String
    var category: ExerciseCategory
    var sets: Int
    var reps: Int
    var weight: Double? // kg
    var duration: Int? // seconds
    var restSeconds: Int
    var notes: String
    var videoURL: String?
    
    init(id: UUID = UUID(), name: String, category: ExerciseCategory, sets: Int = 3, reps: Int = 10, weight: Double? = nil, duration: Int? = nil, restSeconds: Int = 60, notes: String = "") {
        self.id = id
        self.name = name
        self.category = category
        self.sets = sets
        self.reps = reps
        self.weight = weight
        self.duration = duration
        self.restSeconds = restSeconds
        self.notes = notes
        self.videoURL = nil
    }
}

enum ExerciseCategory: String, Codable, CaseIterable {
    case chest = "chest"
    case back = "back"
    case shoulders = "shoulders"
    case arms = "arms"
    case legs = "legs"
    case core = "core"
    case cardio = "cardio"
    case fullBody = "fullBody"
    case flexibility = "flexibility"
    case soccer = "soccer"
    case basketball = "basketball"
    case baseball = "baseball"
    case football = "football"
    case tennis = "tennis"
    case tableTennis = "tableTennis"
    case archery = "archery"
    case ski = "ski"

    var displayName: String {
        switch self {
        case .chest: return "胸筋"
        case .back: return "背筋"
        case .shoulders: return "肩"
        case .arms: return "腕"
        case .legs: return "脚"
        case .core: return "コア"
        case .cardio: return "有酸素"
        case .fullBody: return "全身"
        case .flexibility: return "柔軟"
        case .soccer: return "サッカー"
        case .basketball: return "バスケ"
        case .baseball: return "野球"
        case .football: return "アメフト"
        case .tennis: return "テニス"
        case .tableTennis: return "卓球"
        case .archery: return "弓道"
        case .ski: return "スキー"
        }
    }

    var emoji: String {
        switch self {
        case .chest: return "🦺"
        case .back: return "🦍"
        case .shoulders: return "💪"
        case .arms: return "💪"
        case .legs: return "🦵"
        case .core: return "🎯"
        case .cardio: return "🏃"
        case .fullBody: return "🦾"
        case .flexibility: return "🧘"
        case .soccer: return "⚽"
        case .basketball: return "🏀"
        case .baseball: return "⚾"
        case .football: return "🏈"
        case .tennis: return "🎾"
        case .tableTennis: return "🏓"
        case .archery: return "🏹"
        case .ski: return "⛷️"
        }
    }

    var color: Color {
        switch self {
        case .chest: return .red
        case .back: return .blue
        case .shoulders: return .orange
        case .arms: return .purple
        case .legs: return .green
        case .core: return .yellow
        case .cardio: return .pink
        case .fullBody: return .cyan
        case .flexibility: return .mint
        case .soccer: return .green
        case .basketball: return .orange
        case .baseball: return .red
        case .football: return .brown
        case .tennis: return .yellow
        case .tableTennis: return .blue
        case .archery: return .purple
        case .ski: return .cyan
        }
    }

    var icon: String {
        switch self {
        case .chest: return "figure.arms.open"
        case .back: return "figure.strengthtraining.traditional"
        case .shoulders: return "dumbbell.fill"
        case .arms: return "figure.strengthtraining.functional"
        case .legs: return "figure.run"
        case .core: return "figure.core.training"
        case .cardio: return "figure.mixed.cardio"
        case .fullBody: return "figure.walk"
        case .flexibility: return "figure.yoga"
        case .soccer: return "figure.soccer"
        case .basketball: return "figure.basketball"
        case .baseball: return "figure.baseball"
        case .football: return "figure.american.football"
        case .tennis: return "figure.tennis"
        case .tableTennis: return "figure.table.tennis"
        case .archery: return "figure.archery"
        case .ski: return "figure.skiing.downhill"
        }
    }
}

// MARK: - Workout Log
struct WorkoutLog: Identifiable, Codable {
    let id: UUID
    var date: Date
    var planId: UUID?
    var exercises: [LoggedExercise]
    var duration: Int // total seconds
    var caloriesBurned: Int?
    var notes: String
    var rating: Int // 1-5
    
    init(id: UUID = UUID(), planId: UUID? = nil, exercises: [LoggedExercise] = [], duration: Int = 0, notes: String = "", rating: Int = 3) {
        self.id = id
        self.date = Date()
        self.planId = planId
        self.exercises = exercises
        self.duration = duration
        self.caloriesBurned = nil
        self.notes = notes
        self.rating = rating
    }
}

struct LoggedExercise: Identifiable, Codable {
    let id: UUID
    var exerciseId: UUID
    var name: String
    var sets: [ExerciseSet]
    
    init(id: UUID = UUID(), exerciseId: UUID, name: String, sets: [ExerciseSet] = []) {
        self.id = id
        self.exerciseId = exerciseId
        self.name = name
        self.sets = sets
    }
}

struct ExerciseSet: Identifiable, Codable {
    let id: UUID
    var reps: Int
    var weight: Double
    var isCompleted: Bool
    var notes: String
    
    init(id: UUID = UUID(), reps: Int = 0, weight: Double = 0, isCompleted: Bool = false) {
        self.id = id
        self.reps = reps
        self.weight = weight
        self.isCompleted = isCompleted
        self.notes = ""
    }
}

// MARK: - Workout Templates
struct WorkoutTemplates {
    static let beginnerFullBody = WorkoutPlan(
        name: "初心者向け全身トレーニング",
        description: "週3回で全身を鍛えるベーシックなプログラム",
        exercises: [
            WorkoutExercise(name: "スクワット", category: .legs, sets: 3, reps: 12),
            WorkoutExercise(name: "プッシュアップ", category: .chest, sets: 3, reps: 10),
            WorkoutExercise(name: "プランク", category: .core, sets: 3, reps: 1, duration: 30),
            WorkoutExercise(name: "ヒップレイズ", category: .legs, sets: 3, reps: 15),
            WorkoutExercise(name: "ダンベルローイング", category: .back, sets: 3, reps: 10, weight: 5),
            WorkoutExercise(name: "ショルダータップ", category: .shoulders, sets: 3, reps: 10)
        ],
        schedule: [.monday, .wednesday, .friday],
        difficulty: .beginner,
        goal: .general
    )
    
    static let muscleGainPushPullLegs = WorkoutPlan(
        name: "PPL（プッシュプルレッグ）",
        description: "筋肉増強に特化した週6回の分割トレーニング",
        exercises: [
            // Push day
            WorkoutExercise(name: "ベンチプレス", category: .chest, sets: 4, reps: 8, weight: 60),
            WorkoutExercise(name: "インクラインダンベルプレス", category: .chest, sets: 3, reps: 10, weight: 20),
            WorkoutExercise(name: "ショルダープレス", category: .shoulders, sets: 4, reps: 10, weight: 40),
            WorkoutExercise(name: "サイドレイズ", category: .shoulders, sets: 3, reps: 15, weight: 8),
            WorkoutExercise(name: "トライセプスプッシュダウン", category: .arms, sets: 3, reps: 12, weight: 20)
        ],
        schedule: [.monday, .tuesday, .wednesday, .friday, .saturday, .sunday],
        difficulty: .intermediate,
        goal: .muscleGain
    )
    
    static let fatBurnHIIT = WorkoutPlan(
        name: "HIIT脂肪燃焼",
        description: "短時間で最大のカロリー消費を目指す",
        exercises: [
            WorkoutExercise(name: "バーピー", category: .fullBody, sets: 4, reps: 1, duration: 30),
            WorkoutExercise(name: "マウンテンクライマー", category: .core, sets: 4, reps: 1, duration: 30),
            WorkoutExercise(name: "ジャンピングジャック", category: .cardio, sets: 4, reps: 1, duration: 30),
            WorkoutExercise(name: "ハイニーズ", category: .cardio, sets: 4, reps: 1, duration: 30),
            WorkoutExercise(name: "プランクジャック", category: .core, sets: 4, reps: 1, duration: 30)
        ],
        schedule: [.tuesday, .thursday, .saturday],
        difficulty: .intermediate,
        goal: .fatLoss
    )
    
    static let allTemplates = [beginnerFullBody, muscleGainPushPullLegs, fatBurnHIIT]
}

// MARK: - Daily Workout Suggestion
struct DailyWorkoutSuggestion {
    let plan: WorkoutPlan
    let focusAreas: [ExerciseCategory]
    let estimatedDuration: Int
    let tip: String
}

// MARK: - Workout Stats
struct WorkoutStats: Codable {
    var totalWorkouts: Int
    var totalDuration: Int // minutes
    var currentStreak: Int
    var longestStreak: Int
    var favoriteExercises: [UUID: Int] // exerciseId: count
    var personalRecords: [PersonalRecord]
    
    init() {
        self.totalWorkouts = 0
        self.totalDuration = 0
        self.currentStreak = 0
        self.longestStreak = 0
        self.favoriteExercises = [:]
        self.personalRecords = []
    }
    
    var totalPoints: Int {
        return totalWorkouts * 10 + totalDuration
    }
}

// MARK: - Exercise Set Input Helper
struct ExerciseSetInput: Identifiable {
    let id = UUID()
    var reps: Int
    var weight: Double
    var isCompleted: Bool
}

struct PersonalRecord: Identifiable, Codable {
    let id: UUID
    var exerciseName: String
    var weight: Double
    var reps: Int
    var date: Date
    
    var displayText: String {
        return "\(Int(weight))kg × \(reps)回"
    }
}

// MARK: - YouTube (検索URLをクエリとして正しくエンコード)
enum YouTubeSearchSupport {
    static func resultsURL(query: String) -> URL? {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        var c = URLComponents(string: "https://www.youtube.com/results")
        c?.queryItems = [URLQueryItem(name: "search_query", value: trimmed)]
        return c?.url
    }
}

// MARK: - Workout Recommendation Model
struct WorkoutRecommendation: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let message: String
    let focusCategories: [ExerciseCategory]
    let suggestedExercises: [ExerciseInfo]
    let estimatedDurationMinutes: Int
    let icon: String
    let color: Color
    let tip: String
    let basedOnPlan: WorkoutPlan?
    let isRestDay: Bool
    let alreadyWorkedOutToday: Bool
}

// MARK: - Workout Recommendation Engine
struct WorkoutRecommendationEngine {
    static func generate(
        today: Date = Date(),
        workoutRecords: [WorkoutRecord],
        workoutLogs: [WorkoutLog],
        activePlan: WorkoutPlan?,
        workoutPlans: [WorkoutPlan],
        fitnessProfile: FitnessProfile? = nil
    ) -> WorkoutRecommendation {
        let cal = Calendar.current
        let todayStart = cal.startOfDay(for: today)
        let weekday = cal.component(.weekday, from: today)
        let alreadyWorkedOut = workoutRecords.contains { cal.isDate($0.date, inSameDayAs: todayStart) }
            || workoutLogs.contains { cal.isDate($0.date, inSameDayAs: todayStart) }
        let recentCategories = recentTrainedCategories(
            workoutRecords: workoutRecords,
            workoutLogs: workoutLogs,
            since: cal.date(byAdding: .day, value: -2, to: todayStart) ?? todayStart
        )
        if let plan = activePlan, !plan.schedule.isEmpty {
            let todayWeekdayEnum = weekdayFromInt(weekday)
            if plan.schedule.contains(todayWeekdayEnum) {
                let focus = plan.exercises.map { $0.category }
                let exercises = pickExercises(from: plan.exercises, count: min(plan.exercises.count, 5))
                return buildRecommendation(
                    title: "📋 \(plan.name)の日！",
                    subtitle: "今日はプラン通り、\(focus.uniqueDisplayNames)を鍛えましょう",
                    message: "\(plan.name)の日です。プランに沿って筋トレを進めましょう！",
                    focus: focus, exercises: exercises,
                    duration: estimateDuration(from: plan.exercises),
                    icon: "dumbbell.fill", color: .orange,
                    tip: "プラン通りのメニューで着実に強くなりましょう",
                    plan: plan, isRestDay: false, alreadyWorkedOut: alreadyWorkedOut
                )
            }
        }
        let defaultFocus = defaultFocusForWeekday(weekday, recentCategories: recentCategories)
        if alreadyWorkedOut {
            return buildRecommendation(
                title: "🎉 今日は運動済み！",
                subtitle: "お疲れさまでした。軽めのストレッチはいかが？",
                message: "今日はもう運動を記録しています。回復のため軽いストレッチングをしても良いでしょう。",
                focus: [.flexibility],
                exercises: pickFromLibrary(categories: [.flexibility], count: 3),
                duration: 10, icon: "figure.yoga", color: .mint,
                tip: "トレーニング後のストレッチは筋肉の回復を早めます",
                plan: nil, isRestDay: false, alreadyWorkedOut: true
            )
        }
        if let lastCategory = recentCategories.last,
           recentCategories.filter({ $0 == lastCategory }).count >= 2 {
            let alternative = alternativeCategory(for: lastCategory)
            let exercises = pickFromLibrary(categories: [alternative], count: 4)
            return buildRecommendation(
                title: "🔄 部位ローテーション",
                subtitle: "\(lastCategory.displayName)は連続でお休み。今日は\(alternative.displayName)の日！",
                message: "同じ部位を連続で鍛えると回復不足になります。今日は\(alternative.displayName)を狙いましょう！",
                focus: [alternative], exercises: exercises,
                duration: estimateDuration(from: exercises),
                icon: alternative.icon, color: alternative.color,
                tip: "同じ筋肉は48時間以上の休息を取ると効果的です",
                plan: nil, isRestDay: false, alreadyWorkedOut: false
            )
        }
        if weekday == 1 {
            return buildRecommendation(
                title: "🌿 日曜日はアクティブレスト",
                subtitle: "1週間お疲れさま。今日は回復を優先しましょう",
                message: "週の終わりは軽いウォーキングやヨガで体をリセット。次の週に備えましょう！",
                focus: [.flexibility, .cardio],
                exercises: pickFromLibrary(categories: [.flexibility, .cardio], count: 3),
                duration: 20, icon: "figure.walk", color: .green,
                tip: "休息日も体を全く動かさないと逆に疲れが残ります",
                plan: nil, isRestDay: true, alreadyWorkedOut: false
            )
        }
        let focusCategories = [defaultFocus]
        let exercises = pickFromLibrary(categories: focusCategories, count: 4)
        let (title, subtitle, message) = motivationalMessage(for: defaultFocus, weekday: weekday)
        return buildRecommendation(
            title: title, subtitle: subtitle, message: message,
            focus: focusCategories, exercises: exercises,
            duration: estimateDuration(from: exercises),
            icon: defaultFocus.icon, color: defaultFocus.color,
            tip: randomTip(for: defaultFocus),
            plan: nil, isRestDay: false, alreadyWorkedOut: false
        )
    }

    private static func buildRecommendation(
        title: String, subtitle: String, message: String,
        focus: [ExerciseCategory], exercises: [ExerciseInfo],
        duration: Int, icon: String, color: Color, tip: String,
        plan: WorkoutPlan?, isRestDay: Bool, alreadyWorkedOut: Bool
    ) -> WorkoutRecommendation {
        WorkoutRecommendation(
            title: title, subtitle: subtitle, message: message,
            focusCategories: focus, suggestedExercises: exercises,
            estimatedDurationMinutes: duration, icon: icon, color: color, tip: tip,
            basedOnPlan: plan, isRestDay: isRestDay, alreadyWorkedOutToday: alreadyWorkedOut
        )
    }

    private static func recentTrainedCategories(workoutRecords: [WorkoutRecord], workoutLogs: [WorkoutLog], since: Date) -> [ExerciseCategory] {
        var categories: [ExerciseCategory] = []
        for record in workoutRecords {
            guard record.date >= since else { continue }
            switch record.type {
            case .gym: categories.append(.fullBody)
            case .running, .cycling, .swimming: categories.append(.cardio)
            case .yoga, .stretch: categories.append(.flexibility)
            default: categories.append(.fullBody)
            }
        }
        for log in workoutLogs {
            guard log.date >= since else { continue }
            for logged in log.exercises {
                if let info = ExerciseLibrary.all.first(where: { $0.name == logged.name }) {
                    categories.append(info.category)
                } else if let inferred = inferCategory(from: logged.name) {
                    categories.append(inferred)
                }
            }
        }
        return categories
    }

    private static func inferCategory(from name: String) -> ExerciseCategory? {
        let lower = name.lowercased()
        if lower.contains("プッシュ") || lower.contains("プレス") || lower.contains("胸") || lower.contains("ベンチ") || lower.contains("フライ") { return .chest }
        if lower.contains("ロー") || lower.contains("デッド") || lower.contains("背中") || lower.contains("ラット") || lower.contains("プル") { return .back }
        if lower.contains("スクワット") || lower.contains("ランジ") || lower.contains("レッグ") || lower.contains("腿") || lower.contains("カーフ") { return .legs }
        if lower.contains("ショルダー") || lower.contains("レイズ") || lower.contains("肩") || lower.contains("プレス") { return .shoulders }
        if lower.contains("アーム") || lower.contains("カール") || lower.contains("腕") || lower.contains("プッシュダウン") { return .arms }
        if lower.contains("プランク") || lower.contains("クランチ") || lower.contains("腹") || lower.contains("コア") || lower.contains("体幹") { return .core }
        if lower.contains("ヨガ") || lower.contains("ストレッチ") || lower.contains("柔軟") { return .flexibility }
        return nil
    }

    private static func defaultFocusForWeekday(_ weekday: Int, recentCategories: [ExerciseCategory]) -> ExerciseCategory {
        switch weekday {
        case 2: return .chest
        case 3: return .back
        case 4: return .legs
        case 5: return .shoulders
        case 6: return .arms
        case 7: return .fullBody
        case 1: return .flexibility
        default: return .fullBody
        }
    }

    private static func alternativeCategory(for category: ExerciseCategory) -> ExerciseCategory {
        switch category {
        case .chest: return .back
        case .back: return .legs
        case .legs: return .shoulders
        case .shoulders: return .arms
        case .arms: return .chest
        case .core: return .fullBody
        case .fullBody, .cardio: return .flexibility
        case .flexibility: return .fullBody
        default: return .fullBody
        }
    }

    private static func motivationalMessage(for category: ExerciseCategory, weekday: Int) -> (title: String, subtitle: String, message: String) {
        switch category {
        case .chest: return ("💪 今日は胸筋の日！", "ベンチプレスから始めて、大胸筋を鍛え上げよう", "月曜日は胸筋スタート！週の始まりを気合いの胸トレで決めましょう！")
        case .back: return ("🦍 今日は背中の日！", "デッドリフトやローイングで、V字型の背中を目指そう", "背中は姿勢改善にも効果抜群。大きな背中を作る火曜日！")
        case .legs: return ("🦵 今日は脚の日！", "スクワットで下半身の基礎力を鍛えよう", "脚トレは全身の代謝アップに繋がります。水曜日は脚の日！")
        case .shoulders: return ("🏋️ 今日は肩の日！", "ショルダープレスでデコルテを美しく", "肩幅が広がると見た目がグッと変わります。木曜日は肩トレ！")
        case .arms: return ("💪 今日は腕の日！", "カールとプッシュダウンで上腕二頭筋・三頭筋を鍛えよう", "腕は見た目で分かりやすい！金曜日の腕トレで週末を盛り上げよう！")
        case .fullBody: return ("🔥 今日は全身トレ！", "バーピーやプランクで全身を使い切ろう", "土曜日は全身を使ったHIITやサーキットトレーニングで脂肪燃焼！")
        case .cardio: return ("🏃 今日は有酸素！", "ランニングやサイクリングで心肺機能を高めよう", "有酸素運動は精神安定にも効果的。気持ちよく汗を流しましょう！")
        case .flexibility: return ("🧘 今日はリカバリー", "ストレッチやヨガで体をほぐそう", "休息日も体を動かすことで回復が早まります。無理せず自分のペースで！")
        default: return ("💪 今日は筋トレの日！", "おすすめメニューで今日のトレーニングを始めよう", "継続は力なり。今日も1歩前進！")
        }
    }

    private static func randomTip(for category: ExerciseCategory) -> String {
        let tips: [String]
        switch category {
        case .chest: tips = ["ベンチプレスは肩甲骨を寄せて行うと効果的", "プッシュアップは膝つきからでもOK", "胸を意識してゆっくり動かす", "呼吸は下ろす時吸う、上げる時吐く"]
        case .back: tips = ["デッドリフトは腰を丸めない", "ラットプルダウンは胸を張る", "背中の筋肉を意識して引く", "肩甲骨を寄せる動きを大切に"]
        case .legs: tips = ["スクワットは膝がつま先より前に出ないように", "足幅は肩幅よりやや広めが安定", "ヒールで床を押す意識", "脚トレは全身の代謝を上げる"]
        case .shoulders: tips = ["ショルダープレスは軽めの重量でフォーム優先", "サイドレイズは肘を少し曲げる", "肩は小さい筋肉なので回数を多めに", "肩甲骨を固定して動かす"]
        case .arms: tips = ["上腕二頭筋はゆっくり下ろすと効く", "三頭筋は肘を固定することが最重要", "腕は回復が早いので週2回OK", "軽重量でフォームを覚える"]
        case .core: tips = ["プランクは腰が落ちないように", "腹筋は毎日軽くやってもOK", "呼吸を止めない", "体幹は他の種目の基礎"]
        case .fullBody: tips = ["バーピーは着地で膝を緩める", "全身運動は休憩を短めに", "フォームよりスピードより回数", "水分補給を忘れずに"]
        case .cardio: tips = ["有酸素は20分以上続けると脂肪燃焼効果が高まる", "適度な強度で会話ができない程度", "心拍数を意識する", "ランニング前後のストレッチを忘れずに"]
        case .flexibility: tips = ["深呼吸しながらストレッチ", "痛みがない範囲で伸ばす", "寝る前のストレッチは睡眠の質向上", "動的ストレッチから静的ストレッチへ"]
        default: tips = ["トレーニング前に軽いウォームアップを", "水分補給はこまめに", "無理せず自分のペースで", "正しいフォームが成長の近道"]
        }
        return tips.randomElement() ?? tips[0]
    }

    private static func pickExercises(from exercises: [WorkoutExercise], count: Int) -> [ExerciseInfo] {
        let names = exercises.map { $0.name }
        let matched = ExerciseLibrary.all.filter { info in names.contains(where: { $0.contains(info.name) || info.name.contains($0) }) }
        return matched.isEmpty ? Array(ExerciseLibrary.all.shuffled().prefix(count)) : Array(matched.prefix(count))
    }

    private static func pickFromLibrary(categories: [ExerciseCategory], count: Int) -> [ExerciseInfo] {
        let filtered = ExerciseLibrary.all.filter { categories.contains($0.category) }
        if filtered.count >= count { return Array(filtered.shuffled().prefix(count)) }
        let extras = ExerciseLibrary.all.filter { !categories.contains($0.category) }.shuffled().prefix(count - filtered.count)
        return filtered + extras
    }

    private static func estimateDuration(from exercises: [ExerciseInfo]) -> Int {
        let totalSeconds = exercises.reduce(0) { sum, ex in
            let sets = ex.defaultSets
            let repsTime = ex.defaultDurationSeconds ?? (ex.defaultReps * 3)
            return sum + (repsTime + ex.defaultRestSeconds) * sets
        }
        return max(15, totalSeconds / 60)
    }

    private static func estimateDuration(from exercises: [WorkoutExercise]) -> Int {
        let totalSeconds = exercises.reduce(0) { sum, ex in
            let repsTime = ex.duration ?? (ex.reps * 3)
            return sum + (repsTime + ex.restSeconds) * ex.sets
        }
        return max(15, totalSeconds / 60)
    }

    private static func weekdayFromInt(_ weekday: Int) -> Weekday {
        switch weekday {
        case 1: return .sunday
        case 2: return .monday
        case 3: return .tuesday
        case 4: return .wednesday
        case 5: return .thursday
        case 6: return .friday
        case 7: return .saturday
        default: return .monday
        }
    }
}

private extension Array where Element == ExerciseCategory {
    var uniqueDisplayNames: String {
        Array(Set(self)).map { $0.displayName }.joined(separator: "・")
    }
}
