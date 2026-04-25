import SwiftUI

// MARK: - Exercise Library (ブラウザ)
struct ExerciseLibraryView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject var viewModel: WorkoutViewModel
    @State private var searchText: String = ""
    @State private var selectedCategory: ExerciseCategory? = nil
    @State private var selectedDifficulty: WorkoutDifficulty? = nil
    @State private var selectedEquipment: ExerciseInfo.Equipment? = nil
    @State private var selectedExercise: ExerciseInfo? = nil
    @State private var quickStartPlan: WorkoutPlan? = nil

    private var filtered: [ExerciseInfo] {
        var list = ExerciseLibrary.all.filter { $0.category != .flexibility }
        if let c = selectedCategory { list = list.filter { $0.category == c } }
        if let d = selectedDifficulty { list = list.filter { $0.difficulty == d } }
        if let e = selectedEquipment {
            // .none と .bodyweight は同じ「器具不要」グループとして扱う
            if e == .none || e == .bodyweight {
                list = list.filter { $0.equipment == .none || $0.equipment == .bodyweight }
            } else {
                list = list.filter { $0.equipment == e }
            }
        }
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
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Search
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                        TextField("エクササイズや部位で検索 (胸、スクワット...)", text: $searchText)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                    .padding(12)
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(12)
                    .padding(.horizontal, 16)

                    // Filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            filterChip("すべて", isOn: selectedCategory == nil, color: .gray) {
                                selectedCategory = nil
                            }
                            ForEach(ExerciseCategory.allCases.filter { $0 != .flexibility }, id: \.self) { cat in
                                filterChip("\(cat.emoji) \(cat.displayName)",
                                           isOn: selectedCategory == cat,
                                           color: cat.color) {
                                    selectedCategory = (selectedCategory == cat ? nil : cat)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    // Secondary filters
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(WorkoutDifficulty.allCases, id: \.self) { d in
                                smallChip(d.displayName,
                                          isOn: selectedDifficulty == d, color: difficultyColor(d)) {
                                    selectedDifficulty = (selectedDifficulty == d ? nil : d)
                                }
                            }
                            Divider().frame(height: 20).padding(.horizontal, 4)
                            // 「器具不要」チップ（.none と .bodyweight を統合表示）
                            let noEquipSelected = selectedEquipment == .none || selectedEquipment == .bodyweight
                            smallChip("🏃 器具不要",
                                      isOn: noEquipSelected, color: .turquoise) {
                                selectedEquipment = (noEquipSelected ? nil : .bodyweight)
                            }
                            // その他の器具チップ
                            ForEach(ExerciseInfo.Equipment.allCases.filter { $0 != .none && $0 != .bodyweight }, id: \.self) { e in
                                smallChip(e.displayName,
                                          isOn: selectedEquipment == e, color: .turquoise) {
                                    selectedEquipment = (selectedEquipment == e ? nil : e)
                                }
                            }

                        }
                        .padding(.horizontal, 16)
                    }

                    HStack {
                        Text("\(filtered.count) 種目")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.secondary)
                        Spacer()
                        if selectedCategory != nil || selectedDifficulty != nil || selectedEquipment != nil || !searchText.isEmpty {
                            Button("リセット") {
                                selectedCategory = nil
                                selectedDifficulty = nil
                                selectedEquipment = nil
                                searchText = ""
                            }
                            .font(.caption)
                        }
                    }
                    .padding(.horizontal, 20)

                    // Grid
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        ForEach(filtered) { ex in
                            Button { selectedExercise = ex } label: {
                                exerciseCard(ex)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.vertical, 16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("エクササイズ図鑑")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
            .sheet(item: $selectedExercise) { ex in
                ExerciseDetailView(exercise: ex, viewModel: viewModel, onQuickStart: { exercise in
                    createQuickStartPlan(from: exercise)
                })
            }
            .fullScreenCover(item: $quickStartPlan) { plan in
                GuidedWorkoutSessionView(plan: plan, viewModel: viewModel)
            }
        }
    }
    
    private func createQuickStartPlan(from exercise: ExerciseInfo) {
        let workoutExercise = WorkoutExercise(
            name: exercise.name,
            category: exercise.category,
            sets: exercise.defaultSets,
            reps: exercise.defaultReps,
            duration: exercise.defaultDurationSeconds,
            restSeconds: exercise.defaultRestSeconds,
            notes: "器具: \(exercise.equipment.displayName)"
        )
        
        let plan = WorkoutPlan(
            name: "クイックスタート: \(exercise.name)",
            description: "図鑑から直接開始したワークアウト",
            exercises: [workoutExercise],
            difficulty: exercise.difficulty,
            goal: .general
        )
        
        quickStartPlan = plan
    }

    private func exerciseCard(_ ex: ExerciseInfo) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(ex.category.color.opacity(0.18))
                    .frame(height: 60)
                Image(systemName: ex.icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(ex.category.color)
            }
            Text(ex.name)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.primary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .frame(height: 32, alignment: .topLeading)
            HStack(spacing: 4) {
                Text(ex.difficulty.displayName)
                    .font(.system(size: 9, weight: .semibold))
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(difficultyColor(ex.difficulty).opacity(0.2))
                    .foregroundColor(difficultyColor(ex.difficulty))
                    .cornerRadius(4)
                Text(ex.equipment.displayName)
                    .font(.system(size: 9))
                    .foregroundColor(.secondary)
                Spacer()
            }
            
            // Quick Start Button on Card
            Button {
                createQuickStartPlan(from: ex)
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 10))
                    Text("クイックスタート")
                        .font(.system(size: 10, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .frame(maxWidth: .infinity)
                .background(ex.category.color)
                .cornerRadius(8)
            }
            .buttonStyle(.plain)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    private func filterChip(_ title: String, isOn: Bool, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .foregroundColor(isOn ? .white : .primary)
                .background(isOn ? color : Color(.tertiarySystemGroupedBackground))
                .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }

    private func smallChip(_ title: String, isOn: Bool, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .foregroundColor(isOn ? .white : .primary)
                .background(isOn ? color : Color(.tertiarySystemGroupedBackground))
                .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }

    private func difficultyColor(_ d: WorkoutDifficulty) -> Color {
        switch d {
        case .beginner: return .green
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }
}

// MARK: - Exercise Detail
struct ExerciseDetailView: View {
    let exercise: ExerciseInfo
    @ObservedObject var viewModel: WorkoutViewModel
    let onQuickStart: (ExerciseInfo) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    @State private var showRestTimer = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    hero
                    statsRow
                    section(title: "やり方", icon: "list.number", color: .blue) {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(Array(exercise.instructions.enumerated()), id: \.offset) { idx, step in
                                HStack(alignment: .top, spacing: 10) {
                                    Text("\(idx + 1)")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white)
                                        .frame(width: 22, height: 22)
                                        .background(Circle().fill(Color.blue))
                                    Text(step)
                                        .font(.system(size: 14))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }
                    section(title: "ポイント", icon: "lightbulb.fill", color: .orange) {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(exercise.tips, id: \.self) { tip in
                                HStack(alignment: .top, spacing: 8) {
                                    Text("✓").foregroundColor(.orange).bold()
                                    Text(tip).font(.system(size: 14))
                                }
                            }
                        }
                    }
                    section(title: "よくある間違い", icon: "exclamationmark.triangle.fill", color: .red) {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(exercise.commonMistakes, id: \.self) { m in
                                HStack(alignment: .top, spacing: 8) {
                                    Text("✗").foregroundColor(.red).bold()
                                    Text(m).font(.system(size: 14))
                                }
                            }
                        }
                    }
                    section(title: "呼吸法", icon: "wind", color: .cyan) {
                        Text(exercise.breathing).font(.system(size: 14))
                    }
                    section(title: "鍛える筋肉", icon: "figure.arms.open", color: exercise.category.color) {
                        VStack(alignment: .leading, spacing: 8) {
                            if !exercise.primaryMuscles.isEmpty {
                                HStack {
                                    Text("主働筋").font(.system(size: 11, weight: .semibold)).foregroundColor(.secondary)
                                    Spacer()
                                    Text(exercise.primaryMuscles.joined(separator: " / "))
                                        .font(.system(size: 13, weight: .semibold))
                                }
                            }
                            if !exercise.secondaryMuscles.isEmpty {
                                HStack {
                                    Text("協働筋").font(.system(size: 11, weight: .semibold)).foregroundColor(.secondary)
                                    Spacer()
                                    Text(exercise.secondaryMuscles.joined(separator: " / "))
                                        .font(.system(size: 13))
                                }
                            }
                        }
                    }

                    // Action buttons
                    VStack(spacing: 10) {
                        // Quick Start Button
                        Button {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                onQuickStart(exercise)
                            }
                        } label: {
                            HStack {
                                Image(systemName: "play.fill")
                                Text("このエクササイズをクイックスタート")
                                Spacer()
                                Image(systemName: "bolt.fill")
                            }
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(
                                LinearGradient(colors: [.progressGreen, .green],
                                               startPoint: .leading, endPoint: .trailing)
                            )
                            .cornerRadius(12)
                            .shadow(color: .progressGreen.opacity(0.3), radius: 8, y: 4)
                        }
                        
                        Button {
                            openYouTubeSearch()
                        } label: {
                            HStack {
                                Image(systemName: "play.rectangle.fill")
                                Text("YouTubeで解説動画を見る")
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(
                                LinearGradient(colors: [.red, .pink],
                                               startPoint: .leading, endPoint: .trailing)
                            )
                            .cornerRadius(12)
                        }
                        Button {
                            showRestTimer = true
                        } label: {
                            HStack {
                                Image(systemName: "timer")
                                Text("レストタイマーを使う (\(exercise.defaultRestSeconds)秒)")
                                Spacer()
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.turquoise)
                            .cornerRadius(12)
                        }
                    }
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(exercise.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
            .sheet(isPresented: $showRestTimer) {
                RestTimerView(defaultSeconds: exercise.defaultRestSeconds)
            }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(LinearGradient(colors: [exercise.category.color, exercise.category.color.opacity(0.6)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(height: 140)
                VStack(spacing: 8) {
                    Image(systemName: exercise.icon)
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.white)
                    Text(exercise.nameEn)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white.opacity(0.85))
                }
            }
            HStack(spacing: 6) {
                badge(exercise.category.displayName, color: exercise.category.color)
                badge(exercise.difficulty.displayName, color: difficultyColor(exercise.difficulty))
                badge(exercise.equipment.displayName, color: .turquoise)
            }
        }
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            statCell(icon: "number.square.fill", label: "セット", value: "\(exercise.defaultSets)")
            statCell(icon: "repeat", label: "レップ",
                     value: exercise.defaultDurationSeconds != nil ? "\(exercise.defaultDurationSeconds!)秒" : "\(exercise.defaultReps)")
            statCell(icon: "timer", label: "レスト", value: "\(exercise.defaultRestSeconds)秒")
        }
    }

    private func statCell(icon: String, label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 13)).foregroundColor(.turquoise)
            Text(value).font(.system(size: 18, weight: .bold, design: .rounded))
            Text(label).font(.system(size: 10)).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemGroupedBackground)))
    }

    @ViewBuilder
    private func section<Content: View>(title: String, icon: String, color: Color,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(color)
            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemGroupedBackground)))
    }

    private func badge(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundColor(color)
            .cornerRadius(6)
    }

    private func difficultyColor(_ d: WorkoutDifficulty) -> Color {
        switch d {
        case .beginner: return .green
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }

    private func openYouTubeSearch() {
        guard let url = YouTubeSearchSupport.resultsURL(query: exercise.youtubeSearchQuery) else { return }
        openURL(url)
    }
}
