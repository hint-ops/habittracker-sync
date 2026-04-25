import Foundation
import SwiftUI
import SwiftData

class PersonalizationEngine: ObservableObject {
    static let shared = PersonalizationEngine()
    @Published var insights: [CrossFeatureInsight] = []
    @Published var suggestions: [PersonalizedSuggestion] = []
    @Published var wellnessScore: DailyWellnessScore?
    @Published var todayEvents: [UnifiedActivityEvent] = []
    private let defaults = UserDefaults.standard
    private let lastAnalysisKey = "personalizationLastAnalysis"
    private init() {}

    func analyzeAllFeatures(modelContext: ModelContext) {
        let now = Date()
        let last = defaults.double(forKey: lastAnalysisKey)
        if last > 0, now.timeIntervalSince(Date(timeIntervalSince1970: last)) < 300 { return }

        let habits = (try? modelContext.fetch(FetchDescriptor<Habit>())) ?? []
        // SleepRecord / BathRecord は SwiftData @Model ではなく UserDefaults 保存のため DataService 経由
        let sleepR = DataService.shared.loadSleepRecords()
        let bathR = DataService.shared.loadBathRecords()
        let workouts = (try? modelContext.fetch(FetchDescriptor<WorkoutRecord>())) ?? []
        let diary = (try? modelContext.fetch(FetchDescriptor<DiaryEntry>())) ?? []
        let todos = (try? modelContext.fetch(FetchDescriptor<Todo>())) ?? []
        let runs = (try? modelContext.fetch(FetchDescriptor<RunSession>())) ?? []
        let reflections = (try? modelContext.fetch(FetchDescriptor<DailyReflection>())) ?? []

        var newInsights: [CrossFeatureInsight] = []
        var newSuggestions: [PersonalizedSuggestion] = []
        let cal = Calendar.current

        // Sleep x Workout correlation
        let recentSleep = sleepR.sorted { $0.wakeTime > $1.wakeTime }.prefix(14)
        let workoutDays = (workouts.map { $0.date } + runs.map { $0.startDate }).sorted { $0 > $1 }.prefix(14)
        var goodSleepWorkout = 0, goodSleep = 0
        for s in recentSleep {
            if s.quality.score >= 3 {
                goodSleep += 1
                let next = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: s.bedTime))!
                if workoutDays.contains(where: { cal.isDate($0, inSameDayAs: next) }) { goodSleepWorkout += 1 }
            }
        }
        if goodSleep > 0 {
            let ratio = Double(goodSleepWorkout) / Double(goodSleep)
            newInsights.append(CrossFeatureInsight(
                title: ratio >= 0.5 ? "睡眠が運動を後押し" : "睡眠→運動の連鎖を強化",
                message: ratio >= 0.5 ? "良い睡眠の翌日に運動確率 \(Int(ratio*100))%。この相関を活かそう。" : "良い睡眠の翌日の運動率 \(Int(ratio*100))%。翌朝運動をリンクさせると継続力が上がります。",
                category: ratio >= 0.5 ? .correlation : .suggestion, priority: .medium,
                relatedFeatures: [.sleepRecorded, .workoutLogged], generatedAt: Date(),
                actionLabel: ratio >= 0.5 ? "睡眠記録" : "ワークアウト",
                actionDestination: ratio >= 0.5 ? "sleep" : "workout",
                correlationScore: ratio, isDismissed: false))
        }

        // Bath x Sleep
        let rb = bathR.sorted { $0.endTime > $1.endTime }.prefix(7)
        let rs = sleepR.sorted { $0.wakeTime > $1.wakeTime }.prefix(7)
        var bg = 0
        for b in rb {
            let nd = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: b.endTime))!
            if rs.first(where: { cal.isDate($0.bedTime, inSameDayAs: nd) })?.quality.score ?? 0 >= 3 { bg += 1 }
        }
        if !rb.isEmpty {
            let br = Double(bg) / Double(rb.count)
            newInsights.append(CrossFeatureInsight(
                title: br >= 0.5 ? "入浴が睡眠を誘う" : "入浴後の質を高める",
                message: br >= 0.5 ? "入浴した日の睡眠品質が良好。継続してタイミングを意識しましょう。" : "入浴後の睡眠改善：寝る90分前が理想です。",
                category: br >= 0.5 ? .correlation : .suggestion, priority: .medium,
                relatedFeatures: [.bathRecorded, .sleepRecorded], generatedAt: Date(),
                actionLabel: "睡眠記録", actionDestination: "sleep",
                correlationScore: br, isDismissed: false))
        }

        // Wellness Score
        let habitScore = min(100, max(0, habits.filter { $0.isCompletedToday() }.count * 15 + 10))
        let sleepScore = min(100, max(0, Int((recentSleep.first?.durationHours ?? 6) / 8.0 * 100)))
        let activityScore = min(100, max(0, (workouts.count + runs.count) * 5 + 20))
        let mindScore = min(100, max(0, diary.count * 10 + reflections.count * 15 + 10))
        let overall = (habitScore + sleepScore + activityScore + mindScore) / 4
        wellnessScore = DailyWellnessScore(
            date: Date(), overallScore: overall, sleepScore: sleepScore,
            activityScore: activityScore, habitScore: habitScore, mindScore: mindScore,
            trendDirection: .flat)

        // Suggestions
        let habitPending = habits.filter { $0.isTargetDay(on: Date()) && !$0.isCompletedToday() && !$0.isPaused }
        if !habitPending.isEmpty {
            newSuggestions.append(PersonalizedSuggestion(
                title: "今日の習慣を完了しよう",
                detail: "\(habitPending.count)個の習慣が残っています。完了でウェルネススコア上昇。",
                icon: "checkmark.circle.fill", color: .progressGreen,
                sourceFeature: .habitCompleted, targetFeature: .habitCompleted,
                triggerReason: "未完了の習慣あり", estimatedImpact: "+15 ポイント", isCompleted: false))
        }

        // Today events
        var events: [UnifiedActivityEvent] = []
        for h in habits where h.isCompletedToday() {
            events.append(UnifiedActivityEvent(
                type: .habitCompleted, title: h.name, subtitle: "\(h.streak)日連続",
                timestamp: h.records.filter { $0.completed }.max { $0.date < $1.date }?.date ?? Date(),
                featureColor: Color(hex: h.color), relatedFeatureTypes: [.workoutLogged],
                metadata: ["habitId": h.id.uuidString], impactScore: 20))
        }
        for t in todos.filter({ $0.isCompleted }) {
            events.append(UnifiedActivityEvent(
                type: .todoCompleted, title: t.title, subtitle: nil,
                timestamp: t.completedAt ?? Date(), featureColor: .turquoise,
                relatedFeatureTypes: [], metadata: [:], impactScore: 10))
        }
        todayEvents = events.sorted { $0.timestamp > $1.timestamp }

        // 横断通知スケジュールを更新
        SmartNotificationManager.shared.scheduleCrossFeatureReminders(
            sleepRecords: sleepR,
            bathRecords: bathR,
            habits: habits,
            workouts: workouts
        )

        DispatchQueue.main.async {
            self.insights = newInsights.sorted { $0.priority > $1.priority }
            self.suggestions = newSuggestions
            self.defaults.set(now.timeIntervalSince1970, forKey: self.lastAnalysisKey)
        }
    }
}
