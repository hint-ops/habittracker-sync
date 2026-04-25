import SwiftUI

// MARK: - Stretch Routine
struct StretchRoutine: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let description: String
    let exerciseIDs: [String]
    var sets: Int = 1
}

// MARK: - Preset Routines
enum StretchPresets {
    static let morning = StretchRoutine(
        name: "朝の目覚め",
        icon: "sun.max.fill",
        color: .orange,
        description: "首・肩甲骨・腰・足首をさっとほぐす",
        exerciseIDs: ["flex_neck_stretch", "flex_scapular", "flex_hip_rotator", "flex_ankle"]
    )

    static let desk = StretchRoutine(
        name: "デスクワーク",
        icon: "desktopcomputer",
        color: .blue,
        description: "座ったまま首・肩・手首・胸を伸ばす",
        exerciseIDs: ["flex_neck_stretch", "flex_scapular", "flex_wrist_flexor", "flex_wrist_extensor", "flex_pec_door"]
    )

    static let run = StretchRoutine(
        name: "ランニング後",
        icon: "figure.run",
        color: .green,
        description: "脚・腰周りを中心にケア",
        exerciseIDs: ["flex_hip_rotator", "flex_quad_couch", "flex_tfl", "flex_ankle"]
    )

    static let night = StretchRoutine(
        name: "寝る前",
        icon: "moon.fill",
        color: .indigo,
        description: "リラックスして睡眠の質を上げる",
        exerciseIDs: ["flex_neck_stretch", "flex_scapular", "flex_hip_rotator", "flex_pec_door"]
    )

    static let full = StretchRoutine(
        name: "全身クイック",
        icon: "figure.yoga",
        color: .mint,
        description: "全身をバランスよく伸ばす",
        exerciseIDs: ["flex_neck_stretch", "flex_scapular", "flex_pec_door", "flex_hip_rotator", "flex_ankle"]
    )

    static let preBath = StretchRoutine(
        name: "お風呂前",
        icon: "drop.fill",
        color: .green,
        description: "筋肉をほぐしてから入浴。回復効果UP",
        exerciseIDs: ["flex_neck_stretch", "flex_scapular", "flex_hip_rotator", "flex_quad_couch", "flex_ankle"]
    )

    static let postBath = StretchRoutine(
        name: "お風呂上がり",
        icon: "figure.mind.and.body",
        color: .purple,
        description: "温まった体で柔軟性を高める",
        exerciseIDs: ["flex_hip_rotator", "flex_tfl", "flex_scapular", "flex_pec_door"]
    )

    static let yogaBasic = StretchRoutine(
        name: "ヨガベーシック",
        icon: "figure.yoga",
        color: .teal,
        description: "猫牛・チャイルド・ダウンドッグ・ピジョン",
        exerciseIDs: ["flex_cat_cow", "flex_child_pose", "flex_downward_dog", "flex_pigeon"]
    )

    static let lowerBack = StretchRoutine(
        name: "腰ケア",
        icon: "figure.roll",
        color: .cyan,
        description: "猫牛・ねじり・腰筋・チャイルドで腰をケア",
        exerciseIDs: ["flex_cat_cow", "flex_seated_spinal_twist", "flex_low_lunge_hip", "flex_child_pose", "flex_thread_needle"]
    )

    static let deepStretch = StretchRoutine(
        name: "ディープストレッチ",
        icon: "figure.core.training",
        color: .pink,
        description: "全身を深く伸ばす中級セット",
        exerciseIDs: ["flex_standing_forward_fold", "flex_pigeon", "flex_figure4", "flex_butterfly", "flex_side_body", "flex_lat_wall"]
    )

    static let upperBody = StretchRoutine(
        name: "上半身ほぐし",
        icon: "figure.arms.open",
        color: .indigo,
        description: "首・肩甲骨・胸・広背筋・スレッドニードル",
        exerciseIDs: ["flex_neck_stretch", "flex_scapular", "flex_pec_door", "flex_lat_wall", "flex_thread_needle", "flex_upper_trap"]
    )

    static var all: [StretchRoutine] { [morning, desk, run, night, full, preBath, postBath, yogaBasic, lowerBack, deepStretch, upperBody] }
}

// MARK: - Quick Stretch View
struct QuickStretchView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: WorkoutViewModel

    @State private var selectedRoutine: StretchRoutine = StretchPresets.morning
    @State private var sets = 1
    @State private var showCustomPicker = false
    @State private var showSession = false
    @State private var customExercises: [ExerciseInfo] = []
    @State private var selectedExerciseForDetail: ExerciseInfo? = nil

    private var isCustom: Bool { showCustomPicker }

    private var currentExercises: [ExerciseInfo] {
        if !customExercises.isEmpty {
            return customExercises
        }
        return selectedRoutine.exerciseIDs.compactMap { id in
            ExerciseLibrary.all.first { $0.id == id }
        }
    }

    private var estimatedMinutes: Int {
        let seconds = currentExercises.reduce(0) { $0 + ($1.defaultDurationSeconds ?? 30) }
        return max(1, (seconds * sets) / 60)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "figure.yoga")
                            .font(.system(size: 48, weight: .light))
                            .foregroundStyle(.mint)
                        Text("クイックストレッチ")
                            .font(.system(size: 22, weight: .bold))
                        Text("カジュアルに、すぐに始められる")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 12)

                    // Preset routines
                    VStack(alignment: .leading, spacing: 10) {
                        Text("おすすめルーティン")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 16)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(StretchPresets.all) { preset in
                                routineCard(preset)
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    // Custom builder toggle
                    Button {
                        withAnimation(.spring(duration: 0.3)) {
                            showCustomPicker.toggle()
                            if !showCustomPicker {
                                customExercises = []
                            }
                        }
                    } label: {
                        HStack {
                            Image(systemName: showCustomPicker ? "checkmark.circle.fill" : "plus.circle")
                            Text(showCustomPicker ? "カスタム選択中" : "自分で組む")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundColor(showCustomPicker ? .green : .primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 16)

                    if showCustomPicker {
                        customExerciseSection
                    }

                    // Sets selector
                    VStack(alignment: .leading, spacing: 10) {
                        Text("セット数")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 16)

                        HStack(spacing: 8) {
                            ForEach(1..<4, id: \.self) { n in
                                Button {
                                    sets = n
                                } label: {
                                    Text("\(n)セット")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(sets == n ? .white : .primary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(sets == n ? Color.mint : Color(.secondarySystemGroupedBackground))
                                        .cornerRadius(10)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    // Summary
                    VStack(spacing: 6) {
                        HStack {
                            Text("種目: \(currentExercises.count)")
                            Text("・")
                            Text("セット: \(sets)")
                            Text("・")
                            Text("目安: \(estimatedMinutes)分")
                        }
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)

                        if !currentExercises.isEmpty {
                            FlowLayout(spacing: 6) {
                                ForEach(currentExercises) { ex in
                                    Button {
                                        selectedExerciseForDetail = ex
                                    } label: {
                                        Text(ex.name)
                                            .font(.system(size: 11, weight: .medium))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.mint.opacity(0.12))
                                            .foregroundColor(.mint)
                                            .cornerRadius(6)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }

                    // Start button
                    Button {
                        showSession = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "play.fill")
                            Text("ストレッチ開始")
                                .font(.system(size: 17, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(colors: [.mint, Color(red: 0.2, green: 0.7, blue: 0.6)],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(14)
                        .shadow(color: .mint.opacity(0.3), radius: 10, y: 4)
                    }
                    .buttonStyle(.plain)
                    .disabled(currentExercises.isEmpty)
                    .opacity(currentExercises.isEmpty ? 0.5 : 1)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("クイックストレッチ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
            .fullScreenCover(isPresented: $showSession) {
                StretchSessionView(
                    exercises: currentExercises,
                    sets: sets,
                    routineName: customExercises.isEmpty ? selectedRoutine.name : "カスタム",
                    viewModel: viewModel,
                    onFinish: { dismiss() }
                )
            }
            .sheet(item: $selectedExerciseForDetail) { ex in
                StretchExerciseDetailSheet(exercise: ex)
            }
        }
    }

    private func routineCard(_ routine: StretchRoutine) -> some View {
        let isSelected = !showCustomPicker && selectedRoutine.id == routine.id
        return Button {
            withAnimation(.spring(duration: 0.25)) {
                showCustomPicker = false
                customExercises = []
                selectedRoutine = routine
            }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: routine.icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 36, height: 36)
                        .background(routine.color)
                        .cornerRadius(10)
                    Spacer()
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.mint)
                            .font(.system(size: 18))
                    }
                }
                Text(routine.name)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                Text(routine.description)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .padding(12)
            .frame(height: 100)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isSelected ? Color.mint.opacity(0.08) : Color(.secondarySystemGroupedBackground))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.mint : Color.clear, lineWidth: 2)
            )
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }

    private var customExerciseSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("選んだ種目 (\(customExercises.count))")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.secondary)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ExerciseLibrary.byCategory(.flexibility)) { ex in
                        let isSelected = customExercises.contains(where: { $0.id == ex.id })
                        HStack(spacing: 2) {
                            Button {
                                toggleCustom(ex)
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: ex.category.icon)
                                        .font(.system(size: 11))
                                    Text(ex.name)
                                        .font(.system(size: 12, weight: .medium))
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .foregroundColor(isSelected ? .white : .primary)
                                .background(isSelected ? Color.mint : Color(.tertiarySystemGroupedBackground))
                                .cornerRadius(8)
                            }
                            .buttonStyle(.plain)

                            Button {
                                selectedExerciseForDetail = ex
                            } label: {
                                Image(systemName: "info.circle")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                                    .padding(.vertical, 6)
                                    .padding(.trailing, 4)
                            }
                            .buttonStyle(.plain)
                        }
                        .background(Color(.tertiarySystemGroupedBackground))
                        .cornerRadius(8)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func toggleCustom(_ ex: ExerciseInfo) {
        if let idx = customExercises.firstIndex(where: { $0.id == ex.id }) {
            customExercises.remove(at: idx)
        } else {
            customExercises.append(ex)
        }
    }
}
