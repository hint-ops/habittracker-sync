import SwiftUI
import SwiftData

struct WorkoutView: View {
    @StateObject private var viewModel = WorkoutViewModel()
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var showLibrary = false
    @State private var showMusic = false
    @State private var showTimer = false
    @State private var showProfile = false
    @State private var showPlanBuilder = false
    @State private var showRunTracker = false
    @State private var showRunHistory = false
    @State private var showSkillTree = false
    @State private var showToolsMenu = false
    @State private var showQuickStretch = false
    @State private var showRunningRoadmap = false
    @State private var guidedPlan: WorkoutPlan? = nil

    private var navTitle: String {
        switch viewModel.selectedTab {
        case 0: return "トレーニング"
        case 1: return "プラン"
        case 2: return "履歴"
        default: return ""
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Date selector
                DateSelectorView(selectedDate: $viewModel.selectedDate)
                    .padding(.horizontal)
                    .padding(.top, 10)

                // Quick actions — 4 main buttons in a 2x2 grid for quick access
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                    actionButton("ランニング", icon: "figure.run", color: .pink) { showRunTracker = true }
                    actionButton("クイックストレッチ", icon: "figure.yoga", color: .mint) { showQuickStretch = true }
                    actionButton("スキルツリー", icon: "brain.head.profile", color: .indigo) { showSkillTree = true }
                    actionButton("ツール ▾", icon: "slider.horizontal.3", color: .orange) { showToolsMenu = true }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

                // Tab selector
                Picker("", selection: $viewModel.selectedTab) {
                    Text("トレーニング").tag(0)
                    Text("プラン").tag(1)
                    Text("履歴").tag(2)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                .padding(.bottom, 10)

                Group {
                    switch viewModel.selectedTab {
                    case 0:
                        WorkoutTabView(viewModel: viewModel, onStartPlan: { plan in
                            guidedPlan = plan
                        })
                    case 1:
                        WorkoutPlansTabView(viewModel: viewModel, onStartPlan: { plan in
                            guidedPlan = plan
                        })
                    case 2:
                        WorkoutHistoryTabView(viewModel: viewModel)
                    default: EmptyView()
                    }
                }
            }
            .background(Color(.systemBackground))
            .navigationTitle(navTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .onAppear { viewModel.setup(context: modelContext) }
            .sheet(isPresented: $showLibrary) {
                ExerciseLibraryView(viewModel: viewModel)
            }
            .sheet(isPresented: $showMusic) { WorkoutMusicView() }
            .sheet(isPresented: $showTimer) { RestTimerView(defaultSeconds: 60) }
            .sheet(isPresented: $showProfile) { FitnessProfileView() }
            .sheet(isPresented: $showPlanBuilder) {
                WorkoutPlanBuilderView(viewModel: viewModel)
            }
            .sheet(isPresented: $showRunHistory) {
                RunHistoryView()
            }
            .sheet(isPresented: $showSkillTree) {
                SkillTreeView()
            }
            .sheet(isPresented: $showQuickStretch) {
                QuickStretchView(viewModel: viewModel)
            }
            .sheet(isPresented: $showRunningRoadmap) {
                RunningRoadmapView()
            }
            .sheet(isPresented: $showToolsMenu) {
                ToolsMenuSheet(
                    onLibrary: { showLibrary = true },
                    onMusic: { showMusic = true },
                    onTimer: { showTimer = true },
                    onProfile: { showProfile = true },
                    onPlanBuilder: { showPlanBuilder = true },
                    onRunHistory: { showRunHistory = true },
                    onRunningRoadmap: { showRunningRoadmap = true }
                )
            }
            .fullScreenCover(isPresented: $showRunTracker) {
                RunTrackerView()
            }
            .fullScreenCover(item: $guidedPlan) { plan in
                GuidedWorkoutSessionView(plan: plan, viewModel: viewModel)
            }
        }
    }

    private func actionButton(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 13, weight: .semibold))
                Text(title).font(.system(size: 13, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                LinearGradient(colors: [color, color.opacity(0.8)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Tools Menu Sheet
struct ToolsMenuSheet: View {
    @Environment(\.dismiss) private var dismiss
    var onLibrary: () -> Void
    var onMusic: () -> Void
    var onTimer: () -> Void
    var onProfile: () -> Void
    var onPlanBuilder: () -> Void
    var onRunHistory: () -> Void
    var onRunningRoadmap: () -> Void = {}

    var body: some View {
        NavigationStack {
            List {
                Section("運動") {
                    menuRow("ランニング履歴", icon: "map.fill", color: .green) {
                        dismiss(); onRunHistory()
                    }
                    menuRow("プラン作成", icon: "wand.and.stars", color: .orange) {
                        dismiss(); onPlanBuilder()
                    }
                    menuRow("エクササイズ図鑑", icon: "books.vertical.fill", color: .purple) {
                        dismiss(); onLibrary()
                    }
                    menuRow("30分8800m ロードマップ", icon: "flag.checkered.circle", color: .pink) {
                        dismiss(); onRunningRoadmap()
                    }
                }
                Section("ツール") {
                    menuRow("レストタイマー", icon: "timer", color: .turquoise) {
                        dismiss(); onTimer()
                    }
                    menuRow("ワークアウト音楽", icon: "music.note", color: .red) {
                        dismiss(); onMusic()
                    }
                }
                Section("自分") {
                    menuRow("フィットネスプロフィール", icon: "person.crop.circle.fill", color: .blue) {
                        dismiss(); onProfile()
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("ツール")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }

    private func menuRow(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(color)
                    .frame(width: 28, height: 28)
                    .background(color.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                Text(title)
                    .foregroundColor(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct WorkoutTabView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    var onStartPlan: (WorkoutPlan) -> Void = { _ in }
    @State private var showRunTracker = false
    @State private var showRunHistory = false
    @State private var showSkillTree = false

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                // Integrated dashboard — weekly summary + AI suggestion + trend + skill spotlight
                FitnessDashboard(
                    onOpenRun: { showRunTracker = true },
                    onOpenSkillTree: { showSkillTree = true },
                    onOpenRunHistory: { showRunHistory = true }
                )
                .padding(.horizontal, 16)

                // Active plan card (作成したプランがここに表示される)
                if let plan = viewModel.activeWorkoutPlan {
                    ActiveTodayPlanCard(plan: plan, viewModel: viewModel, onStart: onStartPlan)
                        .padding(.horizontal, 16)
                } else {
                    NoPlanPromptCard(viewModel: viewModel)
                        .padding(.horizontal, 16)
                }

                // Running training plan card
                RunningPlanCard()
                    .padding(.horizontal, 16)

                // Today's workouts
                if !viewModel.todayWorkouts.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("今日の記録")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("\(viewModel.todayWorkouts.count)件")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        VStack(spacing: 8) {
                            ForEach(viewModel.todayWorkouts) { workout in
                                WorkoutRowView(workout: workout)
                                    .padding(12)
                                    .background(Color(.secondarySystemGroupedBackground))
                                    .cornerRadius(12)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            if let idx = viewModel.todayWorkouts.firstIndex(where: { $0.id == workout.id }) {
                                                viewModel.deleteWorkout(at: IndexSet(integer: idx))
                                            }
                                        } label: { Label("削除", systemImage: "trash") }
                                    }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }

                Spacer(minLength: 80)
            }
            .padding(.top, 4)
        }
        .safeAreaInset(edge: .bottom) {
            // Add button
            Button(action: { viewModel.showAddWorkoutSheet = true }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("トレーニングを記録")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(colors: [.turquoise, Color(red: 0.2, green: 0.6, blue: 0.8)],
                                   startPoint: .leading, endPoint: .trailing)
                )
                .cornerRadius(14)
                .shadow(color: .turquoise.opacity(0.3), radius: 10, y: 4)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
        }
        .sheet(isPresented: $viewModel.showAddWorkoutSheet) {
            AddWorkoutSheet(viewModel: viewModel)
        }
        .sheet(isPresented: $showRunHistory) {
            RunHistoryView()
        }
        .sheet(isPresented: $showSkillTree) {
            SkillTreeView()
        }
        .fullScreenCover(isPresented: $showRunTracker) {
            RunTrackerView()
        }
    }
}

// MARK: - Active Plan Card (今日のプラン)
struct ActiveTodayPlanCard: View {
    let plan: WorkoutPlan
    @ObservedObject var viewModel: WorkoutViewModel
    var onStart: (WorkoutPlan) -> Void = { _ in }
    @State private var showDetail = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "star.circle.fill")
                    .foregroundColor(.yellow)
                Text("今日のプラン")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.secondary)
                Spacer()
                Menu {
                    ForEach(viewModel.workoutPlans) { p in
                        Button {
                            viewModel.activateWorkoutPlan(p)
                        } label: {
                            Label(p.name, systemImage: p.id == plan.id ? "checkmark" : "")
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text("切替")
                        Image(systemName: "chevron.up.chevron.down")
                    }
                    .font(.caption)
                    .foregroundColor(.turquoise)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(plan.name)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                if !plan.description.isEmpty {
                    Text(plan.description)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }

            HStack(spacing: 14) {
                planStat(icon: "list.bullet", text: "\(plan.exercises.count)種目")
                planStat(icon: "speedometer", text: plan.difficulty.displayName)
                planStat(icon: "target", text: plan.goal.displayName)
            }

            HStack(spacing: 8) {
                Button {
                    onStart(plan)
                } label: {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("プラン開始")
                    }
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(colors: [.green, Color(red: 0.1, green: 0.6, blue: 0.3)],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(10)
                }
                Button {
                    showDetail = true
                } label: {
                    HStack {
                        Image(systemName: "list.bullet.rectangle")
                        Text("詳細")
                    }
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.turquoise)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.turquoise.opacity(0.12))
                    .cornerRadius(10)
                }
            }
        }
        .padding(16)
        .background(
            LinearGradient(colors: [Color(.secondarySystemGroupedBackground),
                                    Color.turquoise.opacity(0.08)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.turquoise.opacity(0.25), lineWidth: 1)
        )
        .sheet(isPresented: $showDetail) {
            PlanDetailSheet(plan: plan, viewModel: viewModel, onStart: onStart)
        }
    }

    private func planStat(icon: String, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 10))
            Text(text).font(.system(size: 11, weight: .semibold))
        }
        .foregroundColor(.secondary)
    }
}

// MARK: - No Plan Prompt
struct NoPlanPromptCard: View {
    @ObservedObject var viewModel: WorkoutViewModel
    @State private var showBuilder = false

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "wand.and.stars")
                .font(.system(size: 32))
                .foregroundColor(.orange)
            Text("トレーニングプランを作成しよう")
                .font(.system(size: 15, weight: .bold))
            Text("エクササイズ図鑑から選んで、自分専用のプランを組み立てられます")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button {
                showBuilder = true
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("プランを作成")
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(
                    LinearGradient(colors: [.orange, .pink],
                                   startPoint: .leading, endPoint: .trailing)
                )
                .cornerRadius(20)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .sheet(isPresented: $showBuilder) {
            WorkoutPlanBuilderView(viewModel: viewModel)
        }
    }
}

// MARK: - Plan Detail Sheet
struct PlanDetailSheet: View {
    let plan: WorkoutPlan
    @ObservedObject var viewModel: WorkoutViewModel
    var onStart: (WorkoutPlan) -> Void = { _ in }
    @Environment(\.dismiss) private var dismiss
    @State private var showEdit = false

    private var estimatedMinutes: Int {
        plan.exercises.reduce(0) { sum, ex in
            let setTime = ex.duration ?? (ex.reps * 3)
            return sum + (setTime * ex.sets / 60) + (ex.sets * 60)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // MARK: - Hero Header with Gradient
                        heroHeader

                        // MARK: - Quick Stats
                        statsRow
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)

                        // MARK: - Schedule Tags
                        if !plan.schedule.isEmpty {
                            scheduleSection
                                .padding(.horizontal, 20)
                                .padding(.bottom, 16)
                        }

                        // MARK: - Description Card
                        if !plan.description.isEmpty {
                            descriptionCard
                                .padding(.horizontal, 20)
                                .padding(.bottom, 16)
                        }

                        // MARK: - Exercise List
                        exerciseSection
                            .padding(.horizontal, 20)

                        Spacer(minLength: 100)
                    }
                }

                // MARK: - Bottom Action Bar
                bottomActionBar
            }
            .navigationTitle(plan.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button { showEdit = true } label: {
                        Label("編集", systemImage: "pencil")
                    }
                }
            }
            .sheet(isPresented: $showEdit) {
                WorkoutPlanBuilderView(viewModel: viewModel, editing: plan)
            }
        }
    }

    // MARK: - Hero Header
    private var heroHeader: some View {
        VStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.turquoise, .green],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 90, height: 90)
                    .shadow(color: .turquoise.opacity(0.4), radius: 20, x: 0, y: 10)

                Image(systemName: "figure.run")
                    .font(.system(size: 40))
                    .foregroundColor(.white)
            }
            .padding(.top, 20)

            // Title
            Text(plan.name)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)

            // Difficulty Badge
            HStack(spacing: 8) {
                difficultyBadge
                goalBadge
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 24)
        .background(
            LinearGradient(
                colors: [
                    Color.turquoise.opacity(0.15),
                    Color.green.opacity(0.05),
                    Color(.systemGroupedBackground)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }

    private var difficultyBadge: some View {
        let colors: [Color] = {
            switch plan.difficulty {
            case .beginner: return [.green, .mint]
            case .intermediate: return [.orange, .yellow]
            case .advanced: return [.red, .orange]
            }
        }()

        return HStack(spacing: 4) {
            Image(systemName: "speedometer")
                .font(.caption)
            Text(plan.difficulty.displayName)
                .font(.system(size: 12, weight: .semibold))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
        )
        .shadow(color: colors[0].opacity(0.3), radius: 8, x: 0, y: 4)
    }

    private var goalBadge: some View {
        let color: Color = {
            switch plan.goal {
            case .strength: return .purple
            case .muscleGain: return .pink
            case .endurance: return .blue
            case .fatLoss: return .orange
            case .general: return .green
            }
        }()

        return HStack(spacing: 4) {
            Image(systemName: "target")
                .font(.caption)
            Text(plan.goal.displayName)
                .font(.system(size: 12, weight: .semibold))
        }
        .foregroundColor(color)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(color.opacity(0.15))
        )
        .overlay(
            Capsule()
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }

    // MARK: - Stats Row
    private var statsRow: some View {
        HStack(spacing: 12) {
            StatPill(
                icon: "list.bullet",
                value: "\(plan.exercises.count)",
                label: "種目",
                color: .turquoise
            )

            StatPill(
                icon: "clock.fill",
                value: "\(estimatedMinutes)",
                label: "分",
                color: .orange
            )

            StatPill(
                icon: "flame.fill",
                value: "~\(estimatedMinutes * 8)",
                label: "kcal",
                color: .red
            )
        }
    }

    // MARK: - Schedule Section
    private var scheduleSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("スケジュール", systemImage: "calendar")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.secondary)

            FlowLayout(spacing: 8) {
                ForEach(plan.schedule, id: \.self) { day in
                    Text(day.shortName)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.turquoise)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(Color.turquoise.opacity(0.12))
                        )
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    // MARK: - Description Card
    private var descriptionCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "quote.opening")
                .font(.title2)
                .foregroundColor(.turquoise.opacity(0.6))

            Text(plan.description)
                .font(.system(size: 15))
                .foregroundColor(.primary)
                .lineSpacing(4)

            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.turquoise.opacity(0.1), lineWidth: 1)
                )
        )
    }

    // MARK: - Exercise Section
    private var exerciseSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("エクササイズ", systemImage: "dumbbell.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.secondary)

                Spacer()

                Text("\(plan.exercises.count)種目")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color(.tertiarySystemGroupedBackground))
                    )
            }
            .padding(.horizontal, 4)

            VStack(spacing: 10) {
                ForEach(Array(plan.exercises.enumerated()), id: \.offset) { idx, ex in
                    ExerciseCard(index: idx, exercise: ex)
                }
            }
        }
    }

    // MARK: - Bottom Action Bar
    private var bottomActionBar: some View {
        VStack(spacing: 0) {
            Divider()

            HStack(spacing: 12) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.secondary)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(Color(.secondarySystemGroupedBackground))
                        )
                }

                Button {
                    let p = plan
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        onStart(p)
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 16, weight: .bold))
                        Text("プラン開始")
                            .font(.system(size: 17, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(
                        LinearGradient(
                            colors: [.green, Color(red: 0.1, green: 0.7, blue: 0.3)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(Capsule())
                    .shadow(color: .green.opacity(0.4), radius: 12, x: 0, y: 6)
                }

                Button { showEdit = true } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.turquoise)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(Color.turquoise.opacity(0.12))
                        )
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(.ultraThinMaterial)
        }
        .frame(maxHeight: .infinity, alignment: .bottom)
    }
}

// MARK: - Stat Pill
struct StatPill: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: color.opacity(0.15), radius: 8, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(color.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

// MARK: - Exercise Card
struct ExerciseCard: View {
    let index: Int
    let exercise: WorkoutExercise

    var body: some View {
        HStack(spacing: 14) {
            // Number with gradient
            Text("\(index + 1)")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [exercise.category.color, exercise.category.color.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: exercise.category.color.opacity(0.3), radius: 6, x: 0, y: 3)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(exercise.name)
                    .font(.system(size: 16, weight: .semibold))

                HStack(spacing: 12) {
                    Label("\(exercise.sets)セット", systemImage: "number")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if let duration = exercise.duration, duration > 0 {
                        Label("\(duration)秒", systemImage: "clock")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } else {
                        Label("\(exercise.reps)レップ", systemImage: "repeat")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.gray.opacity(0.5))
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 3)
        )
    }
}

struct MealTabView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            // Nutrition summary
            VStack(spacing: 12) {
                HStack {
                    Text("今日の栄養素")
                        .font(.headline)
                    Spacer()
                }
                
                HStack(spacing: 16) {
                    NutrientBadge(
                        name: "カロリー",
                        value: viewModel.todayTotalCalories,
                        unit: "kcal",
                        color: .orange
                    )
                    
                    NutrientBadge(
                        name: "タンパク質",
                        value: viewModel.todayTotalProtein,
                        unit: "g",
                        color: .blue
                    )
                    
                    NutrientBadge(
                        name: "炭水化物",
                        value: viewModel.todayTotalCarbs,
                        unit: "g",
                        color: .green
                    )
                    
                    NutrientBadge(
                        name: "脂質",
                        value: viewModel.todayTotalFat,
                        unit: "g",
                        color: .yellow
                    )
                }
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
            .padding(.horizontal, 16)
            .padding(.top, 10)
            
            // Meals list
            List {
                ForEach(viewModel.todayMeals) { meal in
                    MealRowView(meal: meal)
                }
                .onDelete { viewModel.deleteMeal(at: $0) }
            }
            .listStyle(PlainListStyle())
            
            // Add button
            Button(action: { viewModel.showAddMealSheet = true }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("食事を記録")
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.progressGreen)
                .cornerRadius(12)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .sheet(isPresented: $viewModel.showAddMealSheet) {
            AddMealSheet(viewModel: viewModel)
        }
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
            }
            
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.primary)
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

struct NutrientBadge: View {
    let name: String
    let value: Int
    let unit: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(name)
                .font(.caption2)
                .foregroundColor(.secondary)
            Text("\(value)")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(color)
            Text(unit)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.15))
        .cornerRadius(8)
    }
}

struct WorkoutRowView: View {
    let workout: WorkoutRecord
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: workout.type.icon)
                .font(.system(size: 24))
                .foregroundColor(.turquoise)
                .frame(width: 50, height: 50)
                .background(Color.turquoise.opacity(0.1))
                .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(workout.type.displayName)
                    .font(.system(size: 16, weight: .semibold))
                
                HStack(spacing: 12) {
                    Label("\(workout.duration)分", systemImage: "clock")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if let calories = workout.calories {
                        Label("\(calories)kcal", systemImage: "flame")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                if !workout.notes.isEmpty {
                    Text(workout.notes)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            Text(workout.intensity.displayName)
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(workout.intensity.color)
                .cornerRadius(6)
        }
        .padding(.vertical, 8)
    }
}

struct MealRowView: View {
    let meal: MealRecord
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: meal.type.icon)
                .font(.system(size: 20))
                .foregroundColor(.progressGreen)
                .frame(width: 44, height: 44)
                .background(Color.progressGreen.opacity(0.1))
                .cornerRadius(10)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(meal.type.displayName)
                    .font(.system(size: 16, weight: .semibold))
                
                if !meal.foods.isEmpty {
                    Text(meal.foods.joined(separator: ", "))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                if let calories = meal.calories {
                    Text("\(calories) kcal")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
            
            Spacer()
            
            if meal.protein != nil || meal.carbs != nil || meal.fat != nil {
                VStack(alignment: .trailing, spacing: 2) {
                    if let protein = meal.protein {
                        Text("P:\(protein)g")
                            .font(.caption2)
                            .foregroundColor(.blue)
                    }
                    if let carbs = meal.carbs {
                        Text("C:\(carbs)g")
                            .font(.caption2)
                            .foregroundColor(.green)
                    }
                    if let fat = meal.fat {
                        Text("F:\(fat)g")
                            .font(.caption2)
                            .foregroundColor(.yellow)
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
}

struct AddWorkoutSheet: View {
    @ObservedObject var viewModel: WorkoutViewModel
    @Query private var habits: [Habit]

    /// 今選んでいるworkoutTypeに連携している習慣
    private var linkedHabits: [Habit] {
        habits.filter { $0.linkedWorkoutType == viewModel.workoutType && !$0.isPaused }
    }

    /// 強度 × 時間 からおおよその消費カロリー推定 (簡易MET)
    private var estimatedCalories: Int {
        let met: Double
        switch viewModel.workoutIntensity {
        case .light: met = 3.0
        case .moderate: met = 5.5
        case .intense: met = 8.0
        }
        // 体重 60kg を仮定: kcal ≈ MET × 体重 × 時間(h)
        let minutes = Double(viewModel.workoutDuration)
        return Int(met * 60 * (minutes / 60.0))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("種類") {
                    // タイプを大きめのチップで選択
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(WorkoutType.allCases, id: \.self) { type in
                                Button {
                                    viewModel.workoutType = type
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: type.icon).font(.system(size: 12, weight: .bold))
                                        Text(type.displayName).font(.system(size: 13, weight: .semibold))
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .foregroundColor(viewModel.workoutType == type ? .white : .primary)
                                    .background(viewModel.workoutType == type ? Color.turquoise : Color(.tertiarySystemGroupedBackground))
                                    .cornerRadius(20)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                }

                Section("時間・強度") {
                    Stepper("時間: \(viewModel.workoutDuration)分",
                            value: $viewModel.workoutDuration, in: 5...300, step: 5)
                    Picker("強度", selection: $viewModel.workoutIntensity) {
                        ForEach(WorkoutIntensity.allCases, id: \.self) { intensity in
                            Text(intensity.displayName).tag(intensity)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    HStack {
                        Image(systemName: "flame.fill").foregroundColor(.orange)
                        Text("推定 \(estimatedCalories) kcal")
                            .font(.system(.body, design: .rounded))
                        Spacer()
                        Button("適用") {
                            viewModel.workoutCalories = String(estimatedCalories)
                        }
                        .font(.caption)
                        .buttonStyle(.bordered)
                    }
                }

                Section("詳細（オプション）") {
                    TextField("消費カロリー (kcal)", text: $viewModel.workoutCalories)
                        .keyboardType(.numberPad)
                    ZStack(alignment: .topLeading) {
                        if viewModel.workoutNotes.isEmpty {
                            Text("メモ").foregroundColor(.secondary).padding(.top, 8).padding(.leading, 4)
                        }
                        TextEditor(text: $viewModel.workoutNotes).frame(minHeight: 60)
                    }
                }

                if !linkedHabits.isEmpty {
                    Section {
                        ForEach(linkedHabits) { habit in
                            HStack(spacing: 10) {
                                if habit.iconType == .sfSymbol {
                                    Image(systemName: habit.sfSymbolName)
                                        .foregroundColor(HabitColor(rawValue: habit.color)?.swiftUIColor ?? .turquoise)
                                } else {
                                    Text(habit.emoji)
                                }
                                Text(habit.name)
                                Spacer()
                                Image(systemName: habit.isCompletedToday() ? "checkmark.circle.fill" : "circle.dashed")
                                    .foregroundColor(habit.isCompletedToday() ? .green : .secondary)
                            }
                            .font(.system(size: 14))
                        }
                    } header: {
                        Label("記録で自動完了する習慣", systemImage: "link")
                    } footer: {
                        Text("保存すると未達成の連携習慣が自動で完了になります")
                            .font(.caption2)
                    }
                }
            }
            .navigationTitle("トレーニング記録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { viewModel.showAddWorkoutSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { viewModel.addWorkout() }.fontWeight(.bold)
                }
            }
        }
    }
}

struct AddMealSheet: View {
    @ObservedObject var viewModel: WorkoutViewModel
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("食事情報")) {
                    Picker("食事タイプ", selection: $viewModel.mealType) {
                        ForEach(MealType.allCases, id: \.self) { type in
                            Label(type.displayName, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                    
                    TextField("食べ物（カンマ区切り）", text: $viewModel.mealFoods)
                }
                
                Section(header: Text("栄養素（オプション）")) {
                    TextField("カロリー", text: $viewModel.mealCalories)
                        .keyboardType(.numberPad)
                    TextField("タンパク質(g)", text: $viewModel.mealProtein)
                        .keyboardType(.numberPad)
                    TextField("炭水化物(g)", text: $viewModel.mealCarbs)
                        .keyboardType(.numberPad)
                    TextField("脂質(g)", text: $viewModel.mealFat)
                        .keyboardType(.numberPad)
                }
                
                Section(header: Text("メモ（オプション）")) {
                    ZStack(alignment: .topLeading) {
                        if viewModel.mealNotes.isEmpty {
                            Text("メモ")
                                .foregroundColor(.secondary)
                                .padding(.top, 8)
                                .padding(.leading, 4)
                        }
                        TextEditor(text: $viewModel.mealNotes)
                            .frame(minHeight: 60)
                    }
                }
            }
            .navigationTitle("食事記録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        viewModel.showAddMealSheet = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        viewModel.addMeal()
                    }
                }
            }
        }
    }
}

// MARK: - Running Plan Card
struct RunningPlanCard: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \RunningTrainingPlan.createdAt, order: .reverse) var plans: [RunningTrainingPlan]
    @State private var showPlanSheet = false

    var body: some View {
        if let plan = plans.first(where: { $0.isActive && !$0.isCompleted }) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label(plan.name, systemImage: "figure.run")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.primary)
                    Spacer()
                    Text("Week \(plan.currentWeek)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Color.orange)
                        .cornerRadius(8)
                }

                if let session = RunningPlanGenerator.todaySession(plan: plan) {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(session.title)
                                .font(.system(size: 13, weight: .semibold))
                            Text(session.description)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                            HStack(spacing: 8) {
                                Label(session.distanceDisplay, systemImage: "ruler")
                                Label(session.paceDisplay + "/km", systemImage: "speedometer")
                                Label(session.durationDisplay, systemImage: "clock")
                            }
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        }
                        Spacer()
                        if session.isCompleted {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(.green)
                        } else {
                            Button { showPlanSheet = true } label: {
                                Label("開始", systemImage: "play.fill")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12).padding(.vertical, 6)
                                    .background(Color.turquoise)
                                    .cornerRadius(8)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                } else {
                    Text("今日はレストまたはクロストレーニング")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.gray.opacity(0.2)).frame(height: 6)
                        Capsule().fill(Color.orange).frame(width: geo.size.width * CGFloat(plan.progressFraction), height: 6)
                    }
                }
                .frame(height: 6)

                HStack {
                    Text("\(String(format: "%.0f", plan.baselineDistanceMeters))m → \(String(format: "%.0f", plan.targetDistanceMeters))m")
                        .font(.caption2).foregroundColor(.secondary)
                    Spacer()
                    Text("\(Int(plan.progressFraction * 100))%")
                        .font(.caption2).foregroundColor(.orange).fontWeight(.bold)
                }
            }
            .padding()
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(16)
            .sheet(isPresented: $showPlanSheet) {
                RunningPlanDetailView(plan: plan)
            }
        } else {
            EmptyRunningPlanCard()
        }
    }
}

struct EmptyRunningPlanCard: View {
    @Environment(\.modelContext) private var modelContext
    @State private var isGenerating = false

    var body: some View {
        Button {
            isGenerating = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                let plan = RunningPlanGenerator.generatePlan()
                modelContext.insert(plan)
                try? modelContext.save()
                isGenerating = false
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "figure.run.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.turquoise)
                VStack(alignment: .leading, spacing: 4) {
                    Text("ランニング計画を作成")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.primary)
                    Text("5600m → 30分8800m 達成プラン")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                if isGenerating {
                    ProgressView()
                } else {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundColor(.turquoise)
                }
            }
            .padding()
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}

struct RunningPlanDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let plan: RunningTrainingPlan

    @State private var selectedWeek: Int = 0
    @State private var showRunTracker = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    headerSection
                    weekPicker
                    if let schedule = plan.schedule {
                        let week = schedule.weeks.first(where: { $0.id == selectedWeek }) ?? schedule.weeks.first
                        if let week = week {
                            weekCard(week)
                        }
                    }
                    statsSection
                }
                .padding()
            }
            .navigationTitle(plan.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
            .fullScreenCover(isPresented: $showRunTracker) {
                RunTrackerView()
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Week \(selectedWeek)")
                    .font(.title2).bold()
                Spacer()
                Text("\(Int(plan.progressFraction * 100))%")
                    .font(.title3).bold()
                    .foregroundColor(.orange)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.gray.opacity(0.2)).frame(height: 8)
                    Capsule().fill(LinearGradient(colors: [.turquoise, .orange], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * CGFloat(plan.progressFraction), height: 8)
                }
            }
            .frame(height: 8)
            HStack(spacing: 16) {
                RunningStatBadge(icon: "ruler", label: "目標距離", value: String(format: "%.0fm", plan.targetDistanceMeters))
                RunningStatBadge(icon: "clock", label: "目標時間", value: "30分")
                RunningStatBadge(icon: "speedometer", label: "目標ペース", value: paceString(plan.targetPaceSecPerKm))
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
    }

    private var weekPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if let schedule = plan.schedule {
                    ForEach(schedule.weeks) { week in
                        Button {
                            withAnimation { selectedWeek = week.id }
                        } label: {
                            Text("W\(week.id)")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(selectedWeek == week.id ? .white : .primary)
                                .frame(width: 48, height: 48)
                                .background(selectedWeek == week.id ? Color.orange : Color(.tertiarySystemGroupedBackground))
                                .cornerRadius(12)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func weekCard(_ week: RunningPlanWeek) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(week.focus)
                    .font(.headline)
                Spacer()
                Text(String(format: "%.1fkm", week.totalKm))
                    .font(.caption).foregroundColor(.secondary)
            }
            ForEach(week.sessions) { session in
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(colorFor(session.type))
                        .frame(width: 4, height: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(session.title)
                            .font(.system(size: 14, weight: .semibold))
                        Text([session.distanceDisplay, session.paceDisplay + "/km", session.durationDisplay].joined(separator: " ・ "))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    if session.isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    } else if isToday(session) {
                        Button {
                            showRunTracker = true
                        } label: {
                            Label("開始", systemImage: "play.fill")
                                .font(.caption)
                                .foregroundColor(.white)
                                .padding(.horizontal, 10).padding(.vertical, 5)
                                .background(Color.turquoise)
                                .cornerRadius(8)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
    }

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("累積進捗")
                .font(.headline)
            let completed = (plan.schedule?.weeks.flatMap { $0.sessions }.filter { $0.isCompleted }.count ?? 0)
            let total = (plan.schedule?.weeks.flatMap { $0.sessions }.count ?? 1)
            HStack {
                RunningStatBadge(icon: "checkmark.circle", label: "完了", value: "\(completed)/\(total)")
                RunningStatBadge(icon: "flame.fill", label: "現在", value: paceString(plan.baselinePaceSecPerKm))
                RunningStatBadge(icon: "target", label: "目標", value: paceString(plan.targetPaceSecPerKm))
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
    }

    private func colorFor(_ type: RunningSessionType) -> Color {
        switch type {
        case .easy: return .green
        case .tempo: return .orange
        case .interval: return .red
               case .long: return .blue
        case .rest: return .gray
        case .race: return .purple
        }
    }

    private func isToday(_ session: RunningPlanSession) -> Bool {
        Calendar.current.component(.weekday, from: Date()) == session.dayOfWeek
    }

    private func paceString(_ secPerKm: Double) -> String {
        let m = Int(secPerKm) / 60
        let s = Int(secPerKm) % 60
        return String(format: "%d'%02d\"", m, s)
    }
}

struct RunningStatBadge: View {
    let icon: String
    let label: String
    let value: String
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.caption).foregroundColor(.turquoise)
            Text(value).font(.system(size: 13, weight: .bold))
            Text(label).font(.caption2).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color(.tertiarySystemGroupedBackground))
        .cornerRadius(10)
    }
}
