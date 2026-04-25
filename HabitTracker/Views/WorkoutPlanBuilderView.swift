import SwiftUI

// MARK: - Workout Plan Builder
/// エクササイズ図鑑から複数種目を選んでカスタムワークアウトプランを作成する画面。
/// 選んだエクササイズはセット/レップを編集できる。保存するとWorkoutViewModelに渡される。
struct WorkoutPlanBuilderView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: WorkoutViewModel
    @StateObject private var profile = FitnessProfileStore.shared

    /// 既存プランを編集する場合
    var editing: WorkoutPlan? = nil

    @State private var planName: String = ""
    @State private var planDescription: String = ""
    @State private var selectedGoal: WorkoutGoal = .general
    @State private var selectedDifficulty: WorkoutDifficulty = .beginner
    @State private var selectedDays: Set<Weekday> = []

    /// 選択済みエクササイズ (順序維持)
    @State private var selectedExercises: [WorkoutExercise] = []

    /// エクササイズ図鑑ピッカー表示
    @State private var showLibraryPicker = false
    /// 編集中のエクササイズインデックス
    @State private var editingIndex: Int? = nil
    /// テンプレからロードシート
    @State private var showTemplatePicker = false

    private let allWeekdays: [Weekday] = [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday]

    var body: some View {
        NavigationStack {
            Form {
                // Plan info
                Section("プラン情報") {
                    TextField("プラン名 (例: 月曜プッシュデイ)", text: $planName)
                    TextField("説明 (任意)", text: $planDescription, axis: .vertical)
                        .lineLimit(1...3)
                    Picker("目標", selection: $selectedGoal) {
                        ForEach(WorkoutGoal.allCases, id: \.self) { g in
                            Text(g.displayName).tag(g)
                        }
                    }
                    Picker("難易度", selection: $selectedDifficulty) {
                        ForEach(WorkoutDifficulty.allCases, id: \.self) { d in
                            Text(d.displayName).tag(d)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // Weekday schedule
                Section("実施予定日 (任意)") {
                    HStack(spacing: 6) {
                        ForEach(allWeekdays, id: \.self) { day in
                            weekdayChip(day)
                        }
                    }
                }

                // Exercises
                Section {
                    if selectedExercises.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "figure.strengthtraining.traditional")
                                .font(.system(size: 32))
                                .foregroundColor(.secondary)
                            Text("エクササイズを追加しましょう")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.secondary)
                            HStack(spacing: 8) {
                                Button {
                                    showLibraryPicker = true
                                } label: {
                                    Label("図鑑から選ぶ", systemImage: "books.vertical.fill")
                                }
                                .buttonStyle(.borderedProminent)
                                Button {
                                    showTemplatePicker = true
                                } label: {
                                    Label("テンプレート", systemImage: "sparkles")
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                    } else {
                        ForEach(Array(selectedExercises.enumerated()), id: \.offset) { idx, ex in
                            Button {
                                editingIndex = idx
                            } label: {
                                exerciseRow(ex)
                            }
                        }
                        .onMove { from, to in
                            selectedExercises.move(fromOffsets: from, toOffset: to)
                        }
                        .onDelete { offsets in
                            selectedExercises.remove(atOffsets: offsets)
                        }
                    }
                } header: {
                    HStack {
                        Text("エクササイズ (\(selectedExercises.count))")
                        Spacer()
                        if !selectedExercises.isEmpty {
                            Button {
                                showLibraryPicker = true
                            } label: {
                                Label("追加", systemImage: "plus").font(.caption)
                            }
                        }
                    }
                } footer: {
                    if !selectedExercises.isEmpty {
                        Text("長押しで並び替え・スワイプで削除。タップでセット数を編集。")
                            .font(.caption2)
                    }
                }

                // Summary
                if !selectedExercises.isEmpty {
                    Section("サマリー") {
                        summaryCell(icon: "number.square.fill", label: "種目数", value: "\(selectedExercises.count)")
                        summaryCell(icon: "clock.fill", label: "推定時間", value: "\(estimatedMinutes) 分")
                        summaryCell(icon: "flame.fill", label: "推定消費", value: "\(estimatedCalories) kcal", iconColor: .orange)
                    }
                }
            }
            .navigationTitle(editing == nil ? "プラン作成" : "プラン編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .fontWeight(.bold)
                        .disabled(!canSave)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
            }
            .sheet(isPresented: $showLibraryPicker) {
                ExerciseLibraryPickerView { picked in
                    addExercises(picked)
                }
            }
            .sheet(isPresented: $showTemplatePicker) {
                templatePickerSheet
            }
            .sheet(item: Binding(
                get: { editingIndex.map { IntIdentifier(value: $0) } },
                set: { editingIndex = $0?.value }
            )) { wrapper in
                if wrapper.value < selectedExercises.count {
                    ExerciseSetEditorSheet(exercise: $selectedExercises[wrapper.value])
                }
            }
            .onAppear { loadInitial() }
        }
    }

    // MARK: - Sub-UI

    private func weekdayChip(_ day: Weekday) -> some View {
        let isOn = selectedDays.contains(day)
        return Button {
            if isOn { selectedDays.remove(day) } else { selectedDays.insert(day) }
        } label: {
            Text(day.shortName)
                .font(.system(size: 13, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(isOn ? Color.turquoise : Color(.tertiarySystemGroupedBackground))
                .foregroundColor(isOn ? .white : .primary)
                .cornerRadius(10)
        }
        .buttonStyle(.plain)
    }

    private func exerciseRow(_ ex: WorkoutExercise) -> some View {
        HStack(spacing: 12) {
            Image(systemName: ex.category.icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 38, height: 38)
                .background(
                    LinearGradient(colors: [ex.category.color, ex.category.color.opacity(0.7)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .cornerRadius(10)
            VStack(alignment: .leading, spacing: 2) {
                Text(ex.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                Text(setsRepsText(ex))
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.secondary)
        }
    }

    private func setsRepsText(_ ex: WorkoutExercise) -> String {
        var parts: [String] = ["\(ex.sets)セット"]
        if let dur = ex.duration, dur > 0 {
            parts.append("\(dur)秒")
        } else {
            parts.append("\(ex.reps)レップ")
        }
        if let w = ex.weight, w > 0 {
            parts.append("\(Int(w))kg")
        }
        parts.append("レスト\(ex.restSeconds)秒")
        return parts.joined(separator: " × ")
    }

    private func summaryCell(icon: String, label: String, value: String, iconColor: Color = .turquoise) -> some View {
        HStack {
            Image(systemName: icon).foregroundColor(iconColor)
            Text(label)
            Spacer()
            Text(value).fontWeight(.semibold)
        }
    }

    private var templatePickerSheet: some View {
        NavigationStack {
            List {
                Section("組み込みテンプレート") {
                    ForEach(WorkoutTemplates.allTemplates, id: \.id) { tpl in
                        Button {
                            loadTemplate(tpl)
                            showTemplatePicker = false
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(tpl.name)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Text(tpl.difficulty.displayName)
                                        .font(.caption2)
                                        .padding(.horizontal, 6).padding(.vertical, 2)
                                        .background(Color.blue.opacity(0.15))
                                        .foregroundColor(.blue)
                                        .cornerRadius(4)
                                }
                                Text(tpl.description)
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                                Text("\(tpl.exercises.count)種目 ・ \(tpl.goal.displayName)")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("テンプレート")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { showTemplatePicker = false }
                }
            }
        }
    }

    // MARK: - Logic

    private var canSave: Bool {
        !planName.trimmingCharacters(in: .whitespaces).isEmpty && !selectedExercises.isEmpty
    }

    private var estimatedMinutes: Int {
        // セット * (レップ時間 + レスト) / 60
        let seconds = selectedExercises.reduce(0) { total, ex in
            let workSecs = ex.duration ?? (ex.reps * 3)
            return total + ex.sets * (workSecs + ex.restSeconds)
        }
        return max(1, seconds / 60)
    }

    private var estimatedCalories: Int {
        profile.profile.estimateCalories(met: metForDifficulty, minutes: estimatedMinutes)
    }

    private var metForDifficulty: Double {
        switch selectedDifficulty {
        case .beginner: return 3.5
        case .intermediate: return 5.5
        case .advanced: return 7.5
        }
    }

    private func loadInitial() {
        guard let existing = editing else { return }
        planName = existing.name
        planDescription = existing.description
        selectedGoal = existing.goal
        selectedDifficulty = existing.difficulty
        selectedDays = Set(existing.schedule)
        selectedExercises = existing.exercises
    }

    private func loadTemplate(_ tpl: WorkoutPlan) {
        planName = tpl.name
        planDescription = tpl.description
        selectedGoal = tpl.goal
        selectedDifficulty = tpl.difficulty
        selectedDays = Set(tpl.schedule)
        selectedExercises = tpl.exercises
    }

    private func addExercises(_ picked: [ExerciseInfo]) {
        for info in picked {
            let ex = WorkoutExercise(
                name: info.name,
                category: info.category,
                sets: info.defaultSets,
                reps: info.defaultReps,
                weight: nil,
                duration: info.defaultDurationSeconds,
                restSeconds: info.defaultRestSeconds,
                notes: ""
            )
            selectedExercises.append(ex)
        }
    }

    private func save() {
        let plan = WorkoutPlan(
            id: editing?.id ?? UUID(),
            name: planName,
            description: planDescription,
            exercises: selectedExercises,
            schedule: Array(selectedDays),
            difficulty: selectedDifficulty,
            goal: selectedGoal
        )
        if editing != nil {
            viewModel.updateWorkoutPlan(plan)
        } else {
            viewModel.addWorkoutPlan(plan)
        }
        dismiss()
    }
}

// MARK: - Exercise Library Picker (multi-select)
struct ExerciseLibraryPickerView: View {
    @Environment(\.dismiss) private var dismiss
    var onPick: ([ExerciseInfo]) -> Void

    @State private var searchText = ""
    @State private var selectedCategory: ExerciseCategory? = nil
    @State private var selectedDifficulty: WorkoutDifficulty? = nil
    @State private var picked: Set<String> = [] // by id

    private var filtered: [ExerciseInfo] {
        var list = ExerciseLibrary.all
        if let c = selectedCategory { list = list.filter { $0.category == c } }
        if let d = selectedDifficulty { list = list.filter { $0.difficulty == d } }
        if !searchText.isEmpty {
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if !q.isEmpty {
                list = list.filter { ex in
                    ex.name.lowercased().contains(q) ||
                    ex.nameEn.lowercased().contains(q) ||
                    ex.category.displayName.lowercased().contains(q) ||
                    ex.youtubeSearchQuery.lowercased().contains(q) ||
                    ex.primaryMuscles.contains { $0.lowercased().contains(q) } ||
                    ex.secondaryMuscles.contains { $0.lowercased().contains(q) }
                }
            }
        }
        return list
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search + filters
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                        TextField("エクササイズを検索", text: $searchText)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                    .padding(10)
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(10)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            filterChip("すべて", on: selectedCategory == nil, color: .gray) { selectedCategory = nil }
                            ForEach(ExerciseCategory.allCases, id: \.self) { c in
                                filterChip("\(c.emoji) \(c.displayName)", on: selectedCategory == c, color: c.color) {
                                    selectedCategory = (selectedCategory == c ? nil : c)
                                }
                            }
                        }
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(WorkoutDifficulty.allCases, id: \.self) { d in
                                filterChip(d.displayName, on: selectedDifficulty == d, color: .blue) {
                                    selectedDifficulty = (selectedDifficulty == d ? nil : d)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

                Divider()

                // Exercise list with checkmarks
                List {
                    ForEach(filtered) { ex in
                        Button {
                            toggle(ex.id)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: ex.icon)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(width: 36, height: 36)
                                    .background(
                                        LinearGradient(colors: [ex.category.color, ex.category.color.opacity(0.7)],
                                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                                    )
                                    .cornerRadius(9)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(ex.name)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.primary)
                                    Text("\(ex.difficulty.displayName) ・ \(ex.equipment.displayName)")
                                        .font(.system(size: 10))
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Image(systemName: picked.contains(ex.id) ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 22))
                                    .foregroundColor(picked.contains(ex.id) ? .turquoise : .secondary)
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color(.systemBackground))
            .navigationTitle("種目を選ぶ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("追加 (\(picked.count))") {
                        let list = ExerciseLibrary.all.filter { picked.contains($0.id) }
                        onPick(list)
                        dismiss()
                    }
                    .fontWeight(.bold)
                    .disabled(picked.isEmpty)
                }
            }
        }
    }

    private func toggle(_ id: String) {
        if picked.contains(id) { picked.remove(id) } else { picked.insert(id) }
    }

    private func filterChip(_ text: String, on: Bool, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 11, weight: .semibold))
                .padding(.horizontal, 10).padding(.vertical, 5)
                .foregroundColor(on ? .white : .primary)
                .background(on ? color : Color(.tertiarySystemGroupedBackground))
                .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Exercise Set Editor
struct ExerciseSetEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var exercise: WorkoutExercise

    var body: some View {
        NavigationStack {
            Form {
                Section("\(exercise.name)") {
                    Stepper("セット: \(exercise.sets)", value: $exercise.sets, in: 1...10)
                    if exercise.duration != nil {
                        Stepper("時間: \(exercise.duration ?? 0)秒",
                                value: Binding(
                                    get: { exercise.duration ?? 30 },
                                    set: { exercise.duration = $0 }
                                ), in: 5...600, step: 5)
                    } else {
                        Stepper("レップ: \(exercise.reps)", value: $exercise.reps, in: 1...50)
                    }
                    Stepper("レスト: \(exercise.restSeconds)秒",
                            value: $exercise.restSeconds, in: 0...300, step: 15)
                }
                Section("重量 (kg)") {
                    HStack {
                        Text("ウェイト")
                        Spacer()
                        TextField("0", value: Binding(
                            get: { exercise.weight ?? 0 },
                            set: { exercise.weight = $0 > 0 ? $0 : nil }
                        ), format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    }
                }
                Section("メモ") {
                    TextField("フォームメモなど", text: $exercise.notes, axis: .vertical)
                        .lineLimit(1...4)
                }
            }
            .navigationTitle("セット編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完了") { dismiss() }.fontWeight(.bold)
                }
            }
        }
    }
}

// MARK: - Helper
private struct IntIdentifier: Identifiable {
    let value: Int
    var id: Int { value }
}
