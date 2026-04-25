import SwiftUI
import MapKit
import SwiftData
import CoreLocation
import Charts

/// ランニング記録画面（リアルタイム追跡）
struct RunTrackerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var tracker = RunTrackingService()
    @StateObject private var healthManager = HealthKitManager.shared

    @State private var camera: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var activityType: RunActivityType = .running
    @State private var showFinishSheet: Bool = false
    @State private var showCancelConfirm: Bool = false
    @State private var saveToHealthKit: Bool = true
    @State private var userWeight: Double = 60
    @State private var debugError: String? = nil

    var body: some View {
        ZStack(alignment: .top) {
            mapLayer
                .ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                if let err = debugError {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.yellow)
                        Text(err)
                            .font(.caption)
                            .foregroundColor(.white)
                        Spacer()
                        Button { debugError = nil } label: {
                            Image(systemName: "xmark").font(.caption).foregroundColor(.white)
                        }
                    }
                    .padding(10)
                    .background(Color.red.opacity(0.85), in: RoundedRectangle(cornerRadius: 10))
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
                }
                Spacer()
                metricsPanel
            }
        }
        .onAppear {
            // Defer to next runloop to avoid mutating @Published state during SwiftUI render tick
            DispatchQueue.main.async {
                tracker.requestPermissions()
                healthManager.requestAuthorization()
                healthManager.fetchLatestBodyMassKg { kg in
                    DispatchQueue.main.async {
                        if let kg = kg, kg > 20 { self.userWeight = kg }
                    }
                }
            }
        }
        .sheet(isPresented: $showFinishSheet) {
            FinishRunSheet(tracker: tracker,
                           saveToHealthKit: $saveToHealthKit,
                           onSave: { session in
                               save(session: session)
                           },
                           onDiscard: {
                               tracker.cancel()
                               dismiss()
                           })
                .presentationDetents([.medium, .large])
        }
        .confirmationDialog("記録を破棄しますか？", isPresented: $showCancelConfirm, titleVisibility: .visible) {
            Button("破棄", role: .destructive) {
                tracker.cancel()
                dismiss()
            }
            Button("キャンセル", role: .cancel) {}
        }
        .statusBarHidden(false)
    }

    // MARK: - Map

    @ViewBuilder
    private var mapLayer: some View {
        Map(position: $camera) {
            UserAnnotation()
            if tracker.route.count >= 2 {
                let coords = tracker.route.map { $0.coordinate }
                MapPolyline(coordinates: coords)
                    .stroke(
                        LinearGradient(
                            colors: [.orange, .red],
                            startPoint: .leading, endPoint: .trailing
                        ),
                        style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round)
                    )
                if let first = coords.first {
                    Annotation("開始", coordinate: first) {
                        Circle().fill(Color.green).frame(width: 14, height: 14)
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                    }
                }
            }
        }
        .mapStyle(.standard(elevation: .realistic))
        .mapControls {
            MapUserLocationButton()
            MapCompass()
            MapScaleView()
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            Button {
                if tracker.state == .idle {
                    dismiss()
                } else {
                    showCancelConfirm = true
                }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.primary)
                    .padding(10)
                    .background(.ultraThinMaterial, in: Circle())
            }

            Spacer()

            // GPS signal pill
            HStack(spacing: 6) {
                Image(systemName: "dot.radiowaves.up.forward")
                    .font(.caption)
                    .foregroundColor(tracker.gpsSignalStrength.color)
                Text("GPS \(tracker.gpsSignalStrength.label)")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.primary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.ultraThinMaterial, in: Capsule())

            Spacer()

            if tracker.state == .idle {
                Menu {
                    ForEach(RunActivityType.allCases, id: \.self) { type in
                        Button {
                            activityType = type
                        } label: {
                            Label(type.displayName, systemImage: type.icon)
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: activityType.icon)
                            .font(.system(size: 12, weight: .bold))
                        Text(activityType.displayName)
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(activityType.color.opacity(0.9), in: Capsule())
                    .foregroundColor(.white)
                }
            } else {
                HStack(spacing: 6) {
                    Image(systemName: activityType.icon)
                        .font(.system(size: 12, weight: .bold))
                    Text(activityType.displayName)
                        .font(.system(size: 12, weight: .semibold))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(activityType.color.opacity(0.9), in: Capsule())
                .foregroundColor(.white)
            }
        }
    }

    // MARK: - Metrics Panel

    private var metricsPanel: some View {
        VStack(spacing: 16) {
            // Big distance / time
            HStack(alignment: .lastTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("距離")
                        .font(.caption2).foregroundColor(.secondary)
                    HStack(alignment: .lastTextBaseline, spacing: 4) {
                        Text(String(format: "%.2f", tracker.totalDistance / 1000.0))
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .contentTransition(.numericText())
                        Text("km").font(.title3).foregroundColor(.secondary)
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("経過")
                        .font(.caption2).foregroundColor(.secondary)
                    Text(RunFormatter.durationString(seconds: tracker.elapsedTime))
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                }
            }

            // Secondary metrics row
            HStack(spacing: 10) {
                metricPill(
                    title: "ペース",
                    value: RunFormatter.paceString(secondsPerKm: tracker.currentPaceSecPerKm == 0 ? tracker.avgPaceSecPerKm : tracker.currentPaceSecPerKm),
                    icon: "speedometer",
                    color: .orange
                )
                metricPill(
                    title: "カロリー",
                    value: "\(Int(tracker.estimatedCalories)) kcal",
                    icon: "flame.fill",
                    color: .red
                )
                metricPill(
                    title: tracker.heartRate > 0 ? "心拍" : "歩数",
                    value: tracker.heartRate > 0 ? "\(Int(tracker.heartRate)) bpm" : "\(tracker.steps)",
                    icon: tracker.heartRate > 0 ? "heart.fill" : "figure.walk",
                    color: tracker.heartRate > 0 ? .pink : .blue
                )
            }

            // Gait live dashboard — shown during run
            if tracker.state == .running || tracker.state == .paused {
                GaitLiveDashboard(analyzer: tracker.gaitAnalyzer)
            }

            // Splits (compact)
            if !tracker.splits.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(tracker.splits) { s in
                            VStack(spacing: 2) {
                                Text("\(s.index)km").font(.caption2).foregroundColor(.secondary)
                                Text(s.paceDisplay.replacingOccurrences(of: "/km", with: ""))
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                    .foregroundColor(.orange)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
            }

            // Controls
            controlButtons
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 12, y: 6)
        .padding(.horizontal, 12)
        .padding(.bottom, 20)
    }

    private func metricPill(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.caption2).foregroundColor(color)
                Text(title).font(.caption2).foregroundColor(.secondary)
            }
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundColor(.primary)
                .minimumScaleFactor(0.7).lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - Controls

    @ViewBuilder
    private var controlButtons: some View {
        switch tracker.state {
        case .idle:
            Button {
                debugError = nil
                // Defensive start: catch any Objective-C exceptions via signal handlers is not possible,
                // but we can check preconditions first
                let authStatus = tracker.locationAuthStatus
                if authStatus == .denied || authStatus == .restricted {
                    debugError = "位置情報の権限が拒否されています。設定 > プライバシーとセキュリティ > 位置情報サービス でこのアプリを有効にしてください"
                    return
                }
                if authStatus == .notDetermined {
                    // Re-request; user must grant before starting
                    tracker.requestPermissions()
                    debugError = "位置情報の許可ダイアログに応答してから再度スタートを押してください"
                    return
                }
                let generator = UIImpactFeedbackGenerator(style: .heavy)
                generator.impactOccurred()
                tracker.start(activityType: activityType, userWeightKg: userWeight)
            } label: {
                HStack {
                    Image(systemName: "play.fill")
                    Text("スタート").fontWeight(.bold)
                }
                .frame(maxWidth: .infinity).frame(height: 56)
                .foregroundColor(.white)
                .background(
                    LinearGradient(colors: [.green, Color(red: 0, green: 0.6, blue: 0.3)],
                                   startPoint: .leading, endPoint: .trailing),
                    in: Capsule()
                )
                .shadow(color: .green.opacity(0.4), radius: 10, y: 4)
            }
        case .running:
            HStack(spacing: 12) {
                Button {
                    tracker.pause()
                } label: {
                    Image(systemName: "pause.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.orange, in: Circle())
                        .shadow(color: .orange.opacity(0.4), radius: 10, y: 4)
                }
                Button {
                    showFinishSheet = true
                } label: {
                    HStack {
                        Image(systemName: "stop.fill")
                        Text("終了").fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity).frame(height: 56)
                    .foregroundColor(.white)
                    .background(Color.red, in: Capsule())
                    .shadow(color: .red.opacity(0.4), radius: 10, y: 4)
                }
            }
        case .paused:
            HStack(spacing: 12) {
                Button {
                    showFinishSheet = true
                } label: {
                    Image(systemName: "stop.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.red, in: Circle())
                }
                Button {
                    tracker.resume()
                } label: {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("再開").fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity).frame(height: 56)
                    .foregroundColor(.white)
                    .background(
                        LinearGradient(colors: [.green, Color(red: 0, green: 0.6, blue: 0.3)],
                                       startPoint: .leading, endPoint: .trailing),
                        in: Capsule()
                    )
                }
            }
        case .finished:
            EmptyView()
        }
    }

    // MARK: - Save

    private func save(session: RunSession) {
        // Insert RunSession into SwiftData
        modelContext.insert(session)

        // Also create a WorkoutRecord so the run appears in the workout calendar
        let workout = WorkoutRecord(
            date: session.startDate,
            typeRawValue: session.activityType == .running ? WorkoutType.running.rawValue :
                          session.activityType == .walking ? WorkoutType.walking.rawValue :
                          session.activityType == .cycling ? WorkoutType.cycling.rawValue :
                          WorkoutType.other.rawValue,
            duration: max(1, Int(session.duration / 60.0)),
            intensityRawValue: intensityFromHeartRate(session.avgHeartRate),
            calories: Int(session.calories),
            notes: session.notes
        )
        modelContext.insert(workout)

        try? modelContext.save()

        // Mark today's running plan session as completed
        let planDescriptor = FetchDescriptor<RunningTrainingPlan>(
            predicate: #Predicate { $0.isActive == true && $0.isCompleted == false }
        )
        if let activePlan = (try? modelContext.fetch(planDescriptor))?.first,
           let schedule = activePlan.schedule,
           let weekIndex = schedule.weeks.firstIndex(where: { $0.id == activePlan.currentWeek }) {
            var mutableSchedule = schedule
            let weekday = Calendar.current.component(.weekday, from: Date())
            if let sessionIndex = mutableSchedule.weeks[weekIndex].sessions.firstIndex(where: { $0.dayOfWeek == weekday }) {
                mutableSchedule.weeks[weekIndex].sessions[sessionIndex].isCompleted = true
                mutableSchedule.weeks[weekIndex].sessions[sessionIndex].completedDate = Date()
                mutableSchedule.weeks[weekIndex].sessions[sessionIndex].completedDistanceM = session.totalDistance
                mutableSchedule.weeks[weekIndex].sessions[sessionIndex].completedDurationSec = session.duration
                activePlan.schedule = mutableSchedule

                // Advance week if all sessions this week are done
                let allDone = mutableSchedule.weeks[weekIndex].sessions.allSatisfy { $0.isCompleted }
                if allDone && activePlan.currentWeek < mutableSchedule.weeks.count {
                    activePlan.currentWeek += 1
                }
                if activePlan.currentWeek >= mutableSchedule.weeks.count && allDone {
                    activePlan.isCompleted = true
                }
                try? modelContext.save()
            }
        }

        // Save to HealthKit
        if saveToHealthKit {
            healthManager.saveRunningWorkout(session: session) { uuid in
                if let uuid = uuid {
                    Task { @MainActor in
                        session.healthKitUUID = uuid.uuidString
                        try? modelContext.save()
                    }
                }
            }
        }

        // Post notification so habits with linked workout type auto-complete
        NotificationCenter.default.post(
            name: .workoutLogged,
            object: nil,
            userInfo: [
                "type": session.activityType == .running ? WorkoutType.running.rawValue :
                         session.activityType == .walking ? WorkoutType.walking.rawValue :
                         session.activityType == .cycling ? WorkoutType.cycling.rawValue :
                         WorkoutType.other.rawValue,
                "date": session.startDate
            ]
        )

        dismiss()
    }

    private func intensityFromHeartRate(_ hr: Double) -> String {
        if hr <= 0 { return WorkoutIntensity.moderate.rawValue }
        if hr > 160 { return WorkoutIntensity.intense.rawValue }
        if hr < 120 { return WorkoutIntensity.light.rawValue }
        return WorkoutIntensity.moderate.rawValue
    }
}

// MARK: - Finish Sheet
struct FinishRunSheet: View {
    @ObservedObject var tracker: RunTrackingService
    @Binding var saveToHealthKit: Bool
    var onSave: (RunSession) -> Void
    var onDiscard: () -> Void

    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("サマリー") {
                    HStack {
                        Label("距離", systemImage: "ruler")
                        Spacer()
                        Text(String(format: "%.2f km", tracker.totalDistance / 1000))
                            .fontWeight(.semibold).monospacedDigit()
                    }
                    HStack {
                        Label("時間", systemImage: "clock")
                        Spacer()
                        Text(RunFormatter.durationString(seconds: tracker.elapsedTime))
                            .fontWeight(.semibold).monospacedDigit()
                    }
                    HStack {
                        Label("平均ペース", systemImage: "speedometer")
                        Spacer()
                        Text(RunFormatter.paceString(secondsPerKm: tracker.avgPaceSecPerKm))
                            .fontWeight(.semibold).monospacedDigit()
                    }
                    HStack {
                        Label("消費カロリー", systemImage: "flame.fill")
                        Spacer()
                        Text("\(Int(tracker.estimatedCalories)) kcal")
                            .fontWeight(.semibold).monospacedDigit()
                    }
                    if tracker.steps > 0 {
                        HStack {
                            Label("歩数", systemImage: "figure.walk")
                            Spacer()
                            Text("\(tracker.steps)").fontWeight(.semibold).monospacedDigit()
                        }
                    }
                    if tracker.elevationGain > 0 {
                        HStack {
                            Label("獲得標高", systemImage: "mountain.2")
                            Spacer()
                            Text("\(Int(tracker.elevationGain)) m")
                                .fontWeight(.semibold).monospacedDigit()
                        }
                    }
                    if !tracker.splits.isEmpty {
                        HStack {
                            Label("スプリット", systemImage: "stopwatch")
                            Spacer()
                            Text("\(tracker.splits.count) / 1km")
                                .fontWeight(.semibold)
                        }
                    }
                }

                Section {
                    Toggle("ヘルスケアに保存", isOn: $saveToHealthKit)
                    TextField("メモ (任意)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                } footer: {
                    Text("走行ルート・距離・カロリーがApple ヘルスケアのワークアウトに保存されます")
                }
            }
            .navigationTitle("記録を保存")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("破棄", role: .destructive) { onDiscard() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let session = tracker.finish()
                        session.notes = notes
                        onSave(session)
                    }.fontWeight(.bold)
                }
            }
        }
    }
}

// MARK: - Gait Live Dashboard

struct GaitLiveDashboard: View {
    @ObservedObject var analyzer: GaitAnalyzer
    @State private var expanded: Bool = true

    private var cadenceZone: CadenceZone {
        CadenceZone.from(spm: analyzer.instantCadenceSPM)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "waveform.path.ecg")
                    .foregroundColor(.indigo)
                Text("ガイト解析")
                    .font(.system(size: 13, weight: .bold))
                Spacer()
                if !analyzer.hasEnoughData {
                    Text("計測中...").font(.caption2).foregroundColor(.secondary)
                }
                Button { withAnimation { expanded.toggle() } } label: {
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .font(.caption2).foregroundColor(.secondary)
                }
            }

            if expanded {
                // Cadence gauge
                cadenceSection

                // Impact balance
                balanceSection

                // Waveform
                waveformSection
            }
        }
        .padding(12)
        .background(
            LinearGradient(colors: [Color.indigo.opacity(0.08), Color.purple.opacity(0.04)],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 14)
        )
    }

    // MARK: Cadence

    private var cadenceSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .lastTextBaseline) {
                Text("ピッチ").font(.caption2).foregroundColor(.secondary)
                Spacer()
                Text(String(format: "%.0f", analyzer.instantCadenceSPM))
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(cadenceZone.color)
                    .monospacedDigit()
                Text("spm")
                    .font(.caption2).foregroundColor(.secondary)
                Text(cadenceZone.label)
                    .font(.caption2).fontWeight(.semibold)
                    .foregroundColor(cadenceZone.color)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(cadenceZone.color.opacity(0.15), in: Capsule())
            }
            cadenceBar
            Text(cadenceZone.advice)
                .font(.caption2).foregroundColor(.secondary)
        }
    }

    /// Horizontal cadence gauge with optimal zone highlighted (170-180)
    private var cadenceBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Track
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.secondary.opacity(0.15))
                // Optimal zone 170-180 spm → positioned on 140..200 scale
                let minSpm: Double = 140
                let maxSpm: Double = 200
                let range = maxSpm - minSpm
                let optimalStart = (170 - minSpm) / range
                let optimalWidth = (180 - 170) / range
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.green.opacity(0.35))
                    .frame(width: geo.size.width * optimalWidth)
                    .offset(x: geo.size.width * optimalStart)
                // Current position marker
                let cadence = min(max(analyzer.instantCadenceSPM, minSpm), maxSpm)
                let x = geo.size.width * ((cadence - minSpm) / range)
                Circle()
                    .fill(cadenceZone.color)
                    .frame(width: 10, height: 10)
                    .offset(x: x - 5, y: 0)
                    .shadow(color: cadenceZone.color.opacity(0.6), radius: 4)
                    .animation(.easeOut(duration: 0.2), value: analyzer.instantCadenceSPM)
            }
        }
        .frame(height: 10)
    }

    // MARK: Balance

    private var balanceSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("左右バランス").font(.caption2).foregroundColor(.secondary)
                Spacer()
                Text(String(format: "%.0f%%", analyzer.asymmetryIndex * 100))
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundColor(asymmetryColor)
                Text(asymmetryLabel)
                    .font(.caption2).fontWeight(.semibold)
                    .foregroundColor(asymmetryColor)
            }
            // L / R bars
            HStack(spacing: 8) {
                balanceBar(value: analyzer.leftAvgImpactG, label: "L", color: .blue,
                           maxValue: max(analyzer.leftAvgImpactG, analyzer.rightAvgImpactG, 0.5))
                balanceBar(value: analyzer.rightAvgImpactG, label: "R", color: .orange,
                           maxValue: max(analyzer.leftAvgImpactG, analyzer.rightAvgImpactG, 0.5))
            }
        }
    }

    private func balanceBar(value: Double, label: String, color: Color, maxValue: Double) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.caption2).fontWeight(.bold)
                .foregroundColor(color)
                .frame(width: 12)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3).fill(color.opacity(0.15))
                    RoundedRectangle(cornerRadius: 3).fill(color)
                        .frame(width: geo.size.width * CGFloat(value / max(maxValue, 0.01)))
                }
            }
            .frame(height: 8)
            Text(String(format: "%.2fG", value))
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(.primary)
                .frame(width: 44, alignment: .trailing)
        }
    }

    private var asymmetryColor: Color {
        switch analyzer.asymmetryIndex {
        case ..<0.05: return .green
        case 0.05..<0.15: return .mint
        case 0.15..<0.25: return .orange
        default: return .red
        }
    }

    private var asymmetryLabel: String {
        switch analyzer.asymmetryIndex {
        case ..<0.05: return "ほぼ対称"
        case 0.05..<0.15: return "軽度の差"
        case 0.15..<0.25: return "やや非対称"
        default: return "左右差大"
        }
    }

    // MARK: Waveform

    private var waveformSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("鉛直加速度 (直近3秒)")
                .font(.caption2).foregroundColor(.secondary)
            Chart {
                ForEach(analyzer.waveform) { s in
                    LineMark(x: .value("t", s.t), y: .value("g", s.g))
                        .foregroundStyle(Color.indigo)
                        .interpolationMethod(.catmullRom)
                }
                ForEach(analyzer.recentPeaks.suffix(10)) { p in
                    PointMark(x: .value("t", p.relTime), y: .value("g", p.foot == .left ? -p.impactG : p.impactG))
                        .foregroundStyle(p.foot == .left ? Color.blue : Color.orange)
                        .symbolSize(30)
                }
            }
            .chartXAxis(.hidden)
            .chartYAxis {
                AxisMarks(position: .leading, values: [-1, 0, 1]) { _ in
                    AxisValueLabel().font(.system(size: 8))
                    AxisGridLine().foregroundStyle(Color.secondary.opacity(0.2))
                }
            }
            .frame(height: 60)
        }
    }
}
