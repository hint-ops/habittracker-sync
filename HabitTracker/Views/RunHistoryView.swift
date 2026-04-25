import SwiftUI
import SwiftData
import MapKit
import Charts

struct RunHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: [SortDescriptor(\RunSession.startDate, order: .reverse)])
    private var runs: [RunSession]

    @State private var showTracker = false

    var body: some View {
        NavigationStack {
            Group {
                if runs.isEmpty {
                    emptyState
                } else {
                    List {
                        summarySection
                        Section("すべての記録") {
                            ForEach(runs) { run in
                                NavigationLink(destination: RunDetailView(run: run)) {
                                    RunHistoryRow(run: run)
                                }
                            }
                            .onDelete(perform: delete)
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("ランニング履歴")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        showTracker = true
                    } label: {
                        Image(systemName: "figure.run")
                    }
                }
            }
            .fullScreenCover(isPresented: $showTracker) {
                RunTrackerView()
            }
        }
    }

    // MARK: - Summary
    private var summarySection: some View {
        Section {
            let totalKm = runs.reduce(0) { $0 + $1.totalDistance } / 1000
            let totalTime = runs.reduce(0) { $0 + $1.duration }
            let totalCal = runs.reduce(0) { $0 + $1.calories }

            HStack {
                RunStatCell(title: "総距離", value: String(format: "%.1f", totalKm), unit: "km", color: .orange)
                RunStatCell(title: "総時間", value: RunFormatter.durationString(seconds: totalTime), unit: "", color: .turquoise)
                RunStatCell(title: "消費", value: "\(Int(totalCal))", unit: "kcal", color: .red)
                RunStatCell(title: "ラン数", value: "\(runs.count)", unit: "回", color: .purple)
            }
            .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))

            // Last 14 days bar chart
            weeklyChart
                .frame(height: 140)
                .padding(.vertical, 6)
        } header: {
            Text("サマリー")
        }
    }

    private var weeklyChart: some View {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let days: [(Date, Double)] = (0..<14).reversed().map { offset in
            let day = calendar.date(byAdding: .day, value: -offset, to: today)!
            let total = runs.filter { calendar.isDate($0.startDate, inSameDayAs: day) }
                .reduce(0) { $0 + $1.totalDistance } / 1000
            return (day, total)
        }
        return Chart {
            ForEach(Array(days.enumerated()), id: \.offset) { _, item in
                BarMark(
                    x: .value("日付", item.0, unit: .day),
                    y: .value("km", item.1)
                )
                .foregroundStyle(
                    LinearGradient(colors: [.orange, .red],
                                   startPoint: .bottom, endPoint: .top)
                )
                .cornerRadius(4)
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading)
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: 3)) { value in
                AxisValueLabel(format: .dateTime.day())
                AxisGridLine()
            }
        }
    }

    // MARK: - Empty
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "figure.run")
                .font(.system(size: 64))
                .foregroundStyle(
                    LinearGradient(colors: [.orange, .red],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                )
            Text("まだランニング記録がありません")
                .font(.headline)
            Text("スタートボタンを押して走り出そう。\nGPSで距離・ペース・ルートを自動記録します")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button {
                showTracker = true
            } label: {
                HStack {
                    Image(systemName: "play.fill")
                    Text("ランニング開始")
                }
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal, 24).padding(.vertical, 14)
                .background(
                    LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing),
                    in: Capsule()
                )
                .shadow(color: .orange.opacity(0.4), radius: 10, y: 4)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func delete(at offsets: IndexSet) {
        for i in offsets { modelContext.delete(runs[i]) }
        try? modelContext.save()
    }
}

struct RunStatCell: View {
    let title: String
    let value: String
    let unit: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(title).font(.caption2).foregroundColor(.secondary)
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                    .minimumScaleFactor(0.7).lineLimit(1)
                Text(unit).font(.caption2).foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
    }
}

struct RunHistoryRow: View {
    let run: RunSession

    var body: some View {
        HStack(spacing: 12) {
            // Mini map thumbnail or icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(colors: [run.activityType.color, run.activityType.color.opacity(0.7)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                Image(systemName: run.activityType.icon)
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
            .frame(width: 50, height: 50)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(run.distanceKmDisplay)
                        .font(.system(size: 18, weight: .bold, design: .rounded)) +
                    Text(" km").font(.caption).foregroundColor(.secondary)
                    Spacer()
                    Text(run.startDate.formatted(.dateTime.month().day().hour().minute()))
                        .font(.caption).foregroundColor(.secondary)
                }
                HStack(spacing: 10) {
                    Label(run.durationDisplay, systemImage: "clock")
                    Label(run.avgPaceDisplay, systemImage: "speedometer")
                    Label("\(Int(run.calories))kcal", systemImage: "flame.fill")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Detail

struct RunDetailView: View {
    let run: RunSession
    @State private var camera: MapCameraPosition = .automatic

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                mapView
                    .frame(height: 260)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal, 16)

                // Primary stats
                HStack(spacing: 10) {
                    bigStat(title: "距離", value: run.distanceKmDisplay, unit: "km", color: .orange)
                    bigStat(title: "時間", value: run.durationDisplay, unit: "", color: .turquoise)
                    bigStat(title: "平均ペース", value: run.avgPaceDisplay.replacingOccurrences(of: "/km", with: ""), unit: "/km", color: .red)
                }
                .padding(.horizontal, 16)

                // Secondary stats
                HStack(spacing: 10) {
                    smallStat(title: "カロリー", value: "\(Int(run.calories))", unit: "kcal", icon: "flame.fill", color: .red)
                    smallStat(title: "標高", value: "\(Int(run.elevationGain))", unit: "m", icon: "mountain.2", color: .brown)
                    if run.avgHeartRate > 0 {
                        smallStat(title: "平均心拍", value: "\(Int(run.avgHeartRate))", unit: "bpm", icon: "heart.fill", color: .pink)
                    }
                    if run.steps > 0 {
                        smallStat(title: "歩数", value: "\(run.steps)", unit: "", icon: "figure.walk", color: .blue)
                    }
                }
                .padding(.horizontal, 16)

                // Splits
                if !run.splits.isEmpty {
                    splitsSection
                }

                // Pace chart
                if run.route.count > 5 {
                    paceChart
                }

                if !run.notes.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Label("メモ", systemImage: "note.text")
                            .font(.caption).foregroundColor(.secondary)
                        Text(run.notes).font(.body)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 16)
                }

                if run.healthKitUUID != nil {
                    Label("ヘルスケアに保存済み", systemImage: "heart.text.square.fill")
                        .font(.caption)
                        .foregroundColor(.pink)
                        .padding(8)
                        .background(Color.pink.opacity(0.1), in: Capsule())
                }

                Spacer(minLength: 30)
            }
            .padding(.top, 8)
        }
        .navigationTitle(run.startDate.formatted(.dateTime.month().day().hour().minute()))
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
        .onAppear { setupCamera() }
    }

    private func setupCamera() {
        let coords = run.route.map { $0.coordinate }
        guard !coords.isEmpty else { return }
        let lats = coords.map { $0.latitude }
        let lons = coords.map { $0.longitude }
        let center = CLLocationCoordinate2D(
            latitude: (lats.min()! + lats.max()!) / 2,
            longitude: (lons.min()! + lons.max()!) / 2
        )
        let span = MKCoordinateSpan(
            latitudeDelta: max(0.005, (lats.max()! - lats.min()!) * 1.5),
            longitudeDelta: max(0.005, (lons.max()! - lons.min()!) * 1.5)
        )
        camera = .region(MKCoordinateRegion(center: center, span: span))
    }

    @ViewBuilder
    private var mapView: some View {
        let coords = run.route.map { $0.coordinate }
        Map(position: $camera, interactionModes: [.pan, .zoom]) {
            if coords.count >= 2 {
                MapPolyline(coordinates: coords)
                    .stroke(
                        LinearGradient(colors: [.orange, .red],
                                       startPoint: .leading, endPoint: .trailing),
                        style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round)
                    )
                if let start = coords.first {
                    Annotation("開始", coordinate: start) {
                        Circle().fill(.green).frame(width: 14, height: 14)
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                    }
                }
                if let end = coords.last {
                    Annotation("終了", coordinate: end) {
                        Circle().fill(.red).frame(width: 14, height: 14)
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                    }
                }
            }
        }
        .mapStyle(.standard(elevation: .realistic))
    }

    private func bigStat(title: String, value: String, unit: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(title).font(.caption2).foregroundColor(.secondary)
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .minimumScaleFactor(0.7).lineLimit(1)
                Text(unit).font(.caption2).foregroundColor(.secondary)
            }
            .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private func smallStat(title: String, value: String, unit: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).foregroundColor(color).font(.caption)
            Text(value).font(.system(size: 14, weight: .bold, design: .rounded)).monospacedDigit()
            Text(title).font(.caption2).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
    }

    private var splitsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("スプリット (1km)", systemImage: "stopwatch")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.secondary)
                .padding(.horizontal, 16)

            let maxPace = run.splits.map(\.paceSecPerKm).max() ?? 1
            VStack(spacing: 4) {
                ForEach(run.splits) { s in
                    HStack {
                        Text("\(s.index)km")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .frame(width: 40, alignment: .leading)
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.orange.opacity(0.15))
                                Capsule()
                                    .fill(LinearGradient(colors: [.orange, .red],
                                                        startPoint: .leading, endPoint: .trailing))
                                    .frame(width: geo.size.width * CGFloat(s.paceSecPerKm / max(maxPace, 1)))
                            }
                        }
                        .frame(height: 16)
                        Text(s.paceDisplay.replacingOccurrences(of: "/km", with: ""))
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .frame(width: 60, alignment: .trailing)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 4)
                }
            }
            .padding(.vertical, 6)
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(12)
            .padding(.horizontal, 16)
        }
    }

    private var paceChart: some View {
        let route = run.route
        return VStack(alignment: .leading, spacing: 8) {
            Label("ペース推移", systemImage: "waveform.path.ecg")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.secondary)
                .padding(.horizontal, 16)

            Chart {
                ForEach(Array(route.enumerated()), id: \.offset) { _, p in
                    let kmh = p.speed * 3.6
                    LineMark(
                        x: .value("時間", p.t),
                        y: .value("km/h", max(0, kmh))
                    )
                    .foregroundStyle(
                        LinearGradient(colors: [.orange, .red],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .interpolationMethod(.catmullRom)
                }
            }
            .chartYAxisLabel("km/h")
            .frame(height: 160)
            .padding(10)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal, 16)
        }
    }
}
