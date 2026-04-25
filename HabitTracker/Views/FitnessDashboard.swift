import SwiftUI
import SwiftData
import Charts

/// ワークアウト画面のトップに表示する統合ダッシュボード。
/// 今週の走行・筋トレ・スキル練習を一つの体系で可視化し、次に何をやるべきか提示する。
struct FitnessDashboard: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: [SortDescriptor(\RunSession.startDate, order: .reverse)])
    private var allRuns: [RunSession]

    @Query(sort: [SortDescriptor(\NeuralSkill.xp, order: .reverse)])
    private var allSkills: [NeuralSkill]

    @Query(sort: [SortDescriptor(\WorkoutRecord.date, order: .reverse)])
    private var allWorkouts: [WorkoutRecord]

    var onOpenRun: () -> Void = {}
    var onOpenSkillTree: () -> Void = {}
    var onOpenRunHistory: () -> Void = {}

    // MARK: - Computed

    private var weekStart: Date {
        let cal = Calendar.current
        return cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) ?? Date()
    }

    private var runsThisWeek: [RunSession] {
        allRuns.filter { $0.startDate >= weekStart }
    }
    private var weeklyKm: Double {
        runsThisWeek.reduce(0) { $0 + $1.totalDistance } / 1000.0
    }
    private var weeklyDurationMin: Int {
        Int(runsThisWeek.reduce(0) { $0 + $1.duration } / 60.0)
    }
    private var workoutsThisWeek: Int {
        allWorkouts.filter { $0.date >= weekStart }.count
    }
    private var skillXPThisWeek: Int {
        allSkills.reduce(0) { sum, skill in
            sum + skill.practiceLog.filter { $0.date >= weekStart }.reduce(0) { $0 + $1.xpEarned }
        }
    }

    // 直近30日の距離トレンド
    private var last30DaysRuns: [(day: Date, km: Double)] {
        let cal = Calendar.current
        let end = cal.startOfDay(for: Date())
        guard let start = cal.date(byAdding: .day, value: -29, to: end) else { return [] }
        var dict: [Date: Double] = [:]
        for run in allRuns where run.startDate >= start {
            let d = cal.startOfDay(for: run.startDate)
            dict[d, default: 0] += run.totalDistance / 1000.0
        }
        var result: [(Date, Double)] = []
        for i in 0..<30 {
            guard let day = cal.date(byAdding: .day, value: i, to: start) else { continue }
            result.append((day, dict[day] ?? 0))
        }
        return result
    }

    private var latestRun: RunSession? { allRuns.first }

    private var pinnedSkills: [NeuralSkill] {
        allSkills.filter { $0.pinned }.prefix(3).map { $0 }
    }
    private var recentSkills: [NeuralSkill] {
        allSkills
            .filter { $0.lastPracticedAt != nil }
            .sorted { ($0.lastPracticedAt ?? .distantPast) > ($1.lastPracticedAt ?? .distantPast) }
            .prefix(3)
            .map { $0 }
    }
    private var spotlightSkills: [NeuralSkill] {
        let combined = Array(pinnedSkills) + recentSkills.filter { s in !pinnedSkills.contains(where: { $0.id == s.id }) }
        return Array(combined.prefix(3))
    }

    /// AI風 次のアクション提案
    private var suggestion: Suggestion {
        let daysSinceLastRun: Int
        if let last = latestRun {
            daysSinceLastRun = Calendar.current.dateComponents([.day], from: last.startDate, to: Date()).day ?? 99
        } else {
            daysSinceLastRun = 99
        }
        // 左右差が大きい場合
        if let last = latestRun, last.gaitAsymmetryIndex > 0.15 {
            return .init(
                title: "左右差が目立ちます",
                subtitle: "前回のラン: 非対称度 \(Int(last.gaitAsymmetryIndex * 100))%。内転筋・片脚バランスを鍛えましょう",
                icon: "exclamationmark.triangle.fill",
                color: .orange,
                actionLabel: "該当スキルを見る",
                action: .skillTree
            )
        }
        if daysSinceLastRun >= 3 {
            return .init(
                title: "今日は走る日",
                subtitle: "前回から \(daysSinceLastRun) 日経過。\(weeklyKm < 5 ? "軽めから" : "ペースを保って")始めましょう",
                icon: "figure.run",
                color: .pink,
                actionLabel: "ランを開始",
                action: .startRun
            )
        }
        if weeklyKm >= 20 && skillXPThisWeek < 30 {
            return .init(
                title: "神経系の練習を",
                subtitle: "今週の走行量は十分。スキル練習で動きの精度を上げましょう",
                icon: "brain.head.profile",
                color: .indigo,
                actionLabel: "スキルを練習",
                action: .skillTree
            )
        }
        if daysSinceLastRun <= 1 {
            return .init(
                title: "回復日を意識",
                subtitle: "昨日も走りました。呼吸・バランス系の軽い練習がおすすめ",
                icon: "leaf.fill",
                color: .green,
                actionLabel: "回復スキル",
                action: .skillTree
            )
        }
        return .init(
            title: "好調をキープ",
                subtitle: "今週: \(String(format: "%.1f", weeklyKm))km / \(skillXPThisWeek)XP。このペースで",
            icon: "sparkles",
            color: .blue,
            actionLabel: "詳細",
            action: .runHistory
        )
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 14) {
            weeklySummaryCard
            suggestionCard
            trendChartCard
            if !spotlightSkills.isEmpty {
                skillSpotlightCard
            }
        }
    }

    // MARK: - Weekly Summary

    private var weeklySummaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.white)
                Text("今週のアクティビティ")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
                Text(weekRangeText)
                    .font(.caption2).foregroundColor(.white.opacity(0.85))
            }

            HStack(spacing: 14) {
                summaryMetric(icon: "figure.run", value: String(format: "%.1f", weeklyKm), unit: "km", label: "走行")
                Divider().frame(height: 46).overlay(Color.white.opacity(0.3))
                summaryMetric(icon: "clock.fill", value: "\(weeklyDurationMin)", unit: "分", label: "時間")
                Divider().frame(height: 46).overlay(Color.white.opacity(0.3))
                summaryMetric(icon: "dumbbell.fill", value: "\(workoutsThisWeek)", unit: "回", label: "筋トレ")
                Divider().frame(height: 46).overlay(Color.white.opacity(0.3))
                summaryMetric(icon: "brain.head.profile", value: "\(skillXPThisWeek)", unit: "XP", label: "スキル")
            }
        }
        .padding(16)
        .background(
            LinearGradient(colors: [Color.pink, Color.purple, Color.indigo],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 18)
        )
        .shadow(color: .purple.opacity(0.3), radius: 14, y: 6)
    }

    private func summaryMetric(icon: String, value: String, unit: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundColor(.white.opacity(0.85))
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .monospacedDigit()
                Text(unit).font(.caption2).foregroundColor(.white.opacity(0.85))
            }
            Text(label).font(.system(size: 9)).foregroundColor(.white.opacity(0.75))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var weekRangeText: String {
        let cal = Calendar.current
        guard let end = cal.date(byAdding: .day, value: 6, to: weekStart) else { return "" }
        let fmt = DateFormatter()
        fmt.dateFormat = "M/d"
        return "\(fmt.string(from: weekStart)) - \(fmt.string(from: end))"
    }

    // MARK: - Suggestion

    private var suggestionCard: some View {
        Button {
            switch suggestion.action {
            case .startRun: onOpenRun()
            case .skillTree: onOpenSkillTree()
            case .runHistory: onOpenRunHistory()
            }
        } label: {
            HStack(spacing: 14) {
                Image(systemName: suggestion.icon)
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(suggestion.color, in: RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 3) {
                    Text(suggestion.title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.primary)
                    Text(suggestion.subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                }

                Spacer()

                VStack(spacing: 2) {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.title3)
                        .foregroundColor(suggestion.color)
                    Text(suggestion.actionLabel)
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundColor(suggestion.color)
                }
            }
            .padding(12)
            .background(suggestion.color.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(suggestion.color.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Trend Chart

    private var trendChartCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundColor(.pink)
                Text("過去30日の走行トレンド")
                    .font(.system(size: 13, weight: .bold))
                Spacer()
                Text("合計 \(String(format: "%.1f", last30DaysRuns.reduce(0) { $0 + $1.km })) km")
                    .font(.caption2).fontWeight(.bold)
                    .foregroundColor(.pink)
            }
            if last30DaysRuns.allSatisfy({ $0.km == 0 }) {
                Text("記録がまだありません。まずは1回走ってみましょう")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .background(Color.secondary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
            } else {
                Chart {
                    ForEach(Array(last30DaysRuns.enumerated()), id: \.offset) { _, entry in
                        BarMark(
                            x: .value("日", entry.day, unit: .day),
                            y: .value("km", entry.km)
                        )
                        .foregroundStyle(
                            LinearGradient(colors: [Color.pink, Color.orange],
                                           startPoint: .top, endPoint: .bottom)
                        )
                        .cornerRadius(2)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                        AxisValueLabel(format: .dateTime.month().day(), centered: false)
                            .font(.system(size: 8))
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { _ in
                        AxisValueLabel().font(.system(size: 8))
                        AxisGridLine().foregroundStyle(Color.secondary.opacity(0.2))
                    }
                }
                .frame(height: 90)
            }
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Skill Spotlight

    private var skillSpotlightCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .foregroundColor(.indigo)
                Text("スキル スポットライト")
                    .font(.system(size: 13, weight: .bold))
                Spacer()
                Button("すべて見る") { onOpenSkillTree() }
                    .font(.caption2).fontWeight(.semibold)
            }
            HStack(spacing: 10) {
                ForEach(spotlightSkills) { skill in
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .stroke(Color.secondary.opacity(0.2), lineWidth: 3)
                                .frame(width: 44, height: 44)
                            Circle()
                                .trim(from: 0, to: max(0.02, skill.progressToNext))
                                .stroke(skill.category.color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                                .frame(width: 44, height: 44)
                                .rotationEffect(.degrees(-90))
                            Circle()
                                .fill(skill.category.color.opacity(0.9))
                                .frame(width: 34, height: 34)
                            Image(systemName: skill.iconName)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                        }
                        Text(skill.name)
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundColor(.primary)
                            .lineLimit(2)
                            .multilineTextAlignment(.center)
                        Text("Lv \(max(0, skill.level.rawValue)) · \(skill.xp)XP")
                            .font(.system(size: 8))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
                // Fill placeholders
                ForEach(0..<max(0, 3 - spotlightSkills.count), id: \.self) { _ in
                    Color.clear.frame(maxWidth: .infinity)
                }
            }
            Button {
                onOpenSkillTree()
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("スキルツリーを開く").fontWeight(.semibold)
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .font(.caption)
                .foregroundColor(.indigo)
                .padding(10)
                .background(Color.indigo.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Suggestion Model

private struct Suggestion {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let actionLabel: String
    let action: Action

    enum Action {
        case startRun, skillTree, runHistory
    }
}
