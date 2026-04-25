import SwiftUI
import SwiftData

struct ReportView: View {
    @StateObject private var viewModel = ReportViewModel()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var selectedPeriod: ReportPeriod = .week
    @State private var showShareSheet = false
    @State private var shareImage: UIImage?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Period selector
                    Picker("期間", selection: $selectedPeriod) {
                        Text("週間").tag(ReportPeriod.week)
                        Text("月間").tag(ReportPeriod.month)
                        Text("年間").tag(ReportPeriod.year)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                    
                    // Summary Card
                    SummaryReportCard(viewModel: viewModel, period: selectedPeriod)
                    
                    // Habit Progress
                    HabitProgressSection(viewModel: viewModel)
                    
                    // Activity Chart
                    ActivityChartSection(viewModel: viewModel)
                    
                    // Insights
                    InsightsSection(viewModel: viewModel)
                    
                    // Share Button
                    Button(action: generateShareImage) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("レポートをシェア")
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.turquoise)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 40)
                }
                .padding(.vertical)
            }
            .navigationTitle("レポート")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                viewModel.setup(context: modelContext)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                }
            }
            .sheet(isPresented: $showShareSheet) {
                if let image = shareImage {
                    ShareSheet(activityItems: [image, "HabitTrackerで習慣を継続中！ #HabitTracker"])
                }
            }
        }
    }
    
    private func generateShareImage() {
        let renderer = ImageRenderer(content: ShareableReportView(viewModel: viewModel))
        renderer.scale = UIScreen.main.scale
        if let uiImage = renderer.uiImage {
            shareImage = uiImage
            showShareSheet = true
        }
    }
}

struct SummaryReportCard: View {
    @ObservedObject var viewModel: ReportViewModel
    let period: ReportPeriod
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(period.displayName)スコア")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(viewModel.overallScore)")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                // Score circle
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                        .frame(width: 80, height: 80)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(viewModel.overallScore) / 100)
                        .stroke(
                            AngularGradient(
                                colors: [.turquoise, .orange, .pink],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))
                }
            }
            
            Divider()
            
            HStack(spacing: 16) {
                ReportStatItem(title: "達成率", value: "\(Int(viewModel.completionRate * 100))%", icon: "checkmark.circle.fill", color: .progressGreen)
                ReportStatItem(title: "連続日数", value: "\(viewModel.currentStreak)", icon: "flame.fill", color: .orange)
                ReportStatItem(title: "習慣数", value: "\(viewModel.activeHabits)", icon: "list.bullet", color: .blue)
                ReportStatItem(title: "睡眠", value: "\(viewModel.sleepScore)", icon: "moon.zzz.fill", color: .indigo)
            }
            .padding(.horizontal, 4)
            HStack(spacing: 16) {
                ReportStatItem(title: "お風呂", value: "\(viewModel.bathScore)", icon: "drop.fill", color: .blue)
                ReportStatItem(title: "運動(分)", value: "\(viewModel.weeklyWorkoutMinutes)", icon: "figure.run", color: .green)
                ReportStatItem(title: "総合", value: "\(viewModel.totalLifeScore)", icon: "sparkles", color: .purple)
            }
            .padding(.horizontal, 4)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
        .padding(.horizontal)
    }
}

struct ReportStatItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct HabitProgressSection: View {
    @ObservedObject var viewModel: ReportViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("習慣の進捗")
                .font(.headline)
                .padding(.horizontal)
            
            VStack(spacing: 12) {
                ForEach(viewModel.habitProgressData) { data in
                    HabitProgressRow(data: data)
                }
            }
            .padding()
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
            .padding(.horizontal)
        }
    }
}

struct HabitProgressRow: View {
    let data: HabitProgressData
    
    var body: some View {
        HStack(spacing: 12) {
            Text(data.emoji)
                .font(.system(size: 28))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(data.name)
                    .font(.system(size: 15, weight: .medium))
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 8)
                        
                        Capsule()
                            .fill(LinearGradient(
                                colors: [.turquoise, .progressGreen],
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .frame(width: geometry.size.width * data.progress, height: 8)
                    }
                }
                .frame(height: 8)
            }
            
            Spacer()
            
            Text("\(Int(data.progress * 100))%")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

struct ActivityChartSection: View {
    @ObservedObject var viewModel: ReportViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("活動グラフ")
                .font(.headline)
                .padding(.horizontal)
            
            VStack(spacing: 20) {
                // Bar chart
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(viewModel.weeklyData.indices, id: \.self) { index in
                        VStack(spacing: 4) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(viewModel.weeklyData[index] > 0 ? Color.turquoise : Color.gray.opacity(0.3))
                                .frame(width: 30, height: CGFloat(viewModel.weeklyData[index]) * 3)
                            
                            Text(["月", "火", "水", "木", "金", "土", "日"][index])
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .frame(height: 150)
                .padding()
            }
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
            .padding(.horizontal)
        }
    }
}

struct InsightsSection: View {
    @ObservedObject var viewModel: ReportViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("インサイト")
                .font(.headline)
                .padding(.horizontal)
            
            VStack(spacing: 12) {
                ForEach(viewModel.insights) { insight in
                    InsightRow(insight: insight)
                }
            }
            .padding()
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
            .padding(.horizontal)
        }
    }
}

struct InsightRow: View {
    let insight: ReportInsight
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: insight.type.icon)
                .font(.system(size: 20))
                .foregroundColor(insight.type.color)
                .frame(width: 32, height: 32)
                .background(insight.type.color.opacity(0.1))
                .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(insight.title)
                    .font(.system(size: 15, weight: .medium))
                Text(insight.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

// MARK: - Shareable Report View
struct ShareableReportView: View {
    @ObservedObject var viewModel: ReportViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.turquoise)
                
                VStack(alignment: .leading) {
                    Text("HabitTracker")
                        .font(.headline)
                    Text("週間レポート")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            Divider()
            
            // Main Stats
            HStack(spacing: 30) {
                VStack {
                    Text("\(viewModel.overallScore)")
                        .font(.system(size: 56, weight: .bold))
                        .foregroundColor(.turquoise)
                    Text("総合スコア")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack {
                    Text("\(Int(viewModel.completionRate * 100))%")
                        .font(.system(size: 56, weight: .bold))
                        .foregroundColor(.progressGreen)
                    Text("達成率")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Streak
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundColor(.orange)
                Text("\(viewModel.currentStreak)日連続達成中！")
                    .font(.title3)
                    .fontWeight(.semibold)
            }
            .padding()
            .background(Color.orange.opacity(0.1))
            .cornerRadius(12)
            
            // QR Code placeholder
            VStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.black)
                    .frame(width: 100, height: 100)
                    .overlay(
                        Image(systemName: "qrcode")
                            .font(.system(size: 60))
                            .foregroundColor(.white)
                    )
                Text("アプリをダウンロード")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(30)
        .frame(width: 350, height: 500)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.95, green: 0.97, blue: 1.0),
                    Color(red: 1.0, green: 0.95, blue: 0.97)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
    }
}

// MARK: - ViewModel
@MainActor
class ReportViewModel: ObservableObject {
    @Published var overallScore: Int = 0
    @Published var completionRate: Double = 0
    @Published var currentStreak: Int = 0
    @Published var activeHabits: Int = 0
    @Published var habitProgressData: [HabitProgressData] = []
    @Published var weeklyData: [Int] = [0, 0, 0, 0, 0, 0, 0]
    @Published var insights: [ReportInsight] = []

    // All-life stats
    @Published var sleepScore: Int = 0
    @Published var bathScore: Int = 0
    @Published var weeklyWorkoutMinutes: Int = 0
    @Published var totalLifeScore: Int = 0

    var modelContext: ModelContext?

    func setup(context: ModelContext) {
        guard modelContext == nil else { return }
        modelContext = context
        loadData()
    }

    func loadData() {
        guard let modelContext else { return }

        // Fetch all habits from SwiftData
        let descriptor = FetchDescriptor<Habit>(sortBy: [SortDescriptor(\.sortOrder)])
        let habits = (try? modelContext.fetch(descriptor)) ?? []

        let activeHabitsList = habits.filter { !$0.isPaused }
        self.activeHabits = activeHabitsList.count

        // Calculate overall completion rate
        let totalRecords = activeHabitsList.flatMap(\.records)
        let completedRecords = totalRecords.filter { $0.completed }

        if !totalRecords.isEmpty {
            self.completionRate = Double(completedRecords.count) / Double(totalRecords.count)
        } else {
            self.completionRate = 0
        }

        // Calculate current streak (habits with active streaks today)
        let today = Calendar.current.startOfDay(for: Date())
        self.currentStreak = activeHabitsList.filter { habit in
            habit.records.contains { record in
                Calendar.current.isDate(record.date, inSameDayAs: today) && record.completed
            }
        }.count

        // Build habit progress data
        self.habitProgressData = activeHabitsList.prefix(5).map { habit in
            HabitProgressData(
                emoji: habit.emoji,
                name: habit.name,
                progress: habit.completionRate
            )
        }

        // Calculate weekly activity data
        let cal = Calendar.current
        let todayForWeek = cal.startOfDay(for: Date())
        let weekday = cal.component(.weekday, from: todayForWeek) - 1 // 0 = Sunday
        let weekStart = cal.date(byAdding: .day, value: -weekday, to: todayForWeek) ?? todayForWeek

        self.weeklyData = (0..<7).map { dayOffset in
            let day = cal.date(byAdding: .day, value: dayOffset, to: weekStart) ?? todayForWeek
            let count = activeHabitsList.filter { habit in
                habit.records.contains { record in
                    cal.isDate(record.date, inSameDayAs: day) && record.completed
                }
            }.count
            return count
        }

        // Load all-life data
        let sleepRecords = DataService.shared.loadSleepRecords()
        let bathRecords = DataService.shared.loadBathRecords()
        let workoutDescriptor = FetchDescriptor<WorkoutRecord>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        let workouts = (try? modelContext.fetch(workoutDescriptor)) ?? []

        // Sleep score
        let last7Sleep = sleepRecords.filter { $0.wakeTime >= cal.date(byAdding: .day, value: -7, to: Date())! }
        let avgSleepHours = last7Sleep.isEmpty ? 0 : last7Sleep.map(\.durationHours).reduce(0, +) / Double(last7Sleep.count)
        let sleepQualityScore = last7Sleep.isEmpty ? 0 : (last7Sleep.map { $0.quality.score }.reduce(0, +) / Double(last7Sleep.count) / 4.0)
        self.sleepScore = last7Sleep.isEmpty ? 0 : min(Int((avgSleepHours / 8.0) * 50 + sleepQualityScore * 50), 100)

        // Bath score
        let last7Bath = bathRecords.filter { $0.endTime >= cal.date(byAdding: .day, value: -7, to: Date())! }
        let avgBathMins = last7Bath.isEmpty ? 0 : Double(last7Bath.map(\.durationMinutes).reduce(0, +)) / Double(last7Bath.count)
        let bathSatScore = last7Bath.isEmpty ? 0 : (last7Bath.map { $0.satisfaction.score }.reduce(0, +) / Double(last7Bath.count) / 4.0)
        self.bathScore = last7Bath.isEmpty ? 0 : min(Int((avgBathMins / 20.0) * 50 + bathSatScore * 50), 100)

        // Weekly workout minutes
        let thisWeekWorkouts = workouts.filter { $0.date >= weekStart }
        self.weeklyWorkoutMinutes = thisWeekWorkouts.reduce(0) { $0 + $1.duration }

        // Total life score combining habits + sleep + bath + workout
        let totalCompletionRate = activeHabitsList.map(\.completionRate).reduce(0, +)
        let avgCompletionRate = totalCompletionRate / max(Double(activeHabitsList.count), 1)
        let habitScore = min(Int(avgCompletionRate * 40), 40)
        let sScore = min(sleepScore, 25)
        let bScore = min(bathScore, 15)
        let wScore = min(weeklyWorkoutMinutes / 2, 20)
        self.totalLifeScore = habitScore + sScore + bScore + wScore

        // Overall score uses total life score
        self.overallScore = totalLifeScore

        // Generate insights based on all data
        self.insights = generateInsights(from: activeHabitsList, sleep: sleepRecords, bath: bathRecords, workouts: workouts)
    }

    private func generateInsights(from habits: [Habit], sleep: [SleepRecord], bath: [BathRecord], workouts: [WorkoutRecord]) -> [ReportInsight] {
        var insights: [ReportInsight] = []
        let cal = Calendar.current

        // Check for high achievers
        let highPerformers = habits.filter { $0.completionRate >= 0.9 && $0.records.count >= 7 }
        if let topHabit = highPerformers.first {
            insights.append(ReportInsight(
                type: .positive,
                title: "\(topHabit.name)が絶好調！",
                description: "達成率\(Int(topHabit.completionRate * 100))%を維持しています。この調子で続けましょう！"
            ))
        }

        // Check for streak achievements
        let streakHabits = habits.filter { $0.streak >= 7 }.sorted { $0.streak > $1.streak }
        if let bestStreakHabit = streakHabits.first {
            insights.append(ReportInsight(
                type: .achievement,
                title: "\(bestStreakHabit.streak)日連続達成！",
                description: "\(bestStreakHabit.name)を\(bestStreakHabit.streak)日連続で達成しています。素晴らしい継続力です！"
            ))
        }

        // Sleep insight
        let last7Sleep = sleep.filter { $0.wakeTime >= cal.date(byAdding: .day, value: -7, to: Date())! }
        if !last7Sleep.isEmpty {
            let avg = last7Sleep.map(\.durationHours).reduce(0, +) / Double(last7Sleep.count)
            if avg < 6 {
                insights.append(ReportInsight(
                    type: .warning,
                    title: "睡眠時間が不足気味",
                    description: "平均\(String(format: "%.1f", avg))時間です。7時間以上を目指しましょう。"
                ))
            } else if avg >= 7 {
                insights.append(ReportInsight(
                    type: .positive,
                    title: "睡眠リズムが安定しています",
                    description: "平均\(String(format: "%.1f", avg))時間の良質な睡眠を取れています。"
                ))
            }
        }

        // Bath insight
        let last7Bath = bath.filter { $0.endTime >= cal.date(byAdding: .day, value: -7, to: Date())! }
        if last7Bath.count >= 5 {
            insights.append(ReportInsight(
                type: .positive,
                title: "お風呂習慣が素晴らしい！",
                description: "7日間で\(last7Bath.count)回入浴しています。リラックス習慣が身についています。"
            ))
        } else if !bath.isEmpty && last7Bath.count < 3 {
            insights.append(ReportInsight(
                type: .tip,
                title: "お風呂の回数が減っています",
                description: "7日間で\(last7Bath.count)回です。体を温めて質の良い睡眠につなげましょう。"
            ))
        }

        // Workout insight
        let weekWorkouts = workouts.filter { $0.date >= cal.date(byAdding: .day, value: -7, to: Date())! }
        if weekWorkouts.count >= 3 {
            insights.append(ReportInsight(
                type: .achievement,
                title: "運動習慣が順調！",
                description: "今週\(weekWorkouts.count)回、合計\(weeklyWorkoutMinutes)分の運動を記録しています。"
            ))
        } else if !workouts.isEmpty && weekWorkouts.isEmpty {
            insights.append(ReportInsight(
                type: .tip,
                title: "今週はまだ運動記録がありません",
                description: "軽い散歩からでも始めてみませんか？"
            ))
        }

        // Check for habits that need attention (low completion rate)
        let lowPerformers = habits.filter { $0.completionRate < 0.5 && $0.records.count >= 3 }
        if let strugglingHabit = lowPerformers.first {
            insights.append(ReportInsight(
                type: .tip,
                title: "\(strugglingHabit.name)の見直しを",
                description: "達成率が\(Int(strugglingHabit.completionRate * 100))%です。目標を小さく始めてみませんか？"
            ))
        }

        // Default insight if no specific ones generated
        if insights.isEmpty && !habits.isEmpty {
            insights.append(ReportInsight(
                type: .positive,
                title: "習慣作りを始めましょう！",
                description: "\(habits.count)個の習慣を記録中。継続的な記録でより詳細なインサイトが表示されます。"
            ))
        }

        return insights
    }
}

// MARK: - Supporting Types
enum ReportPeriod {
    case week, month, year
    
    var displayName: String {
        switch self {
        case .week: return "週間"
        case .month: return "月間"
        case .year: return "年間"
        }
    }
}

struct HabitProgressData: Identifiable {
    let id = UUID()
    let emoji: String
    let name: String
    let progress: Double
}

struct ReportInsight: Identifiable {
    let id = UUID()
    let type: InsightType
    let title: String
    let description: String
}

enum InsightType {
    case positive, tip, achievement, warning
    
    var icon: String {
        switch self {
        case .positive: return "hand.thumbsup.fill"
        case .tip: return "lightbulb.fill"
        case .achievement: return "star.fill"
        case .warning: return "exclamationmark.triangle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .positive: return .progressGreen
        case .tip: return .yellow
        case .achievement: return .orange
        case .warning: return .red
        }
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]? = nil
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: applicationActivities
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
