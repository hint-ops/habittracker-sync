import SwiftUI
import Charts

struct HabitsView: View {
    @StateObject private var viewModel = HabitsViewModel()
    @StateObject private var profileViewModel = ProfileViewModel()
    @Environment(\.modelContext) private var modelContext
    @State private var showAddSheet = false
    @State private var editingHabit: Habit? = nil
    @State private var showReflectionSheet = false
    @State private var selectedCategory: HabitCategory? = nil
    @State private var showDeleteConfirm = false
    @State private var habitToDelete: Habit? = nil
    @State private var selectedHabit: Habit? = nil
    @State private var showCelebration = false
    @State private var completedHabitStreak = 0
    @State private var showAllHabits = false
    @State private var reorderMode = false
    @State private var showConfetti = false
    
    let weekDays = ["日", "月", "火", "水", "木", "金", "土"]
    
    private var completedCount: Int {
        viewModel.todayHabits.filter { viewModel.isHabitCompletedToday($0) }.count
    }

    private var profileTaglineDisplay: String {
        (profileViewModel.userProfile.tagline ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 画面に表示される習慣ソース (今日のみ or すべて).
    private var baseHabits: [Habit] {
        showAllHabits ? viewModel.allHabits : viewModel.todayHabits
    }

    private var filteredHabits: [Habit] {
        guard let cat = selectedCategory else { return baseHabits }
        return baseHabits.filter { $0.category == cat }
    }
    
    /// Editor sheet の最初の表示が遅いのを軽減するためのプリウォーム済みフラグ。
    @State private var editorPrewarmed = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.secondarySystemGroupedBackground).ignoresSafeArea()

                // 不可視のHabitEditorSheetをプリウォームしてSwiftUIコンパイラをキャッシュ
                if !editorPrewarmed {
                    HabitEditorSheet(
                        mode: .add, weekDays: weekDays,
                        onSave: { _ in }, onCancel: { }
                    )
                    .frame(width: 0, height: 0)
                    .opacity(0)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                }
                
                VStack(spacing: 0) {
                    // Scope (今日/すべて) + category filter pills (統合行)
                    HStack(spacing: 10) {
                        Picker("", selection: $showAllHabits) {
                            Text("今日").tag(false)
                            Text("すべて").tag(true)
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 140)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                pillButton("すべて", isSelected: selectedCategory == nil) {
                                    selectedCategory = nil
                                }
                                ForEach(HabitCategory.allCases, id: \.self) { cat in
                                    pillButton("\(cat.emoji) \(cat.rawValue)", isSelected: selectedCategory == cat) {
                                        selectedCategory = cat
                                    }
                                }
                            }
                            .padding(.trailing, 16)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 10)
                    
                    if baseHabits.isEmpty {
                        emptyState
                    } else if reorderMode {
                        reorderListView
                    } else {
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 14) {
                                progressHeader

                                // Milestone celebration banner
                                if let milestoneHabit = viewModel.todayHabits.first(where: { habit in habit.justReachedMilestone != nil }) {
                                    milestoneBanner(for: milestoneHabit)
                                }

                                WeeklyHabitChart(habits: viewModel.habits)

                                // Moment-grouped sections
                                ForEach(viewModel.habitsByMoment(in: filteredHabits), id: \.moment) { group in
                                    VStack(spacing: 10) {
                                        momentHeader(group.moment, count: group.habits.count,
                                                     completed: group.habits.filter { $0.isCompletedToday() }.count)
                                        ForEach(group.habits) { habit in
                                            HabitRow(
                                                habit: habit,
                                                isCompleted: viewModel.isHabitCompletedToday(habit),
                                                onToggle: { handleHabitToggle(habit) },
                                                onEdit: { editHabit(habit) },
                                                onDelete: {
                                                    habitToDelete = habit
                                                    showDeleteConfirm = true
                                                },
                                                onDetail: { selectedHabit = habit },
                                                onSafeDay: { viewModel.useSafeDay(habit) }
                                            )
                                            .opacity(habit.isPaused ? 0.6 : 1.0)
                                        }
                                    }
                                }

                                Spacer(minLength: 80)
                            }
                            .padding(.horizontal, 16)
                            .padding(.top, 4)
                        }
                    }
                }
                
                // Floating buttons: reflection + add
                VStack {
                    Spacer()
                    HStack(spacing: 10) {
                        Button { showReflectionSheet = true } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 15, weight: .bold))
                                Text("今日の振り返り")
                                    .font(.system(size: 14, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                Capsule()
                                    .fill(LinearGradient(colors: [.purple, .pink], startPoint: .leading, endPoint: .trailing))
                                    .shadow(color: .purple.opacity(0.35), radius: 10, y: 4)
                            )
                        }
                        Button { showAddSheet = true } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "plus")
                                    .font(.system(size: 18, weight: .bold))
                                Text("習慣追加")
                                    .font(.system(size: 16, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(
                                Capsule()
                                    .fill(LinearGradient(colors: [.turquoise, Color(red: 0.2, green: 0.6, blue: 0.8)], startPoint: .leading, endPoint: .trailing))
                                    .shadow(color: .turquoise.opacity(0.4), radius: 12, y: 6)
                            )
                        }
                    }
                    .padding(.bottom, 16)
                }
            }
            .onAppear {
                viewModel.setup(context: modelContext)
                profileViewModel.setup(context: modelContext)
            }
            .task {
                // 初回描画後に少し待ってからプリウォーム済みフラグをON (レンダリング負荷を軽減)
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                editorPrewarmed = true
            }
            .navigationTitle("習慣")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if reorderMode {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("完了") { withAnimation { reorderMode = false } }
                            .fontWeight(.bold)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            withAnimation { reorderMode.toggle() }
                        } label: {
                            Label(reorderMode ? "並び替え終了" : "並び替え",
                                  systemImage: "arrow.up.arrow.down.square")
                        }
                        Divider()
                        Button(role: .destructive) {
                            let completed = viewModel.todayHabits.filter { viewModel.isHabitCompletedToday($0) }
                            for h in completed { viewModel.deleteHabit(h) }
                        } label: {
                            Label("完了済みを削除", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                HabitEditorSheet(
                    mode: .add,
                    weekDays: weekDays,
                    onSave: { draft in
                        viewModel.addHabit(from: draft)
                        showAddSheet = false
                        profileViewModel.checkAndUnlockBadges(habits: viewModel.habits)
                    },
                    onCancel: { showAddSheet = false }
                )
            }
            .sheet(item: $editingHabit) { habit in
                HabitEditorSheet(
                    mode: .edit(habit),
                    weekDays: weekDays,
                    onSave: { draft in
                        viewModel.updateHabit(habit, from: draft)
                        editingHabit = nil
                    },
                    onCancel: { editingHabit = nil }
                )
            }
            .sheet(item: $selectedHabit) { habit in HabitDetailSheet(habit: habit) }
            .sheet(isPresented: $showReflectionSheet) {
                DailyReflectionView(habits: viewModel.habits)
            }
            .confirmationDialog("習慣を削除", isPresented: $showDeleteConfirm, presenting: habitToDelete) { habit in
                Button("削除", role: .destructive) { viewModel.deleteHabit(habit); habitToDelete = nil }
                Button("キャンセル", role: .cancel) { habitToDelete = nil }
            }
            .overlay {
                if showCelebration {
                    CelebrationOverlay(streak: completedHabitStreak, isShowing: $showCelebration)
                }
            }
        }
    }
    
    // MARK: - Reorder list (native drag)
    private var reorderListView: some View {
        List {
            Section {
                ForEach(filteredHabits) { habit in
                    HStack(spacing: 12) {
                        HabitIconView(habit: habit, size: 22)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(habit.name).font(.system(size: 15, weight: .semibold))
                            HStack(spacing: 5) {
                                Label(habit.moment.displayName, systemImage: habit.moment.icon)
                                    .font(.system(size: 10))
                                    .foregroundColor(habit.moment.color)
                            }
                        }
                        Spacer()
                        Image(systemName: "line.3.horizontal")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 2)
                }
                .onMove { src, dst in
                    var list = filteredHabits
                    list.move(fromOffsets: src, toOffset: dst)
                    for (i, h) in list.enumerated() { h.sortOrder = i }
                    viewModel.saveHabits()
                }
            } header: {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.up.arrow.down")
                    Text("ドラッグハンドルで並び替え")
                }
            }
        }
        .listStyle(.insetGrouped)
        .environment(\.editMode, .constant(.active))
    }

    // MARK: - Components
    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "sparkles")
                .font(.system(size: 60))
                .foregroundColor(.turquoise.opacity(0.5))
            Text("習慣を追加して\n毎日の成長を記録しましょう")
                .font(.system(size: 17))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
    }
    
    // MARK: - New Progress Header (big ring + rich chips)
    private var progressHeader: some View {
        let total = viewModel.todayHabits.count
        let done = viewModel.todayCompletedCount
        let rate = total > 0 ? Double(done) / Double(total) : 0
        let bestStreak = viewModel.habits.map { $0.streak }.max() ?? 0
        let totalCompletions = viewModel.totalCompletions

        return VStack(spacing: 12) {
            HStack(spacing: 10) {
                Text(profileViewModel.userProfile.emojiAvatar)
                    .font(.system(size: 26))
                VStack(alignment: .leading, spacing: 2) {
                    Text(profileViewModel.userProfile.name)
                        .font(.system(size: 14, weight: .bold))
                        .lineLimit(1)
                    if !profileTaglineDisplay.isEmpty {
                        Text(profileTaglineDisplay)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 16) {
                // Progress ring
                ZStack {
                    Circle().stroke(Color(.systemGray5), lineWidth: 7)
                    Circle()
                        .trim(from: 0, to: rate)
                        .stroke(
                            LinearGradient(colors: [.turquoise, Color(red: 0.2, green: 0.7, blue: 0.4)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing),
                            style: StrokeStyle(lineWidth: 7, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 0.5), value: rate)
                    VStack(spacing: 0) {
                        Text("\(Int(rate * 100))")
                            .font(.system(size: 17, weight: .heavy, design: .rounded))
                        Text("%")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                }
                .frame(width: 62, height: 62)

                VStack(alignment: .leading, spacing: 5) {
                    Text(showAllHabits ? "すべての習慣" : "今日の進捗")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.secondary)
                    Text("\(done)/\(total) 完了")
                        .font(.system(size: 19, weight: .heavy))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            headerChip("🔥 最長 \(bestStreak)日", color: .orange)
                            headerChip("✅ 累計 \(totalCompletions)回", color: .turquoise)
                            if viewModel.todayRemainingCount > 0 {
                                headerChip("残り \(viewModel.todayRemainingCount)件", color: .secondary)
                            } else if total > 0 {
                                headerChip("🎉 今日達成!", color: .pink)
                            }
                        }
                    }
                }
                Spacer(minLength: 0)
            }

            // Linear progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(.systemGray5)).frame(height: 6)
                    Capsule()
                        .fill(LinearGradient(colors: [.turquoise, Color(red: 0.2, green: 0.7, blue: 0.4)],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(0, geo.size.width * rate), height: 6)
                        .animation(.spring(response: 0.5), value: rate)
                }
            }
            .frame(height: 6)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    private func headerChip(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(color)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(color.opacity(0.14))
            .clipShape(Capsule())
    }

    private func momentHeader(_ moment: HabitMoment, count: Int, completed: Int) -> some View {
        HStack(spacing: 8) {
            Image(systemName: moment.icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(moment.color)
            Text(moment.displayName)
                .font(.system(size: 15, weight: .bold))
            Text("\(completed)/\(count)")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.secondary)
                .padding(.horizontal, 7).padding(.vertical, 2)
                .background(moment.color.opacity(0.15))
                .clipShape(Capsule())
            Spacer()
            if completed == count && count > 0 {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 13))
                    .foregroundColor(.progressGreen)
            }
        }
        .padding(.top, 6)
    }

    private func milestoneBanner(for habit: Habit) -> some View {
        let milestone = habit.justReachedMilestone ?? 0
        return HStack(spacing: 12) {
            Text("🏆")
                .font(.system(size: 32))
            VStack(alignment: .leading, spacing: 2) {
                Text("\(milestone)日継続達成!")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                Text("「\(habit.name)」 おめでとう！")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.9))
            }
            Spacer()
            Image(systemName: "sparkles")
                .font(.system(size: 18))
                .foregroundColor(.white)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(LinearGradient(colors: [.orange, .pink, .purple],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .shadow(color: .orange.opacity(0.3), radius: 10, y: 4)
        )
    }
    
    private func pillButton(_ title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? Color.turquoise : Color(.systemBackground))
                .cornerRadius(20)
        }
        .buttonStyle(.plain)
    }
    
    private func editHabit(_ habit: Habit) {
        editingHabit = habit
    }
    
    private func handleHabitToggle(_ habit: Habit) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            viewModel.toggleHabitCompletion(habit)
            if viewModel.isHabitCompletedToday(habit) {
                completedHabitStreak = habit.streak
                // Any milestone hit triggers celebration
                if Habit.milestones.contains(habit.streak) {
                    showCelebration = true
                }
                profileViewModel.addXP(10)
                profileViewModel.checkAndUnlockBadges(habits: viewModel.habits)
            }
        }
    }
}

// MARK: - Habit Icon (emoji or SF Symbol)
struct HabitIconView: View {
    let habit: Habit
    var size: CGFloat = 24
    var tintColor: Color? = nil

    var body: some View {
        if habit.iconType == .sfSymbol {
            Image(systemName: habit.sfSymbolName)
                .font(.system(size: size * 0.75, weight: .semibold))
                .foregroundColor(tintColor ?? (HabitColor(rawValue: habit.color)?.swiftUIColor ?? .turquoise))
        } else {
            Text(habit.emoji).font(.system(size: size))
        }
    }
}

extension Habit {
    /// スケジュールを短く文字列化 (UI表示用)
    var scheduleShortLabel: String {
        var base: String
        switch scheduleType {
        case .weekly:
            let sorted = targetDays.sorted()
            if sorted == [0,1,2,3,4,5,6] { base = "毎日" }
            else if sorted == [1,2,3,4,5] { base = "平日" }
            else if sorted == [0,6] { base = "週末" }
            else {
                let names = ["日","月","火","水","木","金","土"]
                base = sorted.isEmpty ? "曜日未設定" : sorted.map { names[$0] }.joined()
            }
        case .specificDates:
            base = "特定\(specificDates.count)日"
        case .interval:
            base = "\(intervalDays)日ごと"
        case .frequency:
            base = "\(frequencyPeriod.displayName)\(frequencyCount)回"
        case .monthlyWeekday:
            let names = ["日","月","火","水","木","金","土"]
            base = monthlyWeekdaySlots.prefix(3).map { "第\($0.week)\(names[$0.weekday])" }.joined(separator: ",")
            if monthlyWeekdaySlots.count > 3 { base += "他" }
            if base.isEmpty { base = "月内未設定" }
        }
        if !additionalDates.isEmpty { base += " +\(additionalDates.count)日" }
        return base
    }
}

// MARK: - Habit Row (unified TodoCard-like style)
struct HabitRow: View {
    let habit: Habit
    let isCompleted: Bool
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    let onDetail: () -> Void
    let onSafeDay: (() -> Void)?
    @State private var pulse: CGFloat = 1.0

    private var accentColor: Color {
        HabitColor(rawValue: habit.color)?.swiftUIColor ?? .turquoise
    }

    private var weekdayLabel: String {
        let all = [0,1,2,3,4,5,6]
        if habit.targetDays.sorted() == all { return "毎日" }
        if habit.targetDays.sorted() == [1,2,3,4,5] { return "平日" }
        if habit.targetDays.sorted() == [0,6] { return "週末" }
        let names = ["日","月","火","水","木","金","土"]
        return habit.targetDays.sorted().map { names[$0] }.joined()
    }

    var body: some View {
        HStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 3)
                .fill(
                    LinearGradient(
                        colors: [habit.moment.color, habit.moment.color.opacity(0.6)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 4)
                .padding(.vertical, 10)
                .padding(.leading, 2)

            HStack(spacing: 12) {
                Button(action: {
                    onToggle()
                    withAnimation(.interpolatingSpring(stiffness: 280, damping: 12)) { pulse = 1.12 }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                        withAnimation(.spring()) { pulse = 1.0 }
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: isCompleted
                                        ? [Color.progressGreen, Color(red: 0.1, green: 0.7, blue: 0.4)]
                                        : [accentColor.opacity(0.18), accentColor.opacity(0.08)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 46, height: 46)
                            .shadow(color: isCompleted ? Color.progressGreen.opacity(0.4) : accentColor.opacity(0.3), radius: 8, x: 0, y: 4)

                        if isCompleted {
                            Image(systemName: "checkmark")
                                .font(.system(size: 18, weight: .heavy))
                                .foregroundColor(.white)
                                .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
                        } else {
                            HabitIconView(habit: habit, size: 24)
                        }
                    }
                }
                .buttonStyle(.plain)
                .scaleEffect(pulse)

                VStack(alignment: .leading, spacing: 5) {
                    Text(habit.name)
                        .font(.system(size: 16, weight: .semibold))
                        .strikethrough(isCompleted)
                        .opacity(isCompleted ? 0.55 : 1)
                        .lineLimit(1)

                    HStack(spacing: 6) {
                        chip(text: "\(habit.moment.emoji) \(habit.moment.displayName)",
                             bg: habit.moment.color.opacity(0.15), fg: habit.moment.color)
                        if habit.streak > 0 {
                            chip(text: "🔥 \(habit.streak)日", bg: Color.orange.opacity(0.15), fg: .orange)
                        }
                        if habit.weeklyGoal > 0 {
                            chip(text: "週 \(habit.thisWeekCompletionCount)/\(habit.weeklyGoal)",
                                 bg: Color.turquoise.opacity(0.15), fg: .turquoise)
                        }
                        if habit.isPaused {
                            chip(text: "⏸ 停止中", bg: Color.gray.opacity(0.18), fg: .secondary)
                        }
                    }
                    .lineLimit(1)

                    HStack(spacing: 4) {
                        Image(systemName: habit.scheduleType.icon)
                            .font(.system(size: 9))
                            .foregroundColor(.secondary)
                        if habit.scheduleType == .weekly {
                            ForEach(0..<7) { i in
                                Circle()
                                    .fill(habit.targetDays.contains(i) ? accentColor : Color.secondary.opacity(0.2))
                                    .frame(width: 5, height: 5)
                            }
                        }
                        Text(habit.scheduleShortLabel)
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                            .padding(.leading, 2)
                        if let wt = habit.linkedWorkoutType {
                            Image(systemName: wt.icon)
                                .font(.system(size: 9))
                                .foregroundColor(.orange)
                        }
                    }
                }

                Spacer(minLength: 0)

                Menu {
                    Button { onDetail() } label: { Label("詳細を見る", systemImage: "chart.bar.fill") }
                    Button { onEdit() } label: { Label("編集", systemImage: "pencil") }
                    if let onSafeDay, habit.canUseSafeDay() {
                        Button { onSafeDay() } label: {
                            Label("セーフデイを使う (今月分)", systemImage: "shield.checkered")
                        }
                    }
                    Divider()
                    Button(role: .destructive) { onDelete() } label: {
                        Label("削除", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.secondary)
                        .frame(width: 30, height: 30)
                        .background(Color(.tertiarySystemGroupedBackground))
                        .clipShape(Circle())
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(
                            isCompleted
                                ? LinearGradient(colors: [Color.progressGreen.opacity(0.5), Color.progressGreen.opacity(0.2)], startPoint: .leading, endPoint: .trailing)
                                : LinearGradient(colors: [Color.clear], startPoint: .leading, endPoint: .trailing),
                            lineWidth: 1.5
                        )
                )
        )
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { onDetail() }
    }

    private func chip(text: String, bg: Color, fg: Color) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .foregroundColor(fg)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(bg)
            .clipShape(Capsule())
    }
}

// MARK: - Habit Editor (unified Add/Edit sheet)
struct HabitDraft {
    var name: String = ""
    var iconType: HabitIconType = .emoji
    var emoji: String = "✨"
    var sfSymbolName: String = "star.fill"
    var color: HabitColor = .turquoise
    var category: HabitCategory = .other
    var moment: HabitMoment = .anytime
    var weeklyGoal: Int = 0

    // Schedule
    var scheduleType: HabitScheduleType = .weekly
    var targetDays: [Int] = [1,2,3,4,5]
    var specificDates: [Date] = []
    var intervalDays: Int = 2
    var intervalAnchor: Date = Calendar.current.startOfDay(for: Date())
    var frequencyCount: Int = 3
    var frequencyPeriod: HabitFrequencyPeriod = .week
    var monthlyWeekdaySlots: [MonthlyWeekdaySlot] = []
    var additionalDates: [Date] = []
    var excludedDates: [Date] = []

    var linkedWorkoutType: WorkoutType? = nil

    var hasReminder: Bool = false
    var reminderTime: Date? = nil
    var memo: String = ""
    var isPaused: Bool = false
}

/// SF Symbol候補 (ジャンル別)
enum HabitSymbols {
    static let all: [String] = [
        // Activity / Fitness
        "figure.run", "figure.walk", "figure.strengthtraining.traditional",
        "figure.mind.and.body", "figure.pool.swim", "bicycle", "dumbbell.fill",
        // Health
        "heart.fill", "pills.fill", "cross.case.fill", "stethoscope", "bed.double.fill",
        // Work / Study
        "book.fill", "graduationcap.fill", "pencil.and.outline",
        "laptopcomputer", "briefcase.fill",
        // Mindfulness
        "leaf.fill", "sparkles", "sun.max.fill", "moon.stars.fill",
        // Food / Water
        "fork.knife", "drop.fill", "cup.and.saucer.fill", "carrot.fill",
        // Creative
        "paintbrush.fill", "music.note", "camera.fill", "gamecontroller.fill",
        // Misc
        "star.fill", "bolt.fill", "flame.fill", "target",
        "checkmark.seal.fill", "hand.thumbsup.fill", "alarm.fill"
    ]
}

enum HabitEditorMode {
    case add
    case edit(Habit)
}

struct HabitEditorSheet: View {
    let mode: HabitEditorMode
    let weekDays: [String]
    let onSave: (HabitDraft) -> Void
    let onCancel: () -> Void

    @State private var draft = HabitDraft()
    @State private var showEmojiPicker = false
    @State private var reminderTimeState: Date = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date()) ?? Date()

    private var isEdit: Bool {
        if case .edit = mode { return true }
        return false
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("習慣名") {
                    TextField("例：朝のジョギング、読書", text: $draft.name)
                }

                Section("アイコン") {
                    Picker("種類", selection: $draft.iconType) {
                        ForEach(HabitIconType.allCases, id: \.self) { t in
                            Text(t.displayName).tag(t)
                        }
                    }
                    .pickerStyle(.segmented)

                    // Preview
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 14)
                                .fill(draft.color.swiftUIColor.opacity(0.18))
                                .frame(width: 64, height: 64)
                            if draft.iconType == .emoji {
                                Text(draft.emoji).font(.system(size: 34))
                            } else {
                                Image(systemName: draft.sfSymbolName)
                                    .font(.system(size: 28, weight: .semibold))
                                    .foregroundColor(draft.color.swiftUIColor)
                            }
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("プレビュー").font(.system(size: 13, weight: .semibold))
                            Text(draft.iconType == .emoji ? "絵文字モード" : "SF Symbolモード")
                                .font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                    }

                    if draft.iconType == .emoji {
                        Button { showEmojiPicker = true } label: {
                            HStack {
                                Image(systemName: "face.smiling")
                                Text("全絵文字から選ぶ")
                                Spacer()
                                Image(systemName: "chevron.right").font(.caption).foregroundColor(.secondary)
                            }
                        }
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(["✨","💪","📚","💧","🏃","🧘","🌱","🎯","🎨","🎵","🌅","🌙","🍎","💊","🧹","💰"], id: \.self) { e in
                                    Button { draft.emoji = e } label: {
                                        Text(e).font(.system(size: 22))
                                            .frame(width: 38, height: 38)
                                            .background(draft.emoji == e ? draft.color.swiftUIColor.opacity(0.3) : Color(.tertiarySystemGroupedBackground))
                                            .cornerRadius(8)
                                    }
                                }
                            }
                        }
                    } else {
                        // SF Symbol grid
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 6), spacing: 8) {
                            ForEach(HabitSymbols.all, id: \.self) { sym in
                                Button { draft.sfSymbolName = sym } label: {
                                    Image(systemName: sym)
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(draft.sfSymbolName == sym ? .white : draft.color.swiftUIColor)
                                        .frame(width: 40, height: 40)
                                        .background(draft.sfSymbolName == sym ? draft.color.swiftUIColor : Color(.tertiarySystemGroupedBackground))
                                        .cornerRadius(10)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("カテゴリ") {
                    Picker("カテゴリ", selection: $draft.category) {
                        ForEach(HabitCategory.allCases, id: \.self) { c in
                            Text("\(c.emoji) \(c.rawValue)").tag(c)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("時間帯") {
                    Picker("いつ行う?", selection: $draft.moment) {
                        ForEach(HabitMoment.allCases, id: \.self) { m in
                            Text("\(m.emoji) \(m.displayName)").tag(m)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("週の目標") {
                    Stepper(value: $draft.weeklyGoal, in: 0...7) {
                        HStack {
                            Text("週 \(draft.weeklyGoal == 0 ? "--" : "\(draft.weeklyGoal)") 回")
                            Spacer()
                            if draft.weeklyGoal > 0 {
                                Text("目標あり")
                                    .font(.caption)
                                    .foregroundColor(.turquoise)
                            } else {
                                Text("目標なし")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    Text("曜日指定とは別に、週あたりの完了回数目標を設定できます")
                        .font(.caption).foregroundColor(.secondary)
                }

                Section("カラー") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(HabitColor.allCases, id: \.self) { c in
                                Button { draft.color = c } label: {
                                    Circle()
                                        .fill(c.swiftUIColor)
                                        .frame(width: 34, height: 34)
                                        .overlay(
                                            Circle().stroke(Color.primary.opacity(draft.color == c ? 0.9 : 0), lineWidth: 2.5)
                                        )
                                        .overlay(
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 12, weight: .heavy))
                                                .foregroundColor(.white)
                                                .opacity(draft.color == c ? 1 : 0)
                                        )
                                }
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }

                scheduleSection

                Section("運動と連携") {
                    Picker("記録したら自動完了", selection: $draft.linkedWorkoutType) {
                        Text("なし").tag(Optional<WorkoutType>.none)
                        ForEach(WorkoutType.allCases, id: \.self) { t in
                            Label(t.displayName, systemImage: t.icon).tag(Optional<WorkoutType>.some(t))
                        }
                    }
                    if draft.linkedWorkoutType != nil {
                        Text("「運動」タブで該当種目を記録すると、この習慣も今日の達成になります。")
                            .font(.caption).foregroundColor(.secondary)
                    }
                }

                Section("リマインダー") {
                    Toggle("通知を有効にする", isOn: $draft.hasReminder)
                    if draft.hasReminder {
                        DatePicker("時刻", selection: $reminderTimeState, displayedComponents: .hourAndMinute)
                    }
                }

                Section("メモ・達成メッセージ") {
                    TextField("続けるコツや達成したときの自分への言葉", text: $draft.memo, axis: .vertical)
                        .lineLimit(3...6)
                }

                if isEdit {
                    Section {
                        Toggle("一時停止", isOn: $draft.isPaused)
                        if draft.isPaused {
                            Text("停止中は今日の習慣一覧に表示されず、通知も送られません。")
                                .font(.caption).foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle(isEdit ? "習慣を編集" : "新しい習慣")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("キャンセル") { onCancel() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEdit ? "保存" : "追加") {
                        draft.reminderTime = draft.hasReminder ? reminderTimeState : nil
                        onSave(draft)
                    }
                    .fontWeight(.bold)
                    .disabled(draft.name.trimmingCharacters(in: .whitespaces).isEmpty || !scheduleIsValid)
                }
            }
            .sheet(isPresented: $showEmojiPicker) {
                EmojiPickerView(selectedEmoji: $draft.emoji)
            }
            .onAppear(perform: loadInitial)
        }
    }

    private var scheduleIsValid: Bool {
        switch draft.scheduleType {
        case .weekly: return !draft.targetDays.isEmpty || !draft.additionalDates.isEmpty
        case .specificDates: return !draft.specificDates.isEmpty || !draft.additionalDates.isEmpty
        case .interval: return draft.intervalDays >= 1
        case .frequency: return draft.frequencyCount >= 1
        case .monthlyWeekday: return !draft.monthlyWeekdaySlots.isEmpty || !draft.additionalDates.isEmpty
        }
    }

    private func loadInitial() {
        if case let .edit(habit) = mode {
            draft.name = habit.name
            draft.iconType = habit.iconType
            draft.emoji = habit.emoji
            draft.sfSymbolName = habit.sfSymbolName
            draft.color = HabitColor(rawValue: habit.color) ?? .turquoise
            draft.category = habit.category
            draft.moment = habit.moment
            draft.weeklyGoal = habit.weeklyGoal
            draft.scheduleType = habit.scheduleType
            draft.targetDays = habit.targetDays
            draft.specificDates = habit.specificDates
            draft.intervalDays = habit.intervalDays
            draft.intervalAnchor = habit.intervalAnchor
            draft.frequencyCount = habit.frequencyCount
            draft.frequencyPeriod = habit.frequencyPeriod
            draft.monthlyWeekdaySlots = habit.monthlyWeekdaySlots
            draft.additionalDates = habit.additionalDates
            draft.excludedDates = habit.excludedDates
            draft.linkedWorkoutType = habit.linkedWorkoutType
            draft.hasReminder = habit.reminderTime != nil
            draft.memo = habit.memo ?? ""
            draft.isPaused = habit.isPaused
            if let t = habit.reminderTime { reminderTimeState = t }
        }
    }

    // MARK: - Schedule Section
    @ViewBuilder
    private var scheduleSection: some View {
        Section {
            // 大きめカードでタイプ選択
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(HabitScheduleType.allCases, id: \.self) { t in
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                draft.scheduleType = t
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 6) {
                                    Image(systemName: t.icon)
                                        .font(.system(size: 13, weight: .bold))
                                    Text(t.shortName)
                                        .font(.system(size: 13, weight: .bold))
                                }
                                Text(t.subtitle)
                                    .font(.system(size: 10))
                                    .foregroundColor(draft.scheduleType == t ? .white.opacity(0.85) : .secondary)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                            }
                            .frame(width: 120, alignment: .leading)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(draft.scheduleType == t
                                          ? draft.color.swiftUIColor
                                          : Color(.tertiarySystemGroupedBackground))
                            )
                            .foregroundColor(draft.scheduleType == t ? .white : .primary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))

            // タイプ別の詳細設定
            scheduleDetailView
        } header: {
            Text("実施スケジュール")
        } footer: {
            Text(draft.scheduleType.subtitle)
                .font(.caption2)
        }

        // 追加日付 / 除外日付 (どのタイプでも使える)
        Section {
            NavigationLink {
                SpecificDatesPicker(selectedDates: $draft.additionalDates, accent: draft.color.swiftUIColor)
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill").foregroundColor(.green)
                    Text("追加する日付")
                    Spacer()
                    Text(draft.additionalDates.isEmpty ? "なし" : "\(draft.additionalDates.count)日")
                        .font(.caption).foregroundColor(.secondary)
                }
            }
            NavigationLink {
                SpecificDatesPicker(selectedDates: $draft.excludedDates, accent: .red)
            } label: {
                HStack {
                    Image(systemName: "minus.circle.fill").foregroundColor(.red)
                    Text("除外する日付")
                    Spacer()
                    Text(draft.excludedDates.isEmpty ? "なし" : "\(draft.excludedDates.count)日")
                        .font(.caption).foregroundColor(.secondary)
                }
            }
        } header: {
            Text("例外")
        } footer: {
            Text("メイン設定に加えて個別の日を追加/除外できます")
                .font(.caption2)
        }
    }

    @ViewBuilder
    private var scheduleDetailView: some View {
        switch draft.scheduleType {
        case .weekly:
            HStack(spacing: 6) {
                ForEach(0..<7) { index in
                    Button {
                        if draft.targetDays.contains(index) { draft.targetDays.removeAll { $0 == index } }
                        else { draft.targetDays.append(index) }
                    } label: {
                        Text(weekDays[index])
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(draft.targetDays.contains(index) ? .white : .primary)
                            .frame(width: 38, height: 38)
                            .background(draft.targetDays.contains(index) ? draft.color.swiftUIColor : Color(.tertiarySystemGroupedBackground))
                            .cornerRadius(10)
                    }
                    .buttonStyle(.plain)
                }
            }
            HStack(spacing: 8) {
                Button("毎日") { draft.targetDays = [0,1,2,3,4,5,6] }.buttonStyle(.bordered)
                Button("平日") { draft.targetDays = [1,2,3,4,5] }.buttonStyle(.bordered)
                Button("週末") { draft.targetDays = [0,6] }.buttonStyle(.bordered)
                Button("クリア") { draft.targetDays = [] }.buttonStyle(.bordered).tint(.red)
            }
            .font(.caption)

        case .specificDates:
            NavigationLink {
                SpecificDatesPicker(selectedDates: $draft.specificDates, accent: draft.color.swiftUIColor)
            } label: {
                HStack {
                    Text("日付を選ぶ")
                    Spacer()
                    Text("\(draft.specificDates.count)日 選択中")
                        .font(.caption).foregroundColor(.secondary)
                }
            }

        case .interval:
            Stepper(value: $draft.intervalDays, in: 1...30) {
                HStack {
                    Text("間隔")
                    Spacer()
                    Text("\(draft.intervalDays)日ごと")
                        .font(.system(.body, design: .rounded))
                        .foregroundColor(draft.color.swiftUIColor)
                }
            }
            DatePicker("起点日", selection: $draft.intervalAnchor, displayedComponents: .date)

        case .frequency:
            Picker("期間", selection: $draft.frequencyPeriod) {
                ForEach(HabitFrequencyPeriod.allCases, id: \.self) { p in
                    Text(p.displayName).tag(p)
                }
            }
            .pickerStyle(.segmented)
            Stepper(value: $draft.frequencyCount, in: 1...(draft.frequencyPeriod == .week ? 7 : 31)) {
                HStack {
                    Text("\(draft.frequencyPeriod.displayName)に")
                    Spacer()
                    Text("\(draft.frequencyCount)回")
                        .font(.system(.body, design: .rounded))
                        .foregroundColor(draft.color.swiftUIColor)
                }
            }

        case .monthlyWeekday:
            MonthlyWeekdayGrid(slots: $draft.monthlyWeekdaySlots,
                               accent: draft.color.swiftUIColor,
                               weekDays: weekDays)
        }
    }

    private static func formatDate(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M/d"
        return f.string(from: d)
    }
}

// MARK: - Specific Dates Picker
struct SpecificDatesPicker: View {
    @Binding var selectedDates: [Date]
    let accent: Color
    @State private var displayMonth: Date = Calendar.current.startOfDay(for: Date())

    private var calendar: Calendar { Calendar.current }

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Button { shiftMonth(-1) } label: {
                    Image(systemName: "chevron.left").font(.title3.bold())
                }
                Spacer()
                Text(monthTitle)
                    .font(.system(size: 17, weight: .bold))
                Spacer()
                Button { shiftMonth(1) } label: {
                    Image(systemName: "chevron.right").font(.title3.bold())
                }
            }
            .padding(.horizontal, 20)

            HStack(spacing: 0) {
                ForEach(["日","月","火","水","木","金","土"], id: \.self) { d in
                    Text(d).font(.caption.bold()).foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 6) {
                ForEach(Array(monthDays.enumerated()), id: \.offset) { _, day in
                    if let day {
                        let isSelected = selectedDates.contains { calendar.isDate($0, inSameDayAs: day) }
                        Button {
                            if isSelected {
                                selectedDates.removeAll { calendar.isDate($0, inSameDayAs: day) }
                            } else {
                                selectedDates.append(calendar.startOfDay(for: day))
                            }
                        } label: {
                            Text("\(calendar.component(.day, from: day))")
                                .font(.system(size: 14, weight: isSelected ? .bold : .regular))
                                .foregroundColor(isSelected ? .white : .primary)
                                .frame(maxWidth: .infinity, minHeight: 38)
                                .background(isSelected ? accent : Color.clear)
                                .clipShape(Circle())
                        }
                    } else {
                        Color.clear.frame(height: 38)
                    }
                }
            }
            .padding(.horizontal, 8)

            if !selectedDates.isEmpty {
                HStack {
                    Text("\(selectedDates.count)日 選択中").font(.caption)
                    Spacer()
                    Button("クリア", role: .destructive) { selectedDates = [] }
                        .font(.caption)
                }
                .padding(.horizontal, 20)
            }
            Spacer()
        }
        .padding(.top, 16)
        .navigationTitle("実施日を選ぶ")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var monthTitle: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "yyyy年M月"
        return f.string(from: displayMonth)
    }

    private var monthDays: [Date?] {
        let comps = calendar.dateComponents([.year, .month], from: displayMonth)
        guard let firstDay = calendar.date(from: comps),
              let range = calendar.range(of: .day, in: .month, for: firstDay) else { return [] }
        let firstWeekday = calendar.component(.weekday, from: firstDay) - 1
        var result: [Date?] = Array(repeating: nil, count: firstWeekday)
        for day in range {
            if let d = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                result.append(d)
            }
        }
        return result
    }

    private func shiftMonth(_ delta: Int) {
        if let d = calendar.date(byAdding: .month, value: delta, to: displayMonth) {
            displayMonth = d
        }
    }
}

// MARK: - Monthly Weekday Grid (第N週×曜日)
struct MonthlyWeekdayGrid: View {
    @Binding var slots: [MonthlyWeekdaySlot]
    let accent: Color
    let weekDays: [String]

    private let weeks = [1, 2, 3, 4, 5]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header row: weekdays
            HStack(spacing: 4) {
                Text("")
                    .frame(width: 38)
                ForEach(0..<7) { i in
                    Text(weekDays[i])
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            ForEach(weeks, id: \.self) { w in
                HStack(spacing: 4) {
                    Text("第\(w)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.secondary)
                        .frame(width: 38, alignment: .leading)
                    ForEach(0..<7) { wd in
                        let isOn = slots.contains { $0.week == w && $0.weekday == wd }
                        Button {
                            toggle(week: w, weekday: wd)
                        } label: {
                            Text(isOn ? "✓" : "")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(isOn ? .white : .clear)
                                .frame(maxWidth: .infinity, minHeight: 32)
                                .background(isOn ? accent : Color(.tertiarySystemGroupedBackground))
                                .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            HStack {
                Button("毎週月") { fill(weekday: 1) }.buttonStyle(.bordered).font(.caption)
                Button("第2・4") { fillBiweekly() }.buttonStyle(.bordered).font(.caption)
                Button("クリア") { slots = [] }.buttonStyle(.bordered).tint(.red).font(.caption)
            }
            .padding(.top, 4)
        }
    }

    private func toggle(week: Int, weekday: Int) {
        if let idx = slots.firstIndex(where: { $0.week == week && $0.weekday == weekday }) {
            slots.remove(at: idx)
        } else {
            slots.append(MonthlyWeekdaySlot(week: week, weekday: weekday))
        }
    }

    private func fill(weekday: Int) {
        slots = weeks.map { MonthlyWeekdaySlot(week: $0, weekday: weekday) }
    }

    private func fillBiweekly() {
        // 第2・第4月曜をデフォルト
        slots = [MonthlyWeekdaySlot(week: 2, weekday: 1), MonthlyWeekdaySlot(week: 4, weekday: 1)]
    }
}

// MARK: - Stats (kept compact)
struct QuickStatsRow: View {
    let totalHabits: Int
    let currentStreak: Int
    let bestStreak: Int
    
    var body: some View {
        HStack(spacing: 12) {
            QuickStatCard(value: "\(totalHabits)", label: "習慣数", icon: "list.bullet.circle.fill", color: .blue)
            QuickStatCard(value: "\(currentStreak)", label: "連続", icon: "flame.circle.fill", color: .orange)
            QuickStatCard(value: "\(bestStreak)", label: "最高", icon: "trophy.circle.fill", color: .yellow)
        }
    }
}

struct QuickStatCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: color.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Habit Detail Sheet
struct HabitDetailSheet: View {
    let habit: Habit
    @Environment(\.dismiss) var dismiss
    
    private var last30DaysRecords: [HabitRecord] {
        let calendar = Calendar.current
        let thirtyDaysAgo = calendar.date(byAdding: .day, value: -30, to: Date())!
        return habit.records.filter { $0.date >= thirtyDaysAgo }.sorted { $0.date > $1.date }
    }
    
    private var completionRate30Days: Double {
        let targetDaysInRange = habit.targetDays.count * 4
        guard targetDaysInRange > 0 else { return 0 }
        let completedInRange = last30DaysRecords.filter { $0.completed }.count
        return Double(completedInRange) / Double(targetDaysInRange)
    }
    
    private var accentColor: Color { HabitColor(rawValue: habit.color)?.swiftUIColor ?? .turquoise }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // MARK: Hero card
                    VStack(spacing: 14) {
                        // Emoji background
                        ZStack {
                            Circle()
                                .fill(accentColor.opacity(0.18))
                                .frame(width: 110, height: 110)
                            HabitIconView(habit: habit, size: 60, tintColor: accentColor)
                        }
                        Text(habit.name).font(.system(size: 24, weight: .bold)).multilineTextAlignment(.center)
                        HStack(spacing: 10) {
                            heroStat(icon: "flame.fill", value: "\(habit.streak)", label: "連続", color: .orange)
                            Divider().frame(height: 32)
                            heroStat(icon: "trophy.fill", value: "\(habit.bestStreak)", label: "最長", color: .yellow)
                            Divider().frame(height: 32)
                            heroStat(icon: "checkmark.circle.fill",
                                     value: "\(habit.records.filter(\.completed).count)",
                                     label: "累計", color: accentColor)
                        }
                        // Moment and category chips
                        HStack(spacing: 8) {
                            Label(habit.moment.displayName, systemImage: habit.moment.icon)
                                .font(.system(size: 11, weight: .semibold))
                                .padding(.horizontal, 9).padding(.vertical, 4)
                                .background(habit.moment.color.opacity(0.18))
                                .foregroundColor(habit.moment.color)
                                .clipShape(Capsule())
                            Label("\(habit.category.emoji) \(habit.category.rawValue)", systemImage: "")
                                .font(.system(size: 11, weight: .semibold))
                                .padding(.horizontal, 9).padding(.vertical, 4)
                                .background(habit.category.color.opacity(0.15))
                                .foregroundColor(habit.category.color)
                                .clipShape(Capsule())
                            if habit.weeklyGoal > 0 {
                                Label("週 \(habit.thisWeekCompletionCount)/\(habit.weeklyGoal)", systemImage: "target")
                                    .font(.system(size: 11, weight: .semibold))
                                    .padding(.horizontal, 9).padding(.vertical, 4)
                                    .background(Color.turquoise.opacity(0.15))
                                    .foregroundColor(.turquoise)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.top, 16)
                    .padding(.horizontal, 16)

                    // MARK: 30-day rate + Heatmap
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("過去30日達成率").font(.system(size: 15, weight: .bold))
                            Spacer()
                            Text("\(Int(completionRate30Days * 100))%")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(accentColor)
                        }
                        HStack(spacing: 16) {
                            ZStack {
                                AnimatedProgressRing(progress: completionRate30Days, lineWidth: 8, color: accentColor)
                                    .frame(width: 72, height: 72)
                                VStack(spacing: 0) {
                                    Text("\(last30DaysRecords.filter(\.completed).count)")
                                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                                    Text("日")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundColor(.secondary)
                                }
                            }
                            VStack(alignment: .leading, spacing: 6) {
                                Text("達成 \(last30DaysRecords.filter(\.completed).count) 日 / 記録 \(last30DaysRecords.count) 日")
                                    .font(.caption).foregroundColor(.secondary)
                                Text("週 \(habit.thisWeekCompletionCount) 回 完了")
                                    .font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                        }
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemGroupedBackground)))
                    .padding(.horizontal, 16)

                    // MARK: Heatmap
                    heatmapCard
                        .padding(.horizontal, 16)

                    // MARK: Milestones progress
                    milestoneProgressCard
                        .padding(.horizontal, 16)

                    // MARK: Weekly schedule
                    VStack(alignment: .leading, spacing: 10) {
                        Text("実施予定の曜日").font(.system(size: 15, weight: .bold))
                        HStack(spacing: 6) {
                            ForEach(0..<7) { day in
                                let weekDays = ["日", "月", "火", "水", "木", "金", "土"]
                                Text(weekDays[day])
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(habit.targetDays.contains(day) ? .white : .secondary)
                                    .frame(width: 34, height: 34)
                                    .background(habit.targetDays.contains(day) ? accentColor : Color(.tertiarySystemGroupedBackground))
                                    .cornerRadius(8)
                            }
                        }
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemGroupedBackground)))
                    .padding(.horizontal, 16)

                    // MARK: Memo/Achievement message
                    if let memo = habit.memo, !memo.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("メモ・達成メッセージ").font(.system(size: 15, weight: .bold))
                            Text(memo)
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemGroupedBackground)))
                        .padding(.horizontal, 16)
                    }

                    Spacer(minLength: 40)
                }
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("習慣詳細")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("閉じる") { dismiss() } }
            }
        }
    }

    private func heroStat(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 11))
                Text(value).font(.system(size: 18, weight: .heavy, design: .rounded))
            }
            .foregroundColor(color)
            Text(label).font(.system(size: 10)).foregroundColor(.secondary)
        }
        .frame(minWidth: 52)
    }

    // MARK: - Heatmap (12 weeks)
    private var heatmapCard: some View {
        let cells = habit.heatmapCells(weeks: 12)
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let weeks = 12
        let start = cal.date(byAdding: .day, value: -(weeks * 7 - 1), to: today)!
        let weekDayLabels = ["日","月","火","水","木","金","土"]

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("過去\(weeks)週のヒートマップ").font(.system(size: 15, weight: .bold))
                Spacer()
            }
            HStack(alignment: .top, spacing: 4) {
                VStack(spacing: 4) {
                    ForEach(0..<7) { i in
                        Text(weekDayLabels[i])
                            .font(.system(size: 8))
                            .foregroundColor(.secondary)
                            .frame(width: 12, height: 12)
                    }
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        ForEach(0..<weeks, id: \.self) { w in
                            VStack(spacing: 4) {
                                ForEach(0..<7, id: \.self) { d in
                                    let idx = w * 7 + d
                                    let day = cal.date(byAdding: .day, value: idx, to: start)!
                                    heatCell(cells[day] ?? .notTarget)
                                }
                            }
                        }
                    }
                }
            }
            // Legend
            HStack(spacing: 10) {
                legendDot(color: accentColor, label: "達成")
                legendDot(color: Color(.systemGray4), label: "未達成")
                legendDot(color: .orange, label: "セーフデイ")
                legendDot(color: Color(.systemGray5).opacity(0.5), label: "対象外")
            }
            .font(.system(size: 9))
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemGroupedBackground)))
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 3) {
            RoundedRectangle(cornerRadius: 2).fill(color).frame(width: 9, height: 9)
            Text(label).foregroundColor(.secondary)
        }
    }

    private func heatCell(_ value: Habit.HeatCell) -> some View {
        let color: Color = {
            switch value {
            case .notTarget: return Color(.systemGray5).opacity(0.5)
            case .notCompleted: return Color(.systemGray4)
            case .completed: return accentColor
            case .safeDay: return .orange
            }
        }()
        return RoundedRectangle(cornerRadius: 3)
            .fill(color)
            .frame(width: 12, height: 12)
    }

    @ViewBuilder
    private func milestoneChip(m: Int, current: Int) -> some View {
        let reached = current >= m
        if reached {
            Text("\(m)日")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 7).padding(.vertical, 3)
                .background(
                    Capsule()
                        .fill(LinearGradient(colors: [.orange, .pink], startPoint: .leading, endPoint: .trailing))
                )
        } else {
            Text("\(m)日")
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.secondary)
                .padding(.horizontal, 7).padding(.vertical, 3)
                .background(
                    Capsule()
                        .fill(Color(.tertiarySystemGroupedBackground))
                )
        }
    }

    // MARK: - Milestone progress
    private var milestoneProgressCard: some View {
        let current = habit.streak
        let nextMilestone = Habit.milestones.first(where: { $0 > current }) ?? Habit.milestones.last!
        let prevMilestone = Habit.milestones.last(where: { $0 <= current }) ?? 0
        let progress: Double = nextMilestone > prevMilestone
            ? Double(current - prevMilestone) / Double(nextMilestone - prevMilestone)
            : 1.0

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("次のマイルストーン").font(.system(size: 15, weight: .bold))
                Spacer()
                Text("\(current) → \(nextMilestone)日")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(.orange)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(.systemGray5)).frame(height: 8)
                    Capsule()
                        .fill(LinearGradient(colors: [.orange, .pink],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(0, geo.size.width * progress), height: 8)
                        .animation(.spring(response: 0.5), value: progress)
                }
            }
            .frame(height: 8)
            HStack(spacing: 6) {
                ForEach(Array(Habit.milestones), id: \.self) { m in
                    milestoneChip(m: m, current: current)
                }
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemGroupedBackground)))
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "M/d (E)"
        return formatter.string(from: date)
    }
}

// MARK: - Weekly Habit Chart
struct WeeklyHabitChart: View {
    let habits: [Habit]
    
    private var chartData: [HabitChartPoint] {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "E"
        return (-6...0).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: Date())!
            let dayHabits = habits.filter { $0.isTargetDay(on: date) && !$0.isPaused }
            let completed = dayHabits.filter { habit in
                habit.records.contains { record in calendar.isDate(record.date, inSameDayAs: date) && record.completed }
            }.count
            let total = max(dayHabits.count, 1)
            return HabitChartPoint(day: formatter.string(from: date), completed: completed, total: dayHabits.count, rate: Double(completed) / Double(total))
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("週間サマリー").font(.system(size: 15, weight: .bold))
                Spacer()
                let avg = chartData.map(\.rate).reduce(0, +) / Double(chartData.count)
                Text("平均 \(Int(avg * 100))%").font(.caption.bold()).foregroundColor(.turquoise)
            }
            Chart(chartData, id: \.day) { point in
                BarMark(x: .value("曜日", point.day), y: .value("達成率", point.rate))
                    .foregroundStyle(point.rate >= 1.0
                        ? LinearGradient(colors: [.progressGreen, .green.opacity(0.7)], startPoint: .bottom, endPoint: .top)
                        : LinearGradient(colors: [.turquoise, .turquoise.opacity(0.6)], startPoint: .bottom, endPoint: .top))
                    .cornerRadius(6)
            }
            .frame(height: 100)
            .chartYScale(domain: 0...1.15)
            .chartYAxis {
                AxisMarks(values: [0, 0.5, 1.0]) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                    AxisValueLabel {
                        if let v = value.as(Double.self) { Text("\(Int(v * 100))%").font(.caption2).foregroundColor(.secondary) }
                    }
                }
            }
            .chartXAxis { AxisMarks { _ in AxisValueLabel().font(.caption2) } }
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(14)
    }
}

struct HabitChartPoint {
    let day: String
    let completed: Int
    let total: Int
    let rate: Double
}
