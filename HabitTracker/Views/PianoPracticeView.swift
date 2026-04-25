import SwiftUI
import SwiftData

struct PianoPracticeView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \PianoPracticePlan.createdAt, order: .reverse) private var plans: [PianoPracticePlan]
    @Query(sort: \PianoDailyLog.date, order: .reverse) private var dailyLogs: [PianoDailyLog]
    @Query private var habits: [Habit]

    @State private var selectedPlan: PianoPracticePlan? = nil
    @State private var showCreateSheet = false
    @State private var showEditSheet = false
    @State private var showLinkHabitSheet = false
    @State private var showTemplateSheet = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    if let plan = selectedPlan ?? plans.first {
                        planDashboard(plan: plan)
                    } else {
                        emptyState
                    }
                }
                .padding(.bottom, 30)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("ピアノ練習")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            showCreateSheet = true
                        } label: {
                            Label("新しい計画", systemImage: "plus")
                        }
                        Button {
                            showTemplateSheet = true
                        } label: {
                            Label("テンプレートから作成", systemImage: "sparkles.rectangle.stack")
                        }
                        if let plan = selectedPlan ?? plans.first {
                            Button {
                                showEditSheet = true
                            } label: {
                                Label("計画を編集", systemImage: "pencil")
                            }
                            Button {
                                showLinkHabitSheet = true
                            } label: {
                                Label("習慣と連携", systemImage: "link")
                            }
                        }
                        if plans.count > 1 {
                            Section("計画を切り替え") {
                                ForEach(plans) { plan in
                                    Button(plan.name) {
                                        selectedPlan = plan
                                    }
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showCreateSheet) {
                PianoPlanEditorView(plan: nil)
            }
            .sheet(isPresented: $showEditSheet) {
                if let plan = selectedPlan ?? plans.first {
                    PianoPlanEditorView(plan: plan)
                }
            }
            .sheet(isPresented: $showLinkHabitSheet) {
                if let plan = selectedPlan ?? plans.first {
                    PianoLinkHabitSheet(plan: plan)
                }
            }
            .sheet(isPresented: $showTemplateSheet) {
                PianoTemplateSheet(selectedPlan: $selectedPlan)
            }
        }
    }

    // MARK: - Dashboard
    private func planDashboard(plan: PianoPracticePlan) -> some View {
        VStack(spacing: 20) {
            // Header
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(plan.name)
                        .font(.system(size: 22, weight: .bold))
                    Spacer()
                    if plan.isActive {
                        Label("進行中", systemImage: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
                if let habit = linkedHabit(for: plan) {
                    HStack(spacing: 4) {
                        Image(systemName: "link")
                        Text("連携: \(habit.name)")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 16)

            // Progress Card
            progressCard(plan: plan)

            // Today's Practice
            todayPracticeSection(plan: plan)

            // Target Pieces
            targetPiecesSection(plan: plan)

            // Roadmap Steps
            roadmapSection(plan: plan)

            // Basic Exercises Settings
            basicExercisesSection(plan: plan)

            // Support: Weekly Report
            weeklyReportSection(plan: plan)

            // Support: Tips
            tipsSection(plan: plan)
        }
    }

    private func progressCard(plan: PianoPracticePlan) -> some View {
        let totalSteps = max(plan.practiceSteps.count, 1)
        let completedSteps = plan.completedStepsCount
        let stepProgress = Double(completedSteps) / Double(totalSteps)

        let totalPieces = max(plan.targetPieces.count, 1)
        let completedPieces = plan.completedPiecesCount
        let pieceProgress = Double(completedPieces) / Double(totalPieces)

        return VStack(spacing: 12) {
            HStack(spacing: 16) {
                progressTile(
                    title: "ロードマップ",
                    value: completedSteps,
                    total: totalSteps,
                    progress: stepProgress,
                    color: .purple
                )
                progressTile(
                    title: "目標曲",
                    value: completedPieces,
                    total: totalPieces,
                    progress: pieceProgress,
                    color: .pink
                )
            }
        }
        .padding(.horizontal, 16)
    }

    private func progressTile(title: String, value: Int, total: Int, progress: Double, color: Color) -> some View {
        VStack(spacing: 8) {
            HStack {
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(value)/\(total)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(color)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(.systemFill))
                        .frame(height: 6)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geo.size.width * CGFloat(progress), height: 6)
                }
            }
            .frame(height: 6)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    // MARK: - Today's Practice
    private func todayPracticeSection(plan: PianoPracticePlan) -> some View {
        let today = Calendar.current.startOfDay(for: Date())
        let todayLog = dailyLogs.first { Calendar.current.isDate($0.date, inSameDayAs: today) && $0.exercisedItems.contains(where: { id in plan.basicExercises.map(\.id.uuidString).contains(id) }) }
        let activeExercises = plan.basicExercises.filter { $0.isActive }.sorted { $0.order < $1.order }
        let exercisedIds = todayLog?.exercisedItems ?? []

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("今日の基礎練習", systemImage: "music.note")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.secondary)
                Spacer()
                if let log = todayLog {
                    Text("\(log.durationMinutes)分")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 16)

            if activeExercises.isEmpty {
                Text("基礎練習が設定されていません")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 16)
            } else {
                VStack(spacing: 8) {
                    ForEach(activeExercises, id: \.id) { exercise in
                        let isDone = exercisedIds.contains(exercise.id.uuidString)
                        Button {
                            toggleExercise(exercise, plan: plan)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: exercise.category.icon)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(exercise.category.color)
                                    .frame(width: 28, height: 28)
                                    .background(exercise.category.color.opacity(0.12))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(exercise.name)
                                        .font(.system(size: 14, weight: .semibold))
                                    Text("\(exercise.durationMinutes)分 · \(exercise.category.displayName)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 20))
                                    .foregroundColor(isDone ? .green : Color(.systemFill))
                            }
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(.secondarySystemGroupedBackground))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - Target Pieces
    private func targetPiecesSection(plan: PianoPracticePlan) -> some View {
        let pieces = plan.targetPieces.sorted { $0.order < $1.order }
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("目標曲", systemImage: "music.note.list")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.secondary)
                Spacer()
                Button {
                    addTargetPiece(plan: plan)
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.pink)
                }
            }
            .padding(.horizontal, 16)

            if pieces.isEmpty {
                Text("目標曲が設定されていません。追加しましょう！")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 16)
            } else {
                VStack(spacing: 8) {
                    ForEach(pieces, id: \.id) { piece in
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(piece.title)
                                    .font(.system(size: 14, weight: .semibold))
                                if let composer = piece.composer {
                                    Text(composer)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                if let diff = piece.difficulty {
                                    Text(diff)
                                        .font(.caption2)
                                        .foregroundColor(.pink)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.pink.opacity(0.1))
                                        .clipShape(Capsule())
                                }
                            }
                            Spacer()
                            Button {
                                piece.isCompleted.toggle()
                                try? modelContext.save()
                            } label: {
                                Image(systemName: piece.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 22))
                                    .foregroundColor(piece.isCompleted ? .pink : Color(.systemFill))
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.secondarySystemGroupedBackground))
                        )
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - Roadmap Steps
    private func roadmapSection(plan: PianoPracticePlan) -> some View {
        let steps = plan.practiceSteps.sorted { $0.order < $1.order }
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("ロードマップ", systemImage: "map.fill")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.secondary)
                Spacer()
                Button {
                    addPracticeStep(plan: plan)
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.purple)
                }
            }
            .padding(.horizontal, 16)

            if steps.isEmpty {
                Text("ステップが設定されていません。弾きたい曲に向けた順序を決めましょう！")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 16)
            } else {
                VStack(spacing: 0) {
                    ForEach(steps.indices, id: \.self) { index in
                        let step = steps[index]
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 10) {
                                ZStack {
                                    Circle()
                                        .fill(step.isCompleted ? Color.purple : Color(.systemFill))
                                        .frame(width: 24, height: 24)
                                    if step.isCompleted {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(.white)
                                    } else {
                                        Text("\(index + 1)")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(.secondary)
                                    }
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(step.title)
                                        .font(.system(size: 14, weight: .semibold))
                                    if let desc = step.descriptionText {
                                        Text(desc)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                Spacer()
                                Button {
                                    step.isCompleted.toggle()
                                    if step.isCompleted {
                                        step.completedDate = Date()
                                    } else {
                                        step.completedDate = nil
                                    }
                                    try? modelContext.save()
                                } label: {
                                    Image(systemName: step.isCompleted ? "checkmark.square.fill" : "square")
                                        .foregroundColor(step.isCompleted ? .purple : Color(.systemFill))
                                }
                                .buttonStyle(.plain)
                            }
                            if index < steps.count - 1 {
                                Rectangle()
                                    .fill(Color(.separator))
                                    .frame(width: 1, height: 16)
                                    .padding(.leading, 11)
                            }
                        }
                        .padding(12)
                    }
                }
                .padding(.horizontal, 16)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(.secondarySystemGroupedBackground))
                )
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - Basic Exercises Settings
    private func basicExercisesSection(plan: PianoPracticePlan) -> some View {
        let exercises = plan.basicExercises.sorted { $0.order < $1.order }
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("基礎練習設定", systemImage: "slider.horizontal.3")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.secondary)
                Spacer()
                Button {
                    addBasicExercise(plan: plan)
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.blue)
                }
            }
            .padding(.horizontal, 16)

            if exercises.isEmpty {
                Text("基礎練習が設定されていません")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 16)
            } else {
                FlowLayout(spacing: 8) {
                    ForEach(exercises, id: \.id) { ex in
                        HStack(spacing: 4) {
                            Image(systemName: ex.category.icon)
                            Text(ex.name)
                                .font(.caption)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(ex.category.color.opacity(0.12))
                        .foregroundColor(ex.category.color)
                        .clipShape(Capsule())
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "music.note.house")
                .font(.system(size: 56))
                .foregroundColor(.pink.opacity(0.6))
            Text("ピアノ練習計画を始めましょう")
                .font(.title3.weight(.bold))
            Text("目標曲、基礎練習、ロードマップを設定して、習慣と連携できます")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            VStack(spacing: 10) {
                Button("テンプレートから始める") {
                    showTemplateSheet = true
                }
                .buttonStyle(.borderedProminent)
                .tint(.pink)
                Button("自分で計画を作成") {
                    showCreateSheet = true
                }
                .buttonStyle(.bordered)
                .tint(.pink)
            }
        }
        .padding(.top, 60)
    }

    // MARK: - Helpers
    private func linkedHabit(for plan: PianoPracticePlan) -> Habit? {
        guard let habitId = plan.linkedHabitId else { return nil }
        return habits.first { $0.id == habitId }
    }

    private func toggleExercise(_ exercise: PianoBasicExercise, plan: PianoPracticePlan) {
        let today = Calendar.current.startOfDay(for: Date())
        if let log = dailyLogs.first(where: { Calendar.current.isDate($0.date, inSameDayAs: today) }) {
            if log.exercisedItems.contains(exercise.id.uuidString) {
                log.exercisedItems.removeAll { $0 == exercise.id.uuidString }
            } else {
                log.exercisedItems.append(exercise.id.uuidString)
                log.durationMinutes += exercise.durationMinutes
            }
            log.date = Date()
        } else {
            let newLog = PianoDailyLog(
                date: Date(),
                exercisedItems: [exercise.id.uuidString],
                practicedPieces: [],
                durationMinutes: exercise.durationMinutes
            )
            modelContext.insert(newLog)
        }
        try? modelContext.save()
    }

    private func addTargetPiece(plan: PianoPracticePlan) {
        let piece = PianoTargetPiece(
            title: "新しい目標曲",
            order: plan.targetPieces.count
        )
        plan.targetPieces.append(piece)
        modelContext.insert(piece)
        try? modelContext.save()
    }

    private func addPracticeStep(plan: PianoPracticePlan) {
        let step = PianoPracticeStep(
            title: "新しいステップ",
            order: plan.practiceSteps.count
        )
        plan.practiceSteps.append(step)
        modelContext.insert(step)
        try? modelContext.save()
    }

    private func addBasicExercise(plan: PianoPracticePlan) {
        let ex = PianoBasicExercise(
            name: "新しい練習",
            order: plan.basicExercises.count
        )
        plan.basicExercises.append(ex)
        modelContext.insert(ex)
        try? modelContext.save()
    }

    // MARK: - Weekly Report (Support)
    private func weeklyReportSection(plan: PianoPracticePlan) -> some View {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekAgo = calendar.date(byAdding: .day, value: -6, to: today)!
        let weekLogs = dailyLogs.filter { log in
            let logDay = calendar.startOfDay(for: log.date)
            return logDay >= weekAgo && logDay <= today
                && log.exercisedItems.contains(where: { id in plan.basicExercises.map(\.id.uuidString).contains(id) })
        }
        let totalMinutes = weekLogs.reduce(0) { $0 + $1.durationMinutes }
        let practicedDays = Set(weekLogs.map { calendar.startOfDay(for: $0.date) }).count

        return VStack(alignment: .leading, spacing: 12) {
            Label("今週のレポート", systemImage: "chart.bar.fill")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.secondary)
                .padding(.horizontal, 16)

            HStack(spacing: 12) {
                reportTile(title: "練習日数", value: "\(practicedDays)/7日", color: .blue)
                reportTile(title: "合計時間", value: "\(totalMinutes)分", color: .green)
            }
            .padding(.horizontal, 16)
        }
    }

    private func reportTile(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    // MARK: - Tips (Support)
    private func tipsSection(plan: PianoPracticePlan) -> some View {
        let activeExercises = plan.basicExercises.filter(\.isActive)
        let tips = generateTips(plan: plan, exercises: activeExercises)
        return VStack(alignment: .leading, spacing: 12) {
            Label("コーチからのアドバイス", systemImage: "sparkles")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.secondary)
                .padding(.horizontal, 16)

            if tips.isEmpty {
                Text("計画を進めると、アドバイスが表示されます")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 16)
            } else {
                VStack(spacing: 8) {
                    ForEach(tips, id: \.self) { tip in
                        HStack(spacing: 8) {
                            Image(systemName: "lightbulb.fill")
                                .foregroundColor(.yellow)
                                .font(.caption)
                            Text(tip)
                                .font(.subheadline)
                                .foregroundColor(.primary)
                            Spacer()
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.yellow.opacity(0.08))
                        )
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func generateTips(plan: PianoPracticePlan, exercises: [PianoBasicExercise]) -> [String] {
        var tips: [String] = []
        if plan.targetPieces.isEmpty {
            tips.append("目標曲を設定しましょう。具体的な曲があると練習のモチベーションが上がります")
        }
        if exercises.isEmpty {
            tips.append("基礎練習を追加しましょう。スケールやアルペジオは毎日の定番にしておくと効果的です")
        } else {
            let hasScales = exercises.contains(where: { $0.category == .scales })
            if !hasScales { tips.append("スケール練習を追加してみましょう。指の動きと調感覚が身につきます") }
        }
        let uncompletedSteps = plan.practiceSteps.filter { !$0.isCompleted }
        if let next = uncompletedSteps.min(by: { $0.order < $1.order }) {
            tips.append("次のステップ『\(next.title)』に取り組みましょう。\(next.descriptionText ?? "")")
        }
        return tips
    }
}

// MARK: - Piano Plan Editor
struct PianoPlanEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var plan: PianoPracticePlan?

    @State private var name: String = ""
    @State private var steps: [EditableStep] = []
    @State private var pieces: [EditablePiece] = []
    @State private var exercises: [EditableExercise] = []

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    TextField("計画名", text: $name)
                        .font(.system(size: 18, weight: .semibold))
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.secondarySystemGroupedBackground))
                        )
                        .padding(.horizontal, 16)

                    // Steps
                    editorSection(title: "ロードマップ", icon: "map.fill", color: .purple) {
                        ForEach($steps) { $step in
                            HStack(spacing: 8) {
                                TextField("ステップ名", text: $step.title)
                                TextField("説明", text: $step.desc)
                            }
                            .font(.subheadline)
                        }
                        Button {
                            steps.append(EditableStep())
                        } label: {
                            Label("ステップを追加", systemImage: "plus")
                                .font(.subheadline)
                        }
                    }

                    // Pieces
                    editorSection(title: "目標曲", icon: "music.note.list", color: .pink) {
                        ForEach($pieces) { $piece in
                            HStack(spacing: 8) {
                                TextField("曲名", text: $piece.title)
                                TextField("作曲者", text: $piece.composer)
                            }
                            .font(.subheadline)
                        }
                        Button {
                            pieces.append(EditablePiece())
                        } label: {
                            Label("曲を追加", systemImage: "plus")
                                .font(.subheadline)
                        }
                    }

                    // Exercises
                    editorSection(title: "基礎練習", icon: "slider.horizontal.3", color: .blue) {
                        ForEach($exercises) { $ex in
                            HStack(spacing: 8) {
                                TextField("練習名", text: $ex.name)
                                Picker("", selection: $ex.category) {
                                    ForEach(PianoExerciseCategory.allCases, id: \.self) { cat in
                                        Text(cat.displayName).tag(cat)
                                    }
                                }
                                .pickerStyle(.menu)
                                TextField("分", value: $ex.minutes, format: .number)
                                    .frame(width: 50)
                            }
                            .font(.subheadline)
                        }
                        Button {
                            exercises.append(EditableExercise())
                        } label: {
                            Label("練習を追加", systemImage: "plus")
                                .font(.subheadline)
                        }
                    }
                }
                .padding(.vertical, 16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(plan == nil ? "新しい計画" : "計画を編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .disabled(name.isEmpty)
                }
            }
            .onAppear {
                if let plan = plan {
                    name = plan.name
                    steps = plan.practiceSteps.sorted { $0.order < $1.order }.map {
                        EditableStep(id: $0.id, title: $0.title, desc: $0.descriptionText ?? "")
                    }
                    pieces = plan.targetPieces.sorted { $0.order < $1.order }.map {
                        EditablePiece(id: $0.id, title: $0.title, composer: $0.composer ?? "")
                    }
                    exercises = plan.basicExercises.sorted { $0.order < $1.order }.map {
                        EditableExercise(
                            id: $0.id,
                            name: $0.name,
                            category: $0.category,
                            minutes: $0.durationMinutes
                        )
                    }
                }
            }
        }
    }

    private func editorSection<Content: View>(title: String, icon: String, color: Color, @ViewBuilder content: @escaping () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(color)
            VStack(spacing: 10) {
                content()
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(.secondarySystemGroupedBackground))
            )
        }
        .padding(.horizontal, 16)
    }

    private func save() {
        if let plan = plan {
            plan.name = name
            // sync steps
            let existingIds = Set(plan.practiceSteps.map(\.id))
            let newIds = Set(steps.map(\.id))
            let stepsToRemove = plan.practiceSteps.filter { !newIds.contains($0.id) }
            plan.practiceSteps.removeAll { !newIds.contains($0.id) }
            for step in stepsToRemove { modelContext.delete(step) }
            for (index, editable) in steps.enumerated() {
                if let existing = plan.practiceSteps.first(where: { $0.id == editable.id }) {
                    existing.title = editable.title
                    existing.descriptionText = editable.desc
                    existing.order = index
                } else {
                    let new = PianoPracticeStep(title: editable.title, description: editable.desc, order: index)
                    plan.practiceSteps.append(new)
                    modelContext.insert(new)
                }
            }
            // sync pieces
            let existingPieceIds = Set(plan.targetPieces.map(\.id))
            let newPieceIds = Set(pieces.map(\.id))
            let piecesToRemove = plan.targetPieces.filter { !newPieceIds.contains($0.id) }
            plan.targetPieces.removeAll { !newPieceIds.contains($0.id) }
            for piece in piecesToRemove { modelContext.delete(piece) }
            for (index, editable) in pieces.enumerated() {
                if let existing = plan.targetPieces.first(where: { $0.id == editable.id }) {
                    existing.title = editable.title
                    existing.composer = editable.composer.isEmpty ? nil : editable.composer
                    existing.order = index
                } else {
                    let new = PianoTargetPiece(title: editable.title, composer: editable.composer.isEmpty ? nil : editable.composer, order: index)
                    plan.targetPieces.append(new)
                    modelContext.insert(new)
                }
            }
            // sync exercises
            let existingExIds = Set(plan.basicExercises.map(\.id))
            let newExIds = Set(exercises.map(\.id))
            let exsToRemove = plan.basicExercises.filter { !newExIds.contains($0.id) }
            plan.basicExercises.removeAll { !newExIds.contains($0.id) }
            for ex in exsToRemove { modelContext.delete(ex) }
            for (index, editable) in exercises.enumerated() {
                if let existing = plan.basicExercises.first(where: { $0.id == editable.id }) {
                    existing.name = editable.name
                    existing.category = editable.category
                    existing.durationMinutes = editable.minutes
                    existing.order = index
                } else {
                    let new = PianoBasicExercise(name: editable.name, category: editable.category, durationMinutes: editable.minutes, order: index)
                    plan.basicExercises.append(new)
                    modelContext.insert(new)
                }
            }
        } else {
            let newPlan = PianoPracticePlan(name: name)
            modelContext.insert(newPlan)
            for (index, editable) in steps.enumerated() {
                let step = PianoPracticeStep(title: editable.title, description: editable.desc, order: index)
                newPlan.practiceSteps.append(step)
                modelContext.insert(step)
            }
            for (index, editable) in pieces.enumerated() {
                let piece = PianoTargetPiece(title: editable.title, composer: editable.composer.isEmpty ? nil : editable.composer, order: index)
                newPlan.targetPieces.append(piece)
                modelContext.insert(piece)
            }
            for (index, editable) in exercises.enumerated() {
                let ex = PianoBasicExercise(name: editable.name, category: editable.category, durationMinutes: editable.minutes, order: index)
                newPlan.basicExercises.append(ex)
                modelContext.insert(ex)
            }
        }
        try? modelContext.save()
        dismiss()
    }
}

// MARK: - Link Habit Sheet
struct PianoLinkHabitSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Habit.sortOrder) private var habits: [Habit]

    let plan: PianoPracticePlan

    var body: some View {
        NavigationStack {
            List {
                Section("連携する習慣") {
                    ForEach(habits.filter { !$0.isPaused }) { habit in
                        Button {
                            plan.linkedHabitId = habit.id
                            try? modelContext.save()
                            dismiss()
                        } label: {
                            HStack {
                                Text(habit.name)
                                Spacer()
                                if habit.id == plan.linkedHabitId {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.accentColor)
                                }
                            }
                        }
                    }
                }
                Section {
                    Button("連携を解除") {
                        plan.linkedHabitId = nil
                        try? modelContext.save()
                        dismiss()
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("習慣と連携")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Piano Template Sheet (Support)
struct PianoTemplateSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedPlan: PianoPracticePlan?

    var body: some View {
        NavigationStack {
            List {
                Section("レベル別テンプレート") {
                    ForEach(PianoTemplateLibrary.all) { template in
                        Button {
                            createPlan(from: template)
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(template.name)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    Text(template.description)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(2)
                                    HStack(spacing: 8) {
                                        Label("\(template.estimatedWeeks)週間", systemImage: "calendar")
                                        Label("\(template.dailyMinutes)分/日", systemImage: "clock")
                                    }
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                                    .font(.caption)
                            }
                        }
                    }
                }

                Section("ポイント") {
                    Text("テンプレートを選ぶと、目標曲・基礎練習・ロードマップが自動で設定されます。後から自由に編集できます。")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("テンプレートを選ぶ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }

    private func createPlan(from template: PianoTemplate) {
        let plan = PianoPracticePlan(name: template.name)
        modelContext.insert(plan)

        for (index, piece) in template.targetPieces.enumerated() {
            let p = PianoTargetPiece(
                title: piece.title,
                composer: piece.composer,
                difficulty: piece.difficulty,
                order: index
            )
            p.plan = plan
            plan.targetPieces.append(p)
            modelContext.insert(p)
        }

        for (index, ex) in template.basicExercises.enumerated() {
            let e = PianoBasicExercise(
                name: ex.name,
                category: ex.category,
                durationMinutes: ex.minutes,
                frequencyPerWeek: ex.frequencyPerWeek,
                order: index
            )
            e.plan = plan
            plan.basicExercises.append(e)
            modelContext.insert(e)
        }

        for (index, step) in template.steps.enumerated() {
            let s = PianoPracticeStep(
                title: step.title,
                description: step.description,
                order: index
            )
            s.plan = plan
            plan.practiceSteps.append(s)
            modelContext.insert(s)
        }

        try? modelContext.save()
        selectedPlan = plan
        dismiss()
    }
}

// MARK: - Editable Models
struct EditableStep: Identifiable {
    let id: UUID
    var title: String
    var desc: String
    init(id: UUID = UUID(), title: String = "", desc: String = "") {
        self.id = id; self.title = title; self.desc = desc
    }
}

struct EditablePiece: Identifiable {
    let id: UUID
    var title: String
    var composer: String
    init(id: UUID = UUID(), title: String = "", composer: String = "") {
        self.id = id; self.title = title; self.composer = composer
    }
}

struct EditableExercise: Identifiable {
    let id: UUID
    var name: String
    var category: PianoExerciseCategory
    var minutes: Int
    init(id: UUID = UUID(), name: String = "", category: PianoExerciseCategory = .scales, minutes: Int = 15) {
        self.id = id; self.name = name; self.category = category; self.minutes = minutes
    }
}

// MARK: - Flow Layout Helper
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: result.positions[index].x + bounds.minX,
                                      y: result.positions[index].y + bounds.minY),
                          proposal: .unspecified)
        }
    }

    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var lineHeight: CGFloat = 0
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += lineHeight + spacing
                    lineHeight = 0
                }
                positions.append(CGPoint(x: x, y: y))
                lineHeight = max(lineHeight, size.height)
                x += size.width + spacing
            }
            let totalHeight = y + lineHeight
            self.size = CGSize(width: maxWidth, height: totalHeight)
        }
    }
}
