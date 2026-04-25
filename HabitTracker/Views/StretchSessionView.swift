import SwiftUI

struct StretchSessionView: View {
    let exercises: [ExerciseInfo]
    let sets: Int
    let routineName: String
    @ObservedObject var viewModel: WorkoutViewModel
    var onFinish: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var currentSet = 1
    @State private var exerciseIndex = 0
    @State private var remainingSeconds = 0
    @State private var timer: Timer?
    @State private var isPaused = false
    @State private var isFinished = false
    @State private var totalDurationSeconds = 0
    @State private var showExerciseDetail = false

    private var currentExercise: ExerciseInfo? {
        guard exerciseIndex < exercises.count else { return nil }
        return exercises[exerciseIndex]
    }

    private var progress: Double {
        guard let ex = currentExercise, let dur = ex.defaultDurationSeconds, dur > 0 else { return 0 }
        return Double(dur - remainingSeconds) / Double(dur)
    }

    private var allSetsDone: Bool {
        currentSet > sets
    }

    var body: some View {
        ZStack {
            backgroundGradient
                .ignoresSafeArea()

            if isFinished || allSetsDone {
                completionView
            } else if let ex = currentExercise {
                activeStretchView(ex: ex)
            }
        }
        .onAppear { startNextExercise() }
        .onDisappear { timer?.invalidate() }
        .sheet(isPresented: $showExerciseDetail) {
            if let ex = currentExercise {
                StretchExerciseDetailSheet(exercise: ex)
            }
        }
    }

    // MARK: - Background
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [Color(red: 0.35, green: 0.65, blue: 0.55),
                     Color(red: 0.15, green: 0.35, blue: 0.4)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    // MARK: - Active Stretch View
    private func activeStretchView(ex: ExerciseInfo) -> some View {
        VStack(spacing: 0) {
            // Top bar
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(10)
                        .background(Circle().fill(Color.black.opacity(0.25)))
                }
                Spacer()
                Text("セット \(currentSet)/\(sets)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.black.opacity(0.25)))
                Spacer()
                Button { isPaused.toggle() } label: {
                    Image(systemName: isPaused ? "play.fill" : "pause.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(10)
                        .background(Circle().fill(Color.black.opacity(0.25)))
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)

            // Progress (exercises)
            HStack(spacing: 4) {
                ForEach(exercises.indices, id: \.self) { i in
                    Capsule()
                        .fill(i < exerciseIndex ? Color.white :
                                i == exerciseIndex ? Color.white.opacity(0.8) :
                                Color.white.opacity(0.25))
                        .frame(height: 4)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)

            Spacer()

            // Main content
            VStack(spacing: 24) {
                // Icon
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 16)
                        .frame(width: 220, height: 220)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 220, height: 220)
                        .animation(.linear(duration: 0.5), value: progress)

                    VStack(spacing: 4) {
                        Image(systemName: ex.category.icon)
                            .font(.system(size: 42, weight: .light))
                            .foregroundColor(.white)
                        Text("\(remainingSeconds)")
                            .font(.system(size: 56, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        Text("秒")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }

                // Exercise info
                VStack(spacing: 8) {
                    Text(ex.name)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    if !ex.primaryMuscles.isEmpty {
                        Text(ex.primaryMuscles.joined(separator: "・"))
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.85))
                    }

                    if let tip = ex.tips.first {
                        HStack(spacing: 6) {
                            Image(systemName: "lightbulb.fill")
                                .font(.system(size: 11))
                            Text(tip)
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundColor(.yellow.opacity(0.9))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.2))
                        .cornerRadius(10)
                    }

                    // Action buttons: detail + YouTube
                    HStack(spacing: 10) {
                        Button { showExerciseDetail = true } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "info.circle.fill")
                                Text("詳細を見る")
                            }
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.black.opacity(0.25))
                            .cornerRadius(10)
                        }
                        .buttonStyle(.plain)

                        Button { openYouTubeSearch(exercise: ex) } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "play.rectangle.fill")
                                Text("動画を見る")
                            }
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.red.opacity(0.7))
                            .cornerRadius(10)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, 24)
            }

            Spacer()

            // Bottom controls
            VStack(spacing: 12) {
                HStack(spacing: 16) {
                    Button { previousExercise() } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "backward.fill")
                            Text("戻る")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.black.opacity(0.2))
                        .cornerRadius(10)
                    }
                    .buttonStyle(.plain)
                    .disabled(exerciseIndex == 0 && currentSet == 1)
                    .opacity((exerciseIndex == 0 && currentSet == 1) ? 0.4 : 1)

                    Button { skipExercise() } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "forward.fill")
                            Text("スキップ")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.black.opacity(0.2))
                        .cornerRadius(10)
                    }
                    .buttonStyle(.plain)
                }

                Button { advanceExercise() } label: {
                    HStack(spacing: 8) {
                        Image(systemName: isLastExercise ? "checkmark" : "arrow.right")
                        Text(isLastExercise ? "完了" : "次へ")
                            .font(.system(size: 17, weight: .bold))
                    }
                    .foregroundColor(Color(red: 0.1, green: 0.4, blue: 0.35))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
                    .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
            .background(.ultraThinMaterial)
        }
    }

    // MARK: - Completion View
    private var completionView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 72))
                .foregroundColor(.white)

            VStack(spacing: 6) {
                Text("ストレッチ完了！")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                Text("\(routineName) \(sets)セット")
                    .font(.system(size: 15))
                    .foregroundColor(.white.opacity(0.85))
                Text("合計 \(max(1, totalDurationSeconds / 60))分")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }

            Spacer()

            Button {
                saveAndClose()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark")
                    Text("記録して閉じる")
                        .font(.system(size: 17, weight: .bold))
                }
                .foregroundColor(Color(red: 0.1, green: 0.4, blue: 0.35))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
                .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.bottom, 40)
        }
    }

    // MARK: - Helpers
    private var isLastExercise: Bool {
        exerciseIndex == exercises.count - 1
    }

    private func startNextExercise() {
        guard let ex = currentExercise else { return }
        remainingSeconds = ex.defaultDurationSeconds ?? 30
        startTimer()
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            guard !isPaused else { return }
            if remainingSeconds > 0 {
                remainingSeconds -= 1
                totalDurationSeconds += 1
            } else {
                advanceExercise()
            }
        }
    }

    private func advanceExercise() {
        timer?.invalidate()
        if isLastExercise {
            if currentSet < sets {
                currentSet += 1
                exerciseIndex = 0
                startNextExercise()
            } else {
                isFinished = true
            }
        } else {
            exerciseIndex += 1
            startNextExercise()
        }
    }

    private func skipExercise() {
        timer?.invalidate()
        if isLastExercise {
            if currentSet < sets {
                currentSet += 1
                exerciseIndex = 0
                startNextExercise()
            } else {
                isFinished = true
            }
        } else {
            exerciseIndex += 1
            startNextExercise()
        }
    }

    private func previousExercise() {
        guard exerciseIndex > 0 || currentSet > 1 else { return }
        timer?.invalidate()
        if exerciseIndex == 0 && currentSet > 1 {
            currentSet -= 1
            exerciseIndex = exercises.count - 1
        } else {
            exerciseIndex -= 1
        }
        startNextExercise()
    }

    private func saveAndClose() {
        let minutes = max(1, totalDurationSeconds / 60)
        let exerciseNames = exercises.map { $0.name }.joined(separator: "、")
        let notes = "\(routineName): \(exerciseNames) (\(sets)セット)"
        viewModel.addStretchSession(duration: minutes, notes: notes)
        dismiss()
        onFinish()
    }

    private func openYouTubeSearch(exercise: ExerciseInfo) {
        guard let url = YouTubeSearchSupport.resultsURL(query: exercise.youtubeSearchQuery) else { return }
        openURL(url)
    }
}

// MARK: - Stretch Exercise Detail Sheet
struct StretchExerciseDetailSheet: View {
    let exercise: ExerciseInfo
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(exercise.name)
                            .font(.system(size: 24, weight: .bold))
                        Text("\(exercise.category.displayName)・難易度: \(exercise.difficulty.displayName)")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)

                    if !exercise.primaryMuscles.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("対象筋肉")
                                .font(.system(size: 14, weight: .semibold))
                            FlowLayout(spacing: 8) {
                                ForEach(exercise.primaryMuscles + exercise.secondaryMuscles, id: \.self) { muscle in
                                    Text(muscle)
                                        .font(.system(size: 12))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color.mint.opacity(0.15))
                                        .foregroundColor(.mint)
                                        .cornerRadius(8)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("やり方")
                            .font(.system(size: 16, weight: .semibold))

                        ForEach(Array(exercise.instructions.enumerated()), id: \.offset) { idx, step in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(idx + 1)")
                                    .font(.system(size: 12, weight: .bold))
                                    .frame(width: 24, height: 24)
                                    .background(Circle().fill(Color.mint))
                                    .foregroundColor(.white)
                                Text(step)
                                    .font(.system(size: 14))
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer()
                            }
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(12)
                    .padding(.horizontal)

                    if !exercise.tips.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("ポイント")
                                .font(.system(size: 16, weight: .semibold))
                            ForEach(exercise.tips, id: \.self) { tip in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "lightbulb.fill")
                                        .foregroundColor(.yellow)
                                        .font(.caption)
                                    Text(tip)
                                        .font(.system(size: 14))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                        .padding()
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }

                    if !exercise.commonMistakes.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("よくある間違い")
                                .font(.system(size: 16, weight: .semibold))
                            ForEach(exercise.commonMistakes, id: \.self) { mistake in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(.orange)
                                        .font(.caption)
                                    Text(mistake)
                                        .font(.system(size: 14))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                        .padding()
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }

                    if !exercise.breathing.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("呼吸法")
                                .font(.system(size: 16, weight: .semibold))
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "wind")
                                    .foregroundColor(.cyan)
                                    .font(.caption)
                                Text(exercise.breathing)
                                    .font(.system(size: 14))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding()
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }

                    Button {
                        guard let url = YouTubeSearchSupport.resultsURL(query: exercise.youtubeSearchQuery) else { return }
                        openURL(url)
                    } label: {
                        HStack {
                            Image(systemName: "play.rectangle.fill")
                            Text("YouTubeで動画を見る")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                        }
                        .padding()
                        .background(Color.red.opacity(0.15))
                        .foregroundColor(.red)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)

                    Spacer(minLength: 40)
                }
                .padding(.vertical)
            }
            .navigationTitle("エクササイズ詳細")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完了") { dismiss() }
                }
            }
        }
    }
}
