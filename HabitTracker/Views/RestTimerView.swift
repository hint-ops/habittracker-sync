import SwiftUI
import AVFoundation

// MARK: - Rest Timer (セット間のレスト)
struct RestTimerView: View {
    let defaultSeconds: Int
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    @State private var totalSeconds: Int
    @State private var remaining: Int
    @State private var isRunning: Bool = false
    @State private var timer: Timer? = nil

    @State private var endDate: Date? = nil
    @State private var pausedStartDate: Date? = nil
    @State private var pausedDuration: TimeInterval = 0

    private let defaults = UserDefaults.standard
    private let keyPrefix = "rest_timer_"

    // Quick presets
    private let presets = [30, 45, 60, 90, 120, 180]

    init(defaultSeconds: Int) {
        self.defaultSeconds = defaultSeconds
        _totalSeconds = State(initialValue: defaultSeconds)
        _remaining = State(initialValue: defaultSeconds)
    }

    private var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        if let end = endDate, isRunning {
            let left = max(0, end.timeIntervalSince(Date()) - pausedDuration)
            return 1.0 - left / Double(totalSeconds)
        }
        return 1.0 - Double(remaining) / Double(totalSeconds)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Spacer()

                // Big dial
                ZStack {
                    Circle()
                        .stroke(Color(.tertiarySystemGroupedBackground), lineWidth: 20)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            LinearGradient(colors: [.turquoise, .blue],
                                           startPoint: .topLeading, endPoint: .bottomTrailing),
                            style: StrokeStyle(lineWidth: 20, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 1), value: progress)
                    VStack(spacing: 4) {
                        Text(timeString)
                            .font(.system(size: 64, weight: .bold, design: .rounded))
                            .monospacedDigit()
                        Text(isRunning ? "レスト中" : "待機中")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }
                }
                .frame(width: 240, height: 240)

                // Preset chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(presets, id: \.self) { s in
                            Button {
                                setDuration(s)
                            } label: {
                                Text("\(s)秒")
                                    .font(.system(size: 13, weight: .semibold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .foregroundColor(totalSeconds == s ? .white : .primary)
                                    .background(totalSeconds == s ? Color.turquoise : Color(.tertiarySystemGroupedBackground))
                                    .cornerRadius(12)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }

                // Adjust buttons
                HStack(spacing: 14) {
                    Button { adjust(-10) } label: {
                        Label("-10", systemImage: "minus.circle.fill").labelStyle(.iconOnly)
                            .font(.system(size: 32))
                            .foregroundColor(.secondary)
                    }
                    Button { toggle() } label: {
                        Image(systemName: isRunning ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 72))
                            .foregroundStyle(LinearGradient(colors: [.turquoise, .blue],
                                                            startPoint: .topLeading, endPoint: .bottomTrailing))
                    }
                    Button { adjust(10) } label: {
                        Label("+10", systemImage: "plus.circle.fill").labelStyle(.iconOnly)
                            .font(.system(size: 32))
                            .foregroundColor(.secondary)
                    }
                }

                Button(role: .destructive) { reset() } label: {
                    Label("リセット", systemImage: "arrow.counterclockwise")
                        .font(.system(size: 14, weight: .semibold))
                }
                .buttonStyle(.bordered)

                Spacer()
            }
            .navigationTitle("レストタイマー")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") {
                        timer?.invalidate()
                        clearTimerState()
                        dismiss()
                    }
                }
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
            clearTimerState()
        }
    }

    private var timeString: String {
        let m = remaining / 60
        let s = remaining % 60
        return String(format: "%d:%02d", m, s)
    }

    private func toggle() {
        if isRunning { pause() } else { start() }
    }

    private func start() {
        if remaining == 0 { remaining = totalSeconds }
        isRunning = true
        endDate = Date().addingTimeInterval(Double(remaining))
        pausedDuration = 0
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            let now = Date()
            if let end = endDate {
                let left = max(0, Int(end.timeIntervalSince(now) - pausedDuration))
                remaining = left
                if left <= 3 && left > 0 {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                }
                if left == 0 {
                    isRunning = false
                    timer?.invalidate()
                    endDate = nil
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    AudioServicesPlaySystemSound(1005)
                }
            }
        }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    private func pause() {
        isRunning = false
        timer?.invalidate()
        pausedStartDate = Date()
    }

    private func resume() {
        if let pausedStart = pausedStartDate {
            let interval = Date().timeIntervalSince(pausedStart)
            pausedDuration += interval
            endDate = endDate?.addingTimeInterval(interval)
        }
        start()
    }

    private func reset() {
        pause()
        remaining = totalSeconds
        endDate = nil
        pausedDuration = 0
    }

    private func adjust(_ d: Int) {
        let new = max(0, remaining + d)
        let diff = new - remaining
        if diff != 0, let end = endDate {
            endDate = end.addingTimeInterval(TimeInterval(diff))
        }
        remaining = new
    }

    private func setDuration(_ s: Int) {
        pause()
        totalSeconds = s
        remaining = s
        endDate = nil
        pausedDuration = 0
    }

    // MARK: - Background Timer Persistence

    private func saveTimerState() {
        guard isRunning else { return }
        defaults.set(endDate?.timeIntervalSince1970, forKey: keyPrefix + "endDate")
        defaults.set(totalSeconds, forKey: keyPrefix + "totalSeconds")
        defaults.set(remaining, forKey: keyPrefix + "remaining")
        defaults.set(isRunning, forKey: keyPrefix + "isRunning")
        defaults.set(pausedDuration, forKey: keyPrefix + "pausedDuration")
    }

    private func restoreTimerState() {
        guard isRunning else { return }
        if let end = endDate {
            let left = max(0, Int(end.timeIntervalSince(Date()) - pausedDuration))
            remaining = left
            if left == 0 {
                isRunning = false
                timer?.invalidate()
                endDate = nil
            }
        }
    }

    private func restoreTimerStateIfNeeded() {
        guard defaults.object(forKey: keyPrefix + "isRunning") != nil else { return }
        guard defaults.bool(forKey: keyPrefix + "isRunning") else {
            clearTimerState()
            return
        }
        if let endTimestamp = defaults.object(forKey: keyPrefix + "endDate") as? Double {
            endDate = Date(timeIntervalSince1970: endTimestamp)
        }
        totalSeconds = defaults.integer(forKey: keyPrefix + "totalSeconds")
        remaining = defaults.integer(forKey: keyPrefix + "remaining")
        pausedDuration = defaults.double(forKey: keyPrefix + "pausedDuration")
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            let now = Date()
            if let end = self.endDate {
                let left = max(0, Int(end.timeIntervalSince(now) - self.pausedDuration))
                self.remaining = left
                if left <= 3 && left > 0 {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                }
                if left == 0 {
                    self.isRunning = false
                    self.timer?.invalidate()
                    self.endDate = nil
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    AudioServicesPlaySystemSound(1005)
                }
            }
        }
        isRunning = true
    }

    private func clearTimerState() {
        defaults.removeObject(forKey: keyPrefix + "endDate")
        defaults.removeObject(forKey: keyPrefix + "totalSeconds")
        defaults.removeObject(forKey: keyPrefix + "remaining")
        defaults.removeObject(forKey: keyPrefix + "isRunning")
        defaults.removeObject(forKey: keyPrefix + "pausedDuration")
    }
}
