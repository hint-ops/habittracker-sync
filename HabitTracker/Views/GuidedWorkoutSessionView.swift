import SwiftUI
import AVFoundation
#if canImport(ActivityKit)
import ActivityKit
#endif

// MARK: - Guided Workout Session
/// プラン開始ボタンから起動される、自動タイマー付きトレーニング進行画面。
/// 各エクササイズ・各セットを順に案内し、セット間のレストタイマーを自動で動かす。
struct GuidedWorkoutSessionView: View {
    let plan: WorkoutPlan
    @ObservedObject var viewModel: WorkoutViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase

    @State private var exerciseIndex: Int = 0
    @State private var setIndex: Int = 0
    /// 現在の状態: 動作中 / レスト中 / 完了
    @State private var phase: Phase = .review
    @State private var remaining: Int = 0
    @State private var elapsed: Int = 0          // 動作経過秒
    @State private var totalElapsed: Int = 0     // 全体経過秒
    @State private var timer: Timer? = nil
    @State private var sessionRating: Int = 4
    @State private var notes: String = ""
    @State private var showFinishSheet = false
    @State private var completedSets: [(exerciseId: String, setNumber: Int)] = []
    @State private var isPaused: Bool = false
    @State private var countdown: Int = 3

    // MARK: - Date-based timer state for background support
    @State private var sessionStartDate: Date? = nil
    @State private var workStartDate: Date? = nil
    @State private var restEndDate: Date? = nil
    @State private var pausedDuration: TimeInterval = 0
    @State private var pausedStartDate: Date? = nil

    enum Phase: String, CaseIterable { case review, ready, work, rest, done }
    @State private var selectedExerciseForReview: WorkoutExercise? = nil
    @State private var showExerciseDetail = false

    private var currentExercise: WorkoutExercise? {
        guard exerciseIndex < plan.exercises.count else { return nil }
        return plan.exercises[exerciseIndex]
    }
    private var currentExerciseInfo: ExerciseInfo? {
        guard let ex = currentExercise else { return nil }
        return ExerciseLibrary.all.first { $0.name == ex.name }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: backgroundGradient,
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()

                switch phase {
                case .review:
                    reviewView
                case .ready:
                    readyView
                case .done:
                    completionView
                case .work, .rest:
                    activeView
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { confirmExit() } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.white)
                            .padding(8)
                            .background(Circle().fill(Color.black.opacity(0.25)))
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text(plan.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Text(elapsedString)
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Capsule().fill(Color.black.opacity(0.25)))
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .sheet(isPresented: $showFinishSheet) {
                finishSheet
            }
        }
        .onAppear {
            restoreTimerStateIfNeeded()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background {
                saveTimerState()
            } else if newPhase == .active {
                restoreTimerState()
            }
        }
        .onDisappear {
            timer?.invalidate()
            endLiveActivity()
        }
    }

    // MARK: - Review View (Pre-workout checklist)
    private var reviewView: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 8) {
                Text(plan.name)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)

                if plan.exercises.isEmpty {
                    Text("エクササイズが設定されていません")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.8))
                } else {
                    Text("\(plan.exercises.count)種目・全\(plan.exercises.reduce(0) { $0 + $1.sets })セット")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(.top, 16)

            // Empty state or exercise list
            if plan.exercises.isEmpty {
                Spacer()

                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.white.opacity(0.6))

                    Text("プランにエクササイズがありません")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)

                    Text("プランを編集してエクササイズを追加してください")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)

                    Button { dismiss() } label: {
                        Text("閉じる")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(red: 0.1, green: 0.4, blue: 0.85))
                            .padding(.horizontal, 32)
                            .padding(.vertical, 12)
                            .background(Color.white)
                            .cornerRadius(12)
                    }
                    .padding(.top, 8)
                }

                Spacer()
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(Array(plan.exercises.enumerated()), id: \.offset) { idx, ex in
                            ExerciseReviewCard(
                                index: idx + 1,
                                exercise: ex,
                                info: ExerciseLibrary.all.first { $0.name == ex.name },
                                onTap: { selectedExerciseForReview = ex; showExerciseDetail = true },
                                onVideo: { openYouTubeSearch(exerciseName: ex.name, info: ExerciseLibrary.all.first { $0.name == ex.name }) }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                }

                // Bottom action bar
                VStack(spacing: 12) {
                    Button { phase = .ready } label: {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("このプランで開始")
                                .font(.system(size: 17, weight: .heavy))
                        }
                        .foregroundColor(Color(red: 0.1, green: 0.4, blue: 0.85))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
                        .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(.ultraThinMaterial)
            }
        }
        .sheet(isPresented: $showExerciseDetail) {
            if let ex = selectedExerciseForReview,
               let info = ExerciseLibrary.all.first(where: { $0.name == ex.name }) {
                ExerciseDetailSheet(exercise: ex, info: info)
            }
        }
    }

    private func openYouTubeSearch(exerciseName: String, info: ExerciseInfo?) {
        let q = info?.youtubeSearchQuery ?? "\(exerciseName) フォーム"
        guard let url = YouTubeSearchSupport.resultsURL(query: q) else { return }
        openURL(url)
    }

    // MARK: - Ready View (Start Screen)
    private var readyView: some View {
        VStack(spacing: 24) {
            Spacer()

            // Countdown display
            if countdown > 0 {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 12)
                        .frame(width: 200, height: 200)
                    Circle()
                        .trim(from: 0, to: Double(4 - countdown) / 3.0)
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 200, height: 200)
                    Text("\(countdown)")
                        .font(.system(size: 80, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                }
                .onAppear { startCountdown() }
            } else {
                // カウントダウン直後は startSession() で即ワーク画面へ遷移（この領域はほぼ表示されない）
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(.white)
                    .scaleEffect(1.4)
                    .accessibilityLabel("セッションを開始しています")
            }

            Spacer()

            // Plan preview
            VStack(alignment: .leading, spacing: 12) {
                Text("本日のメニュー").font(.system(size: 13, weight: .semibold)).foregroundColor(.white.opacity(0.85))
                ForEach(plan.exercises.prefix(3), id: \.name) { ex in
                    HStack {
                        Circle().fill(Color.white.opacity(0.3)).frame(width: 6, height: 6)
                        Text(ex.name).font(.system(size: 14)).foregroundColor(.white)
                        Spacer()
                        Text("\(ex.sets)セット").font(.system(size: 12)).foregroundColor(.white.opacity(0.7))
                    }
                }
                if plan.exercises.count > 3 {
                    Text("+ \(plan.exercises.count - 3) 種目").font(.system(size: 12)).foregroundColor(.white.opacity(0.6))
                }
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 14).fill(Color.black.opacity(0.2)))
            .padding(.horizontal, 24)

            Spacer(minLength: 40)
        }
    }

    // MARK: - Active View
    private var activeView: some View {
        VStack(spacing: 0) {
            // Progress bar (exercises)
            HStack(spacing: 4) {
                ForEach(plan.exercises.indices, id: \.self) { i in
                    Capsule()
                        .fill(i < exerciseIndex ? Color.white :
                              i == exerciseIndex ? Color.white.opacity(0.7) :
                              Color.white.opacity(0.25))
                        .frame(height: 4)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)

            ScrollView {
                VStack(spacing: 20) {
                    // Exercise header
                    if let ex = currentExercise {
                        VStack(spacing: 6) {
                            Text("種目 \(exerciseIndex + 1) / \(plan.exercises.count)")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white.opacity(0.85))
                            Text(ex.name)
                                .font(.system(size: 28, weight: .heavy))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 16)
                            Text("\(ex.category.displayName)")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .padding(.top, 8)
                    }

                    // Big timer / phase indicator
                    timerDial
                        .padding(.vertical, 8)

                    // Set tracker
                    setTracker

                    // Action buttons
                    actionButtons

                    // Exercise instructions (collapsible)
                    if let info = currentExerciseInfo {
                        instructionsCard(info)
                    }

                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
            }
        }
    }

    // MARK: - Timer Dial
    private var timerDial: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.2), lineWidth: 14)
            Circle()
                .trim(from: 0, to: dialProgress)
                .stroke(Color.white,
                        style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: dialProgress)
            VStack(spacing: 4) {
                Text(phaseLabel)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white.opacity(0.85))
                Text(timerText)
                    .font(.system(size: 56, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .monospacedDigit()
                if phase == .work, let ex = currentExercise {
                    Text(ex.duration ?? 0 > 0 ? "目標 \(ex.duration!)秒" : "\(ex.reps)レップ目標")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
        .frame(width: 240, height: 240)
    }

    private var dialProgress: Double {
        guard let ex = currentExercise else { return 0 }
        switch phase {
        case .review, .ready:
            return 0
        case .rest:
            let total = max(1, ex.restSeconds)
            return 1.0 - Double(remaining) / Double(total)
        case .work:
            if let dur = ex.duration, dur > 0 {
                return min(1.0, Double(elapsed) / Double(dur))
            } else {
                return 0
            }
        case .done:
            return 1.0
        }
    }

    private var phaseLabel: String {
        switch phase {
        case .review: return "PREVIEW"
        case .ready: return "READY"
        case .work: return isPaused ? "PAUSED" : "TRAIN"
        case .rest: return isPaused ? "PAUSED" : "REST"
        case .done: return "DONE"
        }
    }

    private var timerText: String {
        switch phase {
        case .review:
            return "PREP"
        case .ready:
            return "--:--"
        case .work:
            if let dur = currentExercise?.duration, dur > 0 {
                let r = max(0, dur - elapsed)
                return formatTime(r)
            }
            return formatTime(elapsed)
        case .rest:
            return formatTime(remaining)
        case .done:
            return formatTime(totalElapsed)
        }
    }

    // MARK: - Set Tracker
    private var setTracker: some View {
        Group {
            if let ex = currentExercise {
                VStack(spacing: 10) {
                    HStack(spacing: 6) {
                        ForEach(0..<ex.sets, id: \.self) { i in
                            Circle()
                                .fill(i < setIndex ? Color.white :
                                      i == setIndex ? Color.yellow : Color.white.opacity(0.3))
                                .frame(width: 14, height: 14)
                                .overlay(
                                    i == setIndex ?
                                        Circle().stroke(Color.white, lineWidth: 2) : nil
                                )
                        }
                    }
                    Text("セット \(min(setIndex + 1, ex.sets)) / \(ex.sets)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white.opacity(0.85))
                }
            }
        }
    }

    // MARK: - Action Buttons
    private var actionButtons: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                // Skip exercise
                Button { skipExercise() } label: {
                    Label("スキップ", systemImage: "forward.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .foregroundColor(.white)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(20)
                }

                Spacer()

                // Pause button (for both work and rest)
                Button { togglePause() } label: {
                    Image(systemName: isPaused ? "play.fill" : "pause.fill")
                        .font(.system(size: 16, weight: .bold))
                        .frame(width: 44, height: 44)
                        .foregroundColor(.white)
                        .background(Circle().fill(isPaused ? Color.green.opacity(0.8) : Color.white.opacity(0.2)))
                }

                if phase == .rest {
                    Button { adjustRest(-15) } label: {
                        Text("-15s")
                            .font(.system(size: 13, weight: .bold))
                            .padding(.horizontal, 12).padding(.vertical, 10)
                            .foregroundColor(.white)
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(20)
                    }
                    Button { adjustRest(15) } label: {
                        Text("+15s")
                            .font(.system(size: 13, weight: .bold))
                            .padding(.horizontal, 12).padding(.vertical, 10)
                            .foregroundColor(.white)
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(20)
                    }
                }
            }

            // Primary button
            Button { primaryAction() } label: {
                HStack {
                    Image(systemName: primaryIcon)
                        .font(.system(size: 18, weight: .bold))
                    Text(primaryLabel)
                        .font(.system(size: 17, weight: .heavy))
                }
                .foregroundColor(primaryFg)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white)
                )
                .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
            }
        }
        .padding(.top, 4)
    }

    private var primaryFg: Color {
        switch phase {
        case .review: return .white
        case .ready: return Color(red: 0.2, green: 0.5, blue: 0.9)
        case .work: return Color(red: 0.1, green: 0.45, blue: 0.85)
        case .rest: return Color(red: 0.85, green: 0.4, blue: 0.1)
        case .done: return .green
        }
    }
    private var primaryIcon: String {
        switch phase {
        case .review: return "chevron.right"
        case .ready: return "play.fill"
        case .work: return "checkmark.circle.fill"
        case .rest: return "forward.end.fill"
        case .done: return "flag.checkered"
        }
    }
    private var primaryLabel: String {
        switch phase {
        case .review: return "準備OK"
        case .ready: return "スタート"
        case .work: return "セット完了"
        case .rest: return "次のセットへ"
        case .done: return "終了"
        }
    }

    private func primaryAction() {
        switch phase {
        case .review: phase = .ready
        case .ready: startSession()
        case .work: completeSet()
        case .rest: skipRest()
        case .done: showFinishSheet = true
        }
    }

    // MARK: - Instructions Card
    private func instructionsCard(_ info: ExerciseInfo) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            // やり方
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "list.number").foregroundColor(.white)
                    Text("やり方").font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                }
                ForEach(Array(info.instructions.enumerated()), id: \.offset) { idx, step in
                    HStack(alignment: .top, spacing: 8) {
                        Text("\(idx + 1)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(primaryFg)
                            .frame(width: 18, height: 18)
                            .background(Circle().fill(Color.white))
                        Text(step)
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.95))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }

            // ポイント
            if !info.tips.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: "lightbulb.fill").foregroundColor(.yellow)
                        Text("ポイント").font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                    }
                    ForEach(info.tips, id: \.self) { tip in
                        HStack(alignment: .top, spacing: 8) {
                            Text("✓")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.yellow)
                            Text(tip)
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.95))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }

            // よくある間違い
            if !info.commonMistakes.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill").foregroundColor(.orange)
                        Text("よくある間違い").font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                    }
                    ForEach(info.commonMistakes, id: \.self) { mistake in
                        HStack(alignment: .top, spacing: 8) {
                            Text("✗")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.orange)
                            Text(mistake)
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.95))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }

            // 呼吸法
            if !info.breathing.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: "wind").foregroundColor(.cyan)
                        Text("呼吸法").font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                    }
                    HStack(alignment: .top, spacing: 8) {
                        Text(info.breathing)
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.95))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.black.opacity(0.2))
        )
    }

    // MARK: - Completion View
    private var completionView: some View {
        ScrollView {
            VStack(spacing: 24) {
                Spacer(minLength: 40)
                Image(systemName: "trophy.fill")
                    .font(.system(size: 72))
                    .foregroundColor(.yellow)
                    .shadow(color: .yellow.opacity(0.5), radius: 20)
                Text("お疲れ様でした！")
                    .font(.system(size: 28, weight: .heavy))
                    .foregroundColor(.white)
                Text("プラン「\(plan.name)」を完了しました")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.9))

                HStack(spacing: 20) {
                    statBlock("時間", "\(totalElapsed / 60)分")
                    statBlock("種目", "\(plan.exercises.count)")
                    statBlock("セット", "\(completedSets.count)")
                }
                .padding(.top, 12)

                VStack(spacing: 12) {
                    Text("セッションの評価").font(.system(size: 13, weight: .semibold)).foregroundColor(.white)
                    HStack(spacing: 8) {
                        ForEach(1...5, id: \.self) { star in
                            Button { sessionRating = star } label: {
                                Image(systemName: star <= sessionRating ? "star.fill" : "star")
                                    .font(.system(size: 28))
                                    .foregroundColor(.yellow)
                            }
                        }
                    }
                }
                .padding(20)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.black.opacity(0.2)))
                .padding(.horizontal, 16)

                Button { saveAndDismiss() } label: {
                    Label("記録して終了", systemImage: "checkmark.circle.fill")
                        .font(.system(size: 17, weight: .heavy))
                        .foregroundColor(.green)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
                }
                .padding(.horizontal, 16)
                Spacer(minLength: 40)
            }
        }
    }

    private func statBlock(_ label: String, _ value: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.system(size: 24, weight: .heavy, design: .rounded)).foregroundColor(.white)
            Text(label).font(.system(size: 11)).foregroundColor(.white.opacity(0.85))
        }
        .frame(width: 80, height: 70)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.black.opacity(0.2)))
    }

    // MARK: - Finish Sheet
    private var finishSheet: some View {
        NavigationStack {
            Form {
                Section("セッション") {
                    HStack { Text("プラン"); Spacer(); Text(plan.name).foregroundColor(.secondary) }
                    HStack { Text("時間"); Spacer(); Text("\(totalElapsed / 60)分").foregroundColor(.secondary) }
                    HStack { Text("セット"); Spacer(); Text("\(completedSets.count)").foregroundColor(.secondary) }
                }
                Section("評価") {
                    Picker("評価", selection: $sessionRating) {
                        ForEach(1...5, id: \.self) { Text("\($0) ★").tag($0) }
                    }.pickerStyle(.segmented)
                }
                Section("メモ") {
                    TextField("感想など", text: $notes, axis: .vertical).lineLimit(2...5)
                }
            }
            .navigationTitle("セッション保存")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { saveAndDismiss() }.fontWeight(.bold)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { showFinishSheet = false }
                }
            }
        }
    }

    // MARK: - Logic

    private func startCountdown() {
        timer?.invalidate()
        countdown = 3
        let t = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if countdown > 1 {
                countdown -= 1
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            } else {
                timer?.invalidate()
                timer = nil
                countdown = 0
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                startSession()
            }
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func startSession() {
        if !viewModel.isWorkoutSessionActive {
            viewModel.startWorkoutSession(plan: plan)
        }
        sessionStartDate = Date()
        pausedDuration = 0
        phase = .work
        isPaused = false
        startWorkPhase()
        timer?.invalidate()
        let t = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            tick()
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
        startLiveActivity()
    }

    private func togglePause() {
        isPaused.toggle()
        if isPaused {
            timer?.invalidate()
            pausedStartDate = Date()
        } else {
            let pauseInterval = Date().timeIntervalSince(pausedStartDate ?? Date())
            pausedDuration += pauseInterval
            if let ws = workStartDate {
                workStartDate = ws.addingTimeInterval(pauseInterval)
            }
            if let re = restEndDate {
                restEndDate = re.addingTimeInterval(pauseInterval)
            }
            let t = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                tick()
            }
            RunLoop.main.add(t, forMode: .common)
            timer = t
            updateLiveActivity()
        }
    }

    private func tick() {
        guard !isPaused else { return }
        let now = Date()
        if let start = sessionStartDate {
            totalElapsed = max(0, Int(now.timeIntervalSince(start) - pausedDuration))
        }
        switch phase {
        case .review, .ready:
            break
        case .work:
            if let start = workStartDate {
                elapsed = max(0, Int(now.timeIntervalSince(start) - pausedDuration))
            }
            if let dur = currentExercise?.duration, dur > 0, elapsed >= dur {
                completeSet()
            }
        case .rest:
            if let end = restEndDate {
                remaining = max(0, Int(end.timeIntervalSince(now)))
                if remaining <= 3 && remaining > 0 {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                }
                if remaining == 0 {
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    AudioServicesPlaySystemSound(1005)
                    advanceAfterRest()
                }
            }
        case .done:
            break
        }
        updateLiveActivity()
    }

    private func startWorkPhase() {
        elapsed = 0
        workStartDate = Date()
        phase = .work
    }

    private func completeSet() {
        guard let ex = currentExercise else { return }
        completedSets.append((ex.name, setIndex + 1))
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        // 最終セットなら次の種目へ (レストなし)、それ以外はレストへ
        if setIndex + 1 >= ex.sets {
            advanceExercise()
        } else {
            startRestPhase()
        }
    }

    private func startRestPhase() {
        guard let ex = currentExercise else { return }
        restEndDate = Date().addingTimeInterval(Double(ex.restSeconds))
        remaining = ex.restSeconds
        phase = .rest
    }

    private func skipRest() {
        remaining = 0
        advanceAfterRest()
    }

    private func adjustRest(_ delta: Int) {
        let newRemaining = max(0, remaining + delta)
        let diff = newRemaining - remaining
        if diff != 0, let end = restEndDate {
            restEndDate = end.addingTimeInterval(TimeInterval(diff))
        }
        remaining = newRemaining
    }

    private func advanceAfterRest() {
        setIndex += 1
        startWorkPhase()
    }

    private func advanceExercise() {
        exerciseIndex += 1
        setIndex = 0
        if exerciseIndex >= plan.exercises.count {
            phase = .done
            timer?.invalidate()
            endLiveActivity()
        } else {
            startWorkPhase()
        }
    }

    private func skipExercise() {
        advanceExercise()
    }

    private func confirmExit() {
        viewModel.cancelWorkoutSession()
        timer?.invalidate()
        endLiveActivity()
        clearTimerState()
        dismiss()
    }

    private func saveAndDismiss() {
        var logged: [LoggedExercise] = []
        for (idx, ex) in plan.exercises.enumerated() {
            let setsCount = completedSets.filter { $0.exerciseId == ex.name }.count
            guard setsCount > 0 else { continue }
            let sets = (0..<setsCount).map { _ in
                ExerciseSet(reps: ex.reps, weight: ex.weight ?? 0, isCompleted: true)
            }
            let logEx = LoggedExercise(
                exerciseId: UUID(),
                name: ex.name,
                sets: sets
            )
            logged.append(logEx)
            _ = idx
        }
        viewModel.currentSessionExercises = logged
        viewModel.finishWorkoutSession(rating: sessionRating, notes: notes)
        timer?.invalidate()
        endLiveActivity()
        clearTimerState()
        dismiss()
    }

    // MARK: - Helpers
    private func formatTime(_ s: Int) -> String {
        let m = s / 60, sec = s % 60
        return String(format: "%d:%02d", m, sec)
    }

    private var elapsedString: String { formatTime(totalElapsed) }

    // MARK: - Background Timer Persistence

    private var defaults: UserDefaults { UserDefaults.standard }
    private var timerKeyPrefix: String { "guided_workout_timer_" }

    private func saveTimerState() {
        guard phase == .work || phase == .rest else { return }
        defaults.set(restEndDate?.timeIntervalSince1970, forKey: timerKeyPrefix + "restEndDate")
        defaults.set(workStartDate?.timeIntervalSince1970, forKey: timerKeyPrefix + "workStartDate")
        defaults.set(sessionStartDate?.timeIntervalSince1970, forKey: timerKeyPrefix + "sessionStartDate")
        defaults.set(pausedDuration, forKey: timerKeyPrefix + "pausedDuration")
        defaults.set(isPaused, forKey: timerKeyPrefix + "isPaused")
        defaults.set(exerciseIndex, forKey: timerKeyPrefix + "exerciseIndex")
        defaults.set(setIndex, forKey: timerKeyPrefix + "setIndex")
        defaults.set(phase.rawValue, forKey: timerKeyPrefix + "phase")
        defaults.set(totalElapsed, forKey: timerKeyPrefix + "totalElapsed")
        defaults.set(elapsed, forKey: timerKeyPrefix + "elapsed")
        defaults.set(remaining, forKey: timerKeyPrefix + "remaining")
        defaults.set(plan.id.uuidString, forKey: timerKeyPrefix + "planId")
    }

    private func restoreTimerState() {
        tick()
    }

    private func restoreTimerStateIfNeeded() {
        let savedPlanId = defaults.string(forKey: timerKeyPrefix + "planId")
        guard savedPlanId == plan.id.uuidString else {
            clearTimerState()
            return
        }
        guard let rawPhase = defaults.string(forKey: timerKeyPrefix + "phase"),
              let savedPhase = Phase(rawValue: rawPhase),
              savedPhase == .work || savedPhase == .rest else {
            clearTimerState()
            return
        }
        if let restEnd = defaults.object(forKey: timerKeyPrefix + "restEndDate") as? Double {
            restEndDate = Date(timeIntervalSince1970: restEnd)
        }
        if let workStart = defaults.object(forKey: timerKeyPrefix + "workStartDate") as? Double {
            workStartDate = Date(timeIntervalSince1970: workStart)
        }
        if let sessionStart = defaults.object(forKey: timerKeyPrefix + "sessionStartDate") as? Double {
            sessionStartDate = Date(timeIntervalSince1970: sessionStart)
        }
        pausedDuration = defaults.double(forKey: timerKeyPrefix + "pausedDuration")
        isPaused = defaults.bool(forKey: timerKeyPrefix + "isPaused")
        exerciseIndex = defaults.integer(forKey: timerKeyPrefix + "exerciseIndex")
        setIndex = defaults.integer(forKey: timerKeyPrefix + "setIndex")
        phase = savedPhase
        totalElapsed = defaults.integer(forKey: timerKeyPrefix + "totalElapsed")
        elapsed = defaults.integer(forKey: timerKeyPrefix + "elapsed")
        remaining = defaults.integer(forKey: timerKeyPrefix + "remaining")
        if !isPaused {
            let t = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                self.tick()
            }
            RunLoop.main.add(t, forMode: .common)
            timer = t
        }
    }

    private func clearTimerState() {
        defaults.removeObject(forKey: timerKeyPrefix + "restEndDate")
        defaults.removeObject(forKey: timerKeyPrefix + "workStartDate")
        defaults.removeObject(forKey: timerKeyPrefix + "sessionStartDate")
        defaults.removeObject(forKey: timerKeyPrefix + "pausedDuration")
        defaults.removeObject(forKey: timerKeyPrefix + "isPaused")
        defaults.removeObject(forKey: timerKeyPrefix + "exerciseIndex")
        defaults.removeObject(forKey: timerKeyPrefix + "setIndex")
        defaults.removeObject(forKey: timerKeyPrefix + "phase")
        defaults.removeObject(forKey: timerKeyPrefix + "totalElapsed")
        defaults.removeObject(forKey: timerKeyPrefix + "elapsed")
        defaults.removeObject(forKey: timerKeyPrefix + "remaining")
        defaults.removeObject(forKey: timerKeyPrefix + "planId")
    }

    // MARK: - Live Activity

    private func startLiveActivity() {
        #if canImport(ActivityKit)
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = WorkoutTimerAttributes(planName: plan.name)
        let state = WorkoutTimerAttributes.ContentState(
            remainingSeconds: remaining,
            totalSeconds: currentExercise?.restSeconds ?? 60,
            phase: phase.rawValue,
            exerciseName: currentExercise?.name ?? "",
            setNumber: setIndex + 1,
            totalSets: currentExercise?.sets ?? 1,
            isPaused: isPaused
        )
        do {
            let activity = try Activity.request(attributes: attributes, contentState: state, pushType: nil)
            print("Started Live Activity \(activity.id)")
        } catch {
            print("Error starting Live Activity: \(error)")
        }
        #endif
    }

    private func updateLiveActivity() {
        #if canImport(ActivityKit)
        Task {
            let state = WorkoutTimerAttributes.ContentState(
                remainingSeconds: remaining,
                totalSeconds: currentExercise?.restSeconds ?? 60,
                phase: phase.rawValue,
                exerciseName: currentExercise?.name ?? "",
                setNumber: setIndex + 1,
                totalSets: currentExercise?.sets ?? 1,
                isPaused: isPaused
            )
            for activity in Activity<WorkoutTimerAttributes>.activities {
                await activity.update(using: state)
            }
        }
        #endif
    }

    private func endLiveActivity() {
        #if canImport(ActivityKit)
        Task {
            for activity in Activity<WorkoutTimerAttributes>.activities {
                await activity.end(using: nil, dismissalPolicy: .immediate)
            }
        }
        #endif
    }

    private var backgroundGradient: [Color] {
        switch phase {
        case .review:
            return [Color(red: 0.15, green: 0.25, blue: 0.45), Color(red: 0.35, green: 0.25, blue: 0.55)]
        case .ready:
            return [Color(red: 0.2, green: 0.3, blue: 0.5), Color(red: 0.4, green: 0.3, blue: 0.6)]
        case .work:
            return isPaused
                ? [Color(red: 0.5, green: 0.5, blue: 0.5), Color(red: 0.6, green: 0.6, blue: 0.6)]
                : [Color(red: 0.1, green: 0.4, blue: 0.85), Color(red: 0.5, green: 0.2, blue: 0.7)]
        case .rest:
            return isPaused
                ? [Color(red: 0.5, green: 0.5, blue: 0.5), Color(red: 0.6, green: 0.6, blue: 0.6)]
                : [Color(red: 0.85, green: 0.4, blue: 0.1), Color(red: 0.95, green: 0.6, blue: 0.25)]
        case .done:
            return [Color(red: 0.15, green: 0.55, blue: 0.3), Color(red: 0.3, green: 0.7, blue: 0.5)]
        }
    }
}

// MARK: - Exercise Review Card (for pre-workout checklist)
struct ExerciseReviewCard: View {
    let index: Int
    let exercise: WorkoutExercise
    let info: ExerciseInfo?
    let onTap: () -> Void
    let onVideo: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 36, height: 36)
                    Text("\(index)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)

                    HStack(spacing: 8) {
                        Label("\(exercise.sets)セット", systemImage: "number.circle")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.8))
                        if exercise.reps > 0 {
                            Label("\(exercise.reps)回", systemImage: "arrow.clockwise")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.8))
                        }
                        if let weight = exercise.weight, weight > 0 {
                            Label("\(Int(weight))kg", systemImage: "dumbbell")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.6))
            }
            .contentShape(Rectangle())
            .onTapGesture { onTap() }

            Button(action: onVideo) {
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.white.opacity(0.9))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.1))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
    }
}

// MARK: - Exercise Detail Sheet
struct ExerciseDetailSheet: View {
    let exercise: WorkoutExercise
    let info: ExerciseInfo
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text(exercise.name)
                            .font(.system(size: 24, weight: .bold))
                        Text("\(exercise.category.displayName)・難易度: \(info.difficulty.displayName)")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)

                    // Target muscles
                    if !info.primaryMuscles.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("対象筋肉")
                                .font(.system(size: 14, weight: .semibold))
                            FlowLayout(spacing: 8) {
                                ForEach(info.primaryMuscles + info.secondaryMuscles, id: \.self) { muscle in
                                    Text(muscle)
                                        .font(.system(size: 12))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color.blue.opacity(0.15))
                                        .foregroundColor(.blue)
                                        .cornerRadius(8)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Instructions
                    VStack(alignment: .leading, spacing: 12) {
                        Text("やり方")
                            .font(.system(size: 16, weight: .semibold))

                        ForEach(Array(info.instructions.enumerated()), id: \.offset) { idx, step in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(idx + 1)")
                                    .font(.system(size: 12, weight: .bold))
                                    .frame(width: 24, height: 24)
                                    .background(Circle().fill(Color.blue))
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

                    // Tips
                    if !info.tips.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("ポイント")
                                .font(.system(size: 16, weight: .semibold))
                            ForEach(info.tips, id: \.self) { tip in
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

                    // Common mistakes
                    if !info.commonMistakes.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("よくある間違い")
                                .font(.system(size: 16, weight: .semibold))
                            ForEach(info.commonMistakes, id: \.self) { mistake in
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

                    // Video link
                    Button {
                        guard let url = YouTubeSearchSupport.resultsURL(query: info.youtubeSearchQuery) else { return }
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

                    // Current settings
                    VStack(alignment: .leading, spacing: 12) {
                        Text("このプランでの設定")
                            .font(.system(size: 16, weight: .semibold))
                        HStack(spacing: 16) {
                            SettingBadge(icon: "number.circle", value: "\(exercise.sets)", label: "セット")
                            SettingBadge(icon: "arrow.clockwise", value: "\(exercise.reps)", label: "回数")
                            if let weight = exercise.weight, weight > 0 {
                                SettingBadge(icon: "dumbbell", value: "\(Int(weight))", label: "kg")
                            }
                            if exercise.restSeconds > 0 {
                                SettingBadge(icon: "timer", value: "\(exercise.restSeconds)s", label: "レスト")
                            }
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(12)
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

// MARK: - Setting Badge
struct SettingBadge: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.blue)
            Text(value)
                .font(.system(size: 16, weight: .bold))
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.blue.opacity(0.1))
        .cornerRadius(10)
    }
}

