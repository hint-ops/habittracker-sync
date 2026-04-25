import SwiftUI
import SwiftData

enum LifeDestination: Identifiable {
    case bath, bathRoutine, diary, meal, sleep, packingList, workout, piano, manga, movie, liquidSelf, lifeTree, relationshipMap
    var id: Self { self }
}

// MARK: - Life Dashboard View
/// 各ライフ機能の今日のサマリーをまとめたハブ画面。
/// 習慣・TODO との連携も可視化する。
struct LifeView: View {
    @Environment(\.modelContext) private var modelContext
    @Binding var presentedDestination: LifeDestination?
    @State private var activeSheet: LifeDestination? = nil
    
    init(presentedDestination: Binding<LifeDestination?> = .constant(nil)) {
        _presentedDestination = presentedDestination
    }

    // SwiftData
    @Query(sort: \DiaryEntry.date, order: .reverse) private var diaryEntries: [DiaryEntry]
    @Query(sort: \WorkoutRecord.date, order: .reverse) private var workouts: [WorkoutRecord]
    @Query private var packingLists: [PackingList]
    @Query(sort: \PianoPracticePlan.createdAt, order: .reverse) private var pianoPlans: [PianoPracticePlan]
    @Query(sort: \MangaReadingPlan.createdAt, order: .reverse) private var mangaPlans: [MangaReadingPlan]
    @Query(sort: \MovieRecord.watchedDate, order: .reverse) private var movieRecords: [MovieRecord]
    @Query(sort: \WatchlistItem.priority, order: .reverse) private var watchlistItems: [WatchlistItem]
    @Query private var habits: [Habit]

    // UserDefaults-backed
    @StateObject private var mealVM = MealViewModel()
    @StateObject private var sleepVM = SleepViewModel()
    @StateObject private var bathVM = BathViewModel()

    private var cal: Calendar { Calendar.current }
    private var today: Date { cal.startOfDay(for: Date()) }

    // MARK: - Computed Summaries
    private var todaysDiary: DiaryEntry? {
        diaryEntries.first { cal.isDate($0.date, inSameDayAs: today) }
    }
    private var todaysWorkouts: [WorkoutRecord] {
        workouts.filter { cal.isDate($0.date, inSameDayAs: today) }
    }
    private var todaysWorkoutMinutes: Int {
        todaysWorkouts.reduce(0) { $0 + $1.duration }
    }
    private var todaysBurnedCalories: Int {
        todaysWorkouts.compactMap { $0.calories }.reduce(0, +)
    }
    private var todaysCalories: Int { mealVM.todayCalories }
    private var todaysProtein: Int { mealVM.todayProtein }
    private var lastSleep: SleepRecord? {
        sleepVM.records.sorted { $0.wakeTime > $1.wakeTime }.first
    }
    private var lastBath: BathRecord? {
        bathVM.records.sorted { $0.endTime > $1.endTime }.first
    }
    private var activePackingLists: [PackingList] {
        packingLists.filter { !$0.isArchived }
    }
    private var recentMovieCount: Int {
        movieRecords.count
    }
    private var watchlistCount: Int {
        watchlistItems.filter { !$0.isWatched }.count
    }
    /// Workout連携している習慣
    private var linkedWorkoutHabits: [Habit] {
        habits.filter { $0.linkedWorkoutType != nil && !$0.isPaused }
    }
    /// ピアノ連携している習慣
    private var linkedPianoHabits: [Habit] {
        habits.filter { $0.linkedPianoPlanId != nil && !$0.isPaused }
    }
    /// 漫画連携している習慣
    private var linkedMangaHabits: [Habit] {
        habits.filter { $0.linkedMangaPlanId != nil && !$0.isPaused }
    }
    private var allLinkedHabits: [Habit] {
        linkedWorkoutHabits + linkedPianoHabits + linkedMangaHabits
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    greetingHeader
                    todaySummaryCard
                    quickActionRow
                    integrationsSection
                    allFeaturesSection
                }
                .padding(.bottom, 30)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("ライフ")
            .navigationBarTitleDisplayMode(.large)
        }
        .fullScreenCover(item: $activeSheet) { dest in
            lifeSheetContent(dest)
        }
        .onChange(of: presentedDestination) { _, newValue in
            if let dest = newValue {
                activeSheet = dest
                presentedDestination = nil
            }
        }
    }

    // MARK: - Greeting
    private var greetingHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(greetingText)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.secondary)
                Text(todayFormatted)
                    .font(.system(size: 22, weight: .bold))
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
    }

    private var greetingText: String {
        let h = cal.component(.hour, from: Date())
        switch h {
        case 5..<11: return "おはよう 🌅"
        case 11..<17: return "こんにちは ☀️"
        case 17..<21: return "おつかれさま 🌇"
        default: return "こんばんは 🌙"
        }
    }

    private var todayFormatted: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M月d日 (E)"
        return f.string(from: Date())
    }

    // MARK: - Today Summary (hero card)
    private var todaySummaryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("今日の記録", systemImage: "sparkles")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.secondary)
                Spacer()
            }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                summaryTile(
                    icon: "figure.run", color: .green,
                    title: "運動", value: "\(todaysWorkoutMinutes)",
                    unit: "分", subtitle: todaysWorkoutMinutes > 0 ? "\(todaysBurnedCalories) kcal 消費" : "未記録",
                    action: { activeSheet = .workout }
                )
                summaryTile(
                    icon: "fork.knife", color: .orange,
                    title: "食事", value: "\(todaysCalories)",
                    unit: "kcal", subtitle: mealVM.todayMeals.isEmpty ? "未記録" : "P \(todaysProtein)g",
                    action: { activeSheet = .meal }
                )
                summaryTile(
                    icon: "moon.zzz.fill", color: .indigo,
                    title: "睡眠",
                    value: lastSleep.map { String(format: "%.1f", $0.durationHours) } ?? "--",
                    unit: "h",
                    subtitle: lastSleep.map { $0.quality.displayName } ?? "未記録",
                    action: { activeSheet = .sleep }
                )
                summaryTile(
                    icon: "drop.fill", color: .blue,
                    title: "お風呂",
                    value: lastBath.map { String(format: "%d", $0.durationMinutes) } ?? "--",
                    unit: "分",
                    subtitle: lastBath.map { $0.satisfaction.displayName } ?? "未記録",
                    action: { activeSheet = .bath }
                )
                summaryTile(
                    icon: "book.fill", color: .purple,
                    title: "日記",
                    value: todaysDiary != nil ? todaysDiary!.mood.emoji : "—",
                    unit: "",
                    subtitle: todaysDiary != nil ? "記録済み" : "未記録",
                    action: { activeSheet = .diary }
                )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .padding(.horizontal, 16)
    }

    private func summaryTile(icon: String, color: Color, title: String, value: String, unit: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [color.opacity(0.2), color.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 28, height: 28)

                        Image(systemName: icon)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(color)
                    }
                    Text(title)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.secondary)
                    Spacer()
                }
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(value)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [color, color.opacity(0.7)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    Text(unit)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }
                Text(subtitle)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [color.opacity(0.3), color.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Quick Actions
    private var quickActionRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("クイック記録")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.secondary)
                .padding(.horizontal, 20)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    quickActionChip("運動記録", icon: "figure.run", color: .green) { activeSheet = .workout }
                    quickActionChip("食事記録", icon: "fork.knife", color: .orange) { activeSheet = .meal }
                    quickActionChip("睡眠", icon: "bed.double.fill", color: .indigo) { activeSheet = .sleep }
                    quickActionChip("お風呂", icon: "drop.fill", color: .blue) { activeSheet = .bath }
                    quickActionChip("お風呂ルーチン", icon: "list.bullet.rectangle.fill", color: .cyan) { activeSheet = .bathRoutine }
                    quickActionChip("日記", icon: "book.fill", color: .purple) { activeSheet = .diary }
                    quickActionChip("ピアノ", icon: "music.note", color: .pink) { activeSheet = .piano }
                    quickActionChip("漫画", icon: "book.closed", color: .indigo) { activeSheet = .manga }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private func quickActionChip(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .bold))
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [color, color.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: color.opacity(0.4), radius: 8, x: 0, y: 4)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Integrations (習慣/TODO連携)
    @ViewBuilder
    private var integrationsSection: some View {
        if !allLinkedHabits.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("連携中の習慣", systemImage: "link")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("記録すると自動完了")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 20)

                VStack(spacing: 8) {
                    ForEach(allLinkedHabits) { habit in
                        linkedHabitRow(habit)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func linkedHabitRow(_ habit: Habit) -> some View {
        let done = habit.isCompletedToday()
        let accent = HabitColor(rawValue: habit.color)?.swiftUIColor ?? .turquoise
        return HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(accent.opacity(0.18))
                    .frame(width: 36, height: 36)
                if habit.iconType == .sfSymbol {
                    Image(systemName: habit.sfSymbolName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(accent)
                } else {
                    Text(habit.emoji).font(.system(size: 18))
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(habit.name)
                    .font(.system(size: 14, weight: .semibold))
                if let wt = habit.linkedWorkoutType {
                    HStack(spacing: 4) {
                        Image(systemName: wt.icon)
                            .font(.system(size: 10))
                        Text(wt.displayName)
                            .font(.system(size: 10))
                    }
                    .foregroundColor(.secondary)
                } else if habit.linkedPianoPlanId != nil {
                    HStack(spacing: 4) {
                        Image(systemName: "music.note")
                            .font(.system(size: 10))
                        Text("ピアノ練習")
                            .font(.system(size: 10))
                    }
                    .foregroundColor(.secondary)
                } else if habit.linkedMangaPlanId != nil {
                    HStack(spacing: 4) {
                        Image(systemName: "book.closed")
                            .font(.system(size: 10))
                        Text("漫画読破")
                            .font(.system(size: 10))
                    }
                    .foregroundColor(.secondary)
                }
            }
            Spacer()
            if done {
                Label("達成", systemImage: "checkmark.circle.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.green)
            } else {
                Text("未達成")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.secondary)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    // MARK: - All Features
    private var allFeaturesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("すべての機能")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.secondary)
                .padding(.horizontal, 20)

            VStack(spacing: 8) {
                lifeRow(icon: "book.fill", title: "日記",
                        subtitle: todaysDiary != nil ? "今日は記録済み ✓" : "\(diaryEntries.count)件の記録",
                        color: .purple) { activeSheet = .diary }
                lifeRow(icon: "fork.knife", title: "食事管理",
                        subtitle: mealVM.todayMeals.isEmpty ? "記録なし" : "\(mealVM.todayMeals.count)食 / \(todaysCalories)kcal",
                        color: .orange) { activeSheet = .meal }
                lifeRow(icon: "moon.zzz.fill", title: "睡眠管理",
                        subtitle: sleepVM.currentStreak > 0 ? "連続 \(sleepVM.currentStreak)日 / Score \(sleepVM.sleepScore)" : "\(sleepVM.records.count)件の記録",
                        color: .indigo) { activeSheet = .sleep }
                lifeRow(icon: "drop.fill", title: "お風呂記録",
                        subtitle: bathVM.todayBathStartTime != nil ? "今日 \(bathVM.todayBathStartTimeFormatted ?? "")に入浴 / Score \(bathVM.bathScore)" : "目標: \(bathVM.idealBathTimeFormatted)までに入浴",
                        color: .blue) { activeSheet = .bath }
                lifeRow(icon: "figure.run", title: "トレーニング",
                        subtitle: todaysWorkouts.isEmpty ? "未記録" : "今日 \(todaysWorkouts.count)件 / \(todaysWorkoutMinutes)分",
                        color: .green) { activeSheet = .workout }
                lifeRow(icon: "bag.fill", title: "持ち物リスト",
                        subtitle: activePackingLists.isEmpty ? "リストなし" : "\(activePackingLists.count)件のリスト",
                        color: .pink) { activeSheet = .packingList }
                let activePlan = pianoPlans.first { $0.isActive }
                lifeRow(icon: "music.note", title: "ピアノ練習",
                        subtitle: activePlan != nil ? "\(activePlan!.name) · ステップ\(activePlan!.completedStepsCount)/\(max(activePlan!.practiceSteps.count,1))" : "計画を作成しましょう",
                        color: .pink) { activeSheet = .piano }
                let activeManga = mangaPlans.first { $0.isActive }
                lifeRow(icon: "book.closed", title: "漫画読破",
                        subtitle: activeManga != nil ? "\(activeManga!.name) · \(activeManga!.completedVolumesCount)/\(max(activeManga!.totalVolumesCount,1))巻" : "計画を作成しましょう",
                        color: .indigo) { activeSheet = .manga }
                lifeRow(icon: "film.fill", title: "映画探求",
                        subtitle: recentMovieCount > 0 ? "\(recentMovieCount)本記録 / ウォッチリスト\(watchlistCount)件" : "映画を観て自分の趣味嗜好を探そう",
                        color: .indigo) { activeSheet = .movie }
                lifeRow(icon: "water.waves", title: "リキッド自己",
                        subtitle: "多面的自己提示：弱み・強み・一貫性・柔軟性",
                        color: .teal) { activeSheet = .liquidSelf }
                lifeRow(icon: "tree.fill", title: "人生成長ツリー",
                        subtitle: "自己認識→分解→再構築→世界接続→目的地",
                        color: .indigo) { activeSheet = .lifeTree }
                lifeRow(icon: "person.2.fill", title: "人間関係マップ",
                        subtitle: "誰とどうだったか、距離感と変化を記録",
                        color: .pink) { activeSheet = .relationshipMap }
            }
            .padding(.horizontal, 16)
        }
    }

    @ViewBuilder
    private func lifeSheetContent(_ dest: LifeDestination) -> some View {
        switch dest {
        case .bath: LifeBathDetailView()
        case .bathRoutine: BathRoutineView()
        case .diary: DiaryView()
        case .meal: MealView()
        case .sleep: SleepView()
        case .packingList: PackingListsView()
        case .workout: WorkoutView()
        case .piano: PianoPracticeView()
        case .manga: MangaReadingView()
        case .movie: MovieDiscoveryView()
        case .liquidSelf: LiquidSelfView()
        case .lifeTree: LifeTreeView()
        case .relationshipMap: RelationshipMapView()
        }
    }

    private func lifeRow(icon: String, title: String, subtitle: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11)
                        .fill(
                            LinearGradient(
                                colors: [color, color.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: color.opacity(0.4), radius: 8, x: 0, y: 4)

                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white)
                }
                .frame(width: 42, height: 42)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(.tertiaryLabel))
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [color.opacity(0.2), color.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

private struct LifeBathDetailView: View {
    @StateObject private var viewModel = BathViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var timerTick = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    statusCard
                    statsCard
                    recentRecordsCard
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("お風呂記録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
        .sheet(isPresented: $viewModel.showFinishSheet) {
            LifeBathFinishSheet(viewModel: viewModel)
        }
        .onReceive(timer) { _ in
            if viewModel.isBathing {
                timerTick.toggle()
            }
        }
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("今日のお風呂", systemImage: "drop.fill")
                .font(.headline)
                .foregroundStyle(.blue)

            if viewModel.isBathing {
                VStack(alignment: .leading, spacing: 6) {
                    Text("入浴中")
                        .font(.title3.weight(.bold))
                    Text(viewModel.elapsedBathTime)
                        .font(.system(.body, design: .rounded).monospacedDigit())
                        .foregroundStyle(.secondary)
                        .id(timerTick)
                }

                HStack(spacing: 12) {
                    Button("記録を終了") {
                        viewModel.showFinishSheet = true
                    }
                    .buttonStyle(.borderedProminent)

                    Button("キャンセル") {
                        viewModel.cancelBathTimer()
                    }
                    .buttonStyle(.bordered)
                }
            } else {
                Text(viewModel.motivationMessage)
                    .foregroundStyle(.secondary)

                Button("入浴を開始") {
                    viewModel.startBathTimer()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    private var statsCard: some View {
        HStack(spacing: 12) {
            statItem(title: "目標時間", value: viewModel.idealBathTimeFormatted)
            statItem(title: "スコア", value: "\(viewModel.bathScore)")
            statItem(title: "記録数", value: "\(viewModel.records.count)")
        }
    }

    private var recentRecordsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("最近の記録", systemImage: "clock.arrow.circlepath")
                .font(.headline)

            if viewModel.records.isEmpty {
                Text("まだ記録がありません")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.records.sorted { $0.endTime > $1.endTime }.prefix(5)) { record in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(record.endTime.formatted(date: .abbreviated, time: .shortened))
                                .font(.subheadline.weight(.semibold))
                            Text(record.durationFormatted)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\(record.satisfaction.emoji) \(record.satisfaction.displayName)")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(record.satisfaction.color)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    private func statItem(title: String, value: String) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.headline)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
}

private struct LifeBathFinishSheet: View {
    @ObservedObject var viewModel: BathViewModel

    var body: some View {
        NavigationStack {
            Form {
                Picker("満足度", selection: $viewModel.newSatisfaction) {
                    ForEach(BathSatisfaction.allCases, id: \.self) { satisfaction in
                        Text("\(satisfaction.emoji) \(satisfaction.displayName)")
                            .tag(satisfaction)
                    }
                }

                TextField("メモ", text: $viewModel.newNotes, axis: .vertical)
            }
            .navigationTitle("入浴を終了")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        viewModel.showFinishSheet = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        viewModel.stopBathTimer(satisfaction: viewModel.newSatisfaction)
                    }
                }
            }
        }
    }
}
