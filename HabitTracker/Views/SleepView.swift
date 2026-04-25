import SwiftUI
import Charts

struct SleepView: View {
    @StateObject private var viewModel = SleepViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var timerTick = false
    
    let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.secondarySystemGroupedBackground).ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        // Sleep Timer or Sleep Button
                        if viewModel.isSleeping {
                            sleepingBanner
                        } else {
                            sleepTimerButton
                        }
                        
                        // Target wake-up & recommendation
                        if !viewModel.isSleeping {
                            recommendationCard
                        }
                        
                        // Motivation
                        motivationCard
                        
                        if !viewModel.records.isEmpty {
                            scoreAndStreakRow
                            summaryCard
                            statsRow
                            sleepChart
                            
                            sectionHeader("睡眠記録", count: viewModel.recentRecords.count)
                            
                            ForEach(viewModel.recentRecords.prefix(14)) { record in
                                SleepRecordCard(
                                    record: record,
                                    onEdit: { viewModel.startEdit(record) },
                                    onDelete: { viewModel.deleteRecord(record) }
                                )
                            }
                        } else if !viewModel.isSleeping {
                            emptyState
                        }
                        
                        Spacer(minLength: 80)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
                
                // Floating manual add button
                if !viewModel.isSleeping {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Button { viewModel.showAddSheet = true } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 44, height: 44)
                                    .background(Circle().fill(Color.indigo.opacity(0.7)))
                            }
                            .padding(.trailing, 20)
                            .padding(.bottom, 16)
                        }
                    }
                }
            }
            .navigationTitle("睡眠管理")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddSheet) {
                AddSleepSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showEditSheet) {
                EditSleepSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showWakeUpSheet) {
                WakeUpSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showPreferencesSheet) {
                SleepPreferencesSheet(viewModel: viewModel)
            }
            .onReceive(timer) { _ in timerTick.toggle() }
            .onAppear {
                if viewModel.isSleeping {
                    viewModel.showWakeUpSheet = true
                }
                SmartNotificationManager.shared.schedulePersonalizedSleepNotifications(preferences: viewModel.preferences)
            }
        }
    }
    
    // MARK: - Recommendation Card
    private var recommendationCard: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "sparkles")
                    .font(.system(size: 14))
                    .foregroundColor(.indigo)
                Text("今日の睡眠プラン")
                    .font(.system(size: 15, weight: .bold))
                Spacer()
                Button {
                    viewModel.showPreferencesSheet = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "alarm.fill")
                            .font(.system(size: 11))
                        Text(viewModel.formattedTargetWakeUpTime)
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(.indigo)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color.indigo.opacity(0.1)))
                }
                .buttonStyle(.plain)
            }
            
            if let rec = viewModel.todayRecommendation {
                HStack(spacing: 12) {
                    VStack(spacing: 4) {
                        Text("\(Int(rec.recommendedHours))時間")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.indigo)
                        Text("推奨睡眠時間")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    
                    Divider()
                    
                    VStack(spacing: 4) {
                        Text(formatTime(rec.targetBedTime))
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.purple)
                        Text("目標就寝時刻")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
                
                HStack {
                    Image(systemName: "info.circle.fill")
                        .font(.caption)
                        .foregroundColor(.indigo.opacity(0.7))
                    Text(rec.reasoning)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                    Spacer()
                    Text(rec.badge)
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color.indigo.opacity(0.8)))
                }
                .padding(.top, 4)
            } else {
                Text("目標起床時刻を設定すると、最適な睡眠プランを表示できます")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            }
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(14)
    }
    
    // MARK: - Sleep Timer Button
    private var sleepTimerButton: some View {
        Button {
            withAnimation(.spring(response: 0.4)) {
                viewModel.startSleepTimer()
            }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [.indigo, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 56, height: 56)
                    Image(systemName: "moon.zzz.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("おやすみモード")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.primary)
                    Text("タップして就寝を開始")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.indigo)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color(.systemBackground))
                    .shadow(color: .indigo.opacity(0.08), radius: 8, y: 4)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Sleeping Banner
    private var sleepingBanner: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [.indigo.opacity(0.3), .purple.opacity(0.2)], startPoint: .top, endPoint: .bottom))
                    .frame(width: 80, height: 80)
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.indigo)
                    .symbolEffect(.pulse)
            }
            
            Text("おやすみ中…")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.indigo)
            
            Text(viewModel.elapsedSleepTime)
                .font(.system(size: 15))
                .foregroundColor(.secondary)
                .id(timerTick)
            
            if let start = viewModel.sleepStartTime {
                Text("就寝: \(formatTime(start))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack(spacing: 12) {
                Button {
                    viewModel.showWakeUpSheet = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "sunrise.fill")
                        Text("起きた!")
                    }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(LinearGradient(colors: [.orange, .yellow], startPoint: .leading, endPoint: .trailing)))
                }
                
                Button {
                    viewModel.cancelSleepTimer()
                } label: {
                    Text("キャンセル")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color(.tertiarySystemFill)))
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .indigo.opacity(0.1), radius: 12, y: 4)
        )
    }
    
    // MARK: - Motivation
    private var motivationCard: some View {
        Text(viewModel.motivationMessage)
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(.indigo)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.indigo.opacity(0.08))
            )
    }
    
    private var scoreAndStreakRow: some View {
        HStack(spacing: 12) {
            // Sleep Score
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .stroke(Color.indigo.opacity(0.15), lineWidth: 6)
                        .frame(width: 50, height: 50)
                    Circle()
                        .trim(from: 0, to: CGFloat(viewModel.sleepScore) / 100.0)
                        .stroke(
                            LinearGradient(colors: [.indigo, .purple], startPoint: .topLeading, endPoint: .bottomTrailing),
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .frame(width: 50, height: 50)
                        .rotationEffect(.degrees(-90))
                    Text("\(viewModel.sleepScore)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.indigo)
                }
                Text("睡眠スコア")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color(.systemBackground))
            .cornerRadius(14)
            
            // Streak
            VStack(spacing: 6) {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 20))
                        .foregroundColor(viewModel.currentStreak > 0 ? .orange : .gray)
                    Text("\(viewModel.currentStreak)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(viewModel.currentStreak > 0 ? .orange : .gray)
                }
                Text("連続記録日")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color(.systemBackground))
            .cornerRadius(14)
        }
    }
    
    // MARK: - Stats
    private var summaryCard: some View {
        VStack(spacing: 8) {
            Text(String(format: "%.1f", viewModel.averageDuration))
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(.indigo)
            Text("平均睡眠時間（7日間）")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(.systemBackground))
        .cornerRadius(14)
    }
    
    private var statsRow: some View {
        HStack(spacing: 12) {
            sleepStat(value: viewModel.averageBedTime, label: "平均就寝", icon: "moon.fill", color: .indigo)
            sleepStat(value: viewModel.averageWakeTime, label: "平均起床", icon: "sunrise.fill", color: .orange)
            sleepStat(value: qualityLabel, label: "睡眠の質", icon: "heart.fill", color: qualityColor)
        }
    }
    
    private var qualityLabel: String {
        let score = viewModel.averageQualityScore
        if score >= 3.5 { return "最高" }
        if score >= 2.5 { return "良い" }
        if score >= 1.5 { return "普通" }
        return "悪い"
    }
    
    private var qualityColor: Color {
        let score = viewModel.averageQualityScore
        if score >= 3.5 { return .purple }
        if score >= 2.5 { return .blue }
        if score >= 1.5 { return .orange }
        return .red
    }
    
    private func sleepStat(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 14)).foregroundColor(color)
            Text(value).font(.system(size: 16, weight: .bold)).foregroundColor(color)
            Text(label).font(.caption2).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
    
    private var sleepChart: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("睡眠時間の推移").font(.system(size: 15, weight: .bold))
            
            let data = viewModel.last7Days.reversed()
            if data.count >= 2 {
                Chart(data) { record in
                    BarMark(
                        x: .value("日付", formatShortDate(record.wakeTime)),
                        y: .value("時間", record.durationHours)
                    )
                    .foregroundStyle(
                        record.durationHours >= 7
                            ? LinearGradient(colors: [.indigo, .purple.opacity(0.7)], startPoint: .bottom, endPoint: .top)
                            : LinearGradient(colors: [.orange, .orange.opacity(0.6)], startPoint: .bottom, endPoint: .top)
                    )
                    .cornerRadius(6)
                }
                .frame(height: 100)
                .chartYScale(domain: 0...12)
                .chartYAxis {
                    AxisMarks(values: [0, 4, 8, 12]) { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                        AxisValueLabel {
                            if let v = value.as(Double.self) { Text("\(Int(v))h").font(.caption2).foregroundColor(.secondary) }
                        }
                    }
                }
                .chartXAxis { AxisMarks { _ in AxisValueLabel().font(.caption2) } }
            } else {
                Text("2日以上の記録が必要です")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(height: 60)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(14)
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "moon.zzz.fill")
                .font(.system(size: 50))
                .foregroundColor(.indigo.opacity(0.3))
            Text("まだ記録がありません\n上のボタンで睡眠を始めましょう")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 40)
    }
    
    private func sectionHeader(_ title: String, count: Int) -> some View {
        HStack {
            Image(systemName: "moon.stars.fill").foregroundColor(.indigo)
            Text(title).font(.system(size: 15, weight: .bold))
            Text("\(count)").font(.caption).foregroundColor(.secondary)
            Spacer()
        }
        .padding(.top, 8)
    }
    
    private func formatShortDate(_ date: Date) -> String {
        let f = DateFormatter(); f.locale = Locale(identifier: "ja_JP"); f.dateFormat = "M/d"; return f.string(from: date)
    }
    
    private func formatTime(_ date: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "HH:mm"; return f.string(from: date)
    }
}

// MARK: - Wake Up Sheet
struct WakeUpSheet: View {
    @ObservedObject var viewModel: SleepViewModel
    @State private var selectedQuality: SleepQuality = .good
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()
                
                Image(systemName: "sunrise.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.orange)
                
                Text("おはようございます!")
                    .font(.system(size: 24, weight: .bold))
                
                if let start = viewModel.sleepStartTime {
                    Text("睡眠時間: \(viewModel.elapsedSleepTime)")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                    
                    let f = DateFormatter()
                    let _ = (f.dateFormat = "HH:mm")
                    Text("\(f.string(from: start)) → \(f.string(from: Date()))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("睡眠の質はどうでしたか？")
                        .font(.system(size: 15, weight: .semibold))
                    
                    HStack(spacing: 10) {
                        ForEach(SleepQuality.allCases, id: \.self) { q in
                            Button {
                                selectedQuality = q
                            } label: {
                                VStack(spacing: 4) {
                                    Text(q.emoji).font(.system(size: 28))
                                    Text(q.displayName).font(.caption2)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(selectedQuality == q ? q.color.opacity(0.15) : Color(.tertiarySystemFill))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(selectedQuality == q ? q.color : .clear, lineWidth: 2)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 8)
                
                Spacer()
                
                Button {
                    viewModel.stopSleepTimer(quality: selectedQuality)
                } label: {
                    Text("記録する")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(LinearGradient(colors: [.indigo, .purple], startPoint: .leading, endPoint: .trailing))
                        )
                }
                .padding(.horizontal, 8)
            }
            .padding()
            .navigationTitle("起床記録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("あとで") { viewModel.showWakeUpSheet = false }
                }
            }
        }
    }
}

// MARK: - Sleep Record Card
struct SleepRecordCard: View {
    let record: SleepRecord
    let onEdit: () -> Void
    let onDelete: () -> Void
    @State private var showMenu = false
    
    var body: some View {
        HStack(spacing: 14) {
            VStack {
                Image(systemName: record.quality.icon)
                    .font(.system(size: 22))
                    .foregroundColor(.white)
            }
            .frame(width: 44, height: 44)
            .background(record.quality.color.opacity(0.8))
            .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(record.durationFormatted)
                    .font(.system(size: 16, weight: .semibold))
                
                HStack(spacing: 8) {
                    Text(formatDate(record.wakeTime))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(record.quality.emoji) \(record.quality.displayName)")
                        .font(.caption)
                        .foregroundColor(record.quality.color)
                }
                
                HStack(spacing: 6) {
                    HStack(spacing: 2) {
                        Image(systemName: "moon.fill").font(.system(size: 9)).foregroundColor(.indigo)
                        Text(formatTime(record.bedTime)).font(.caption2).foregroundColor(.secondary)
                    }
                    Text("→").font(.caption2).foregroundColor(.secondary)
                    HStack(spacing: 2) {
                        Image(systemName: "sunrise.fill").font(.system(size: 9)).foregroundColor(.orange)
                        Text(formatTime(record.wakeTime)).font(.caption2).foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            Button { showMenu = true } label: {
                Image(systemName: "ellipsis").font(.system(size: 16)).foregroundColor(.secondary)
            }
            .confirmationDialog("メニュー", isPresented: $showMenu) {
                Button("編集") { onEdit() }
                Button("削除", role: .destructive) { onDelete() }
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(.systemBackground)))
    }
    
    private func formatDate(_ date: Date) -> String {
        let f = DateFormatter(); f.locale = Locale(identifier: "ja_JP"); f.dateFormat = "M/d (E)"; return f.string(from: date)
    }
    
    private func formatTime(_ date: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "HH:mm"; return f.string(from: date)
    }
}

// MARK: - Add Sleep Sheet
struct AddSleepSheet: View {
    @ObservedObject var viewModel: SleepViewModel
    
    var body: some View {
        NavigationStack {
            Form {
                Section("就寝時刻") {
                    DatePicker("就寝", selection: $viewModel.newBedTime, displayedComponents: [.date, .hourAndMinute])
                }
                Section("起床時刻") {
                    DatePicker("起床", selection: $viewModel.newWakeTime, displayedComponents: [.date, .hourAndMinute])
                }
                Section("睡眠の質") {
                    Picker("質", selection: $viewModel.newQuality) {
                        ForEach(SleepQuality.allCases, id: \.self) { q in
                            Text("\(q.emoji) \(q.displayName)").tag(q)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("メモ") {
                    TextField("メモ（任意）", text: $viewModel.newNotes)
                }
            }
            .navigationTitle("手動で記録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { viewModel.resetAddForm(); viewModel.showAddSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("追加") { viewModel.addRecord() }.fontWeight(.bold)
                }
            }
        }
    }
}

// MARK: - Edit Sleep Sheet
struct EditSleepSheet: View {
    @ObservedObject var viewModel: SleepViewModel
    
    var body: some View {
        NavigationStack {
            Form {
                Section("就寝時刻") {
                    DatePicker("就寝", selection: $viewModel.editBedTime, displayedComponents: [.date, .hourAndMinute])
                }
                Section("起床時刻") {
                    DatePicker("起床", selection: $viewModel.editWakeTime, displayedComponents: [.date, .hourAndMinute])
                }
                Section("睡眠の質") {
                    Picker("質", selection: $viewModel.editQuality) {
                        ForEach(SleepQuality.allCases, id: \.self) { q in
                            Text("\(q.emoji) \(q.displayName)").tag(q)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("メモ") {
                    TextField("メモ（任意）", text: $viewModel.editNotes)
                }
            }
            .navigationTitle("睡眠を編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { viewModel.editingRecord = nil; viewModel.showEditSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { viewModel.saveEdit() }.fontWeight(.bold)
                }
            }
        }
    }
}

// MARK: - Sleep Preferences Sheet
struct SleepPreferencesSheet: View {
    @ObservedObject var viewModel: SleepViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var wakeUpDate: Date
    
    init(viewModel: SleepViewModel) {
        self.viewModel = viewModel
        let h = viewModel.preferences.targetWakeUpTime.hour ?? 7
        let m = viewModel.preferences.targetWakeUpTime.minute ?? 0
        var comps = DateComponents()
        comps.hour = h
        comps.minute = m
        _wakeUpDate = State(initialValue: Calendar.current.date(from: comps) ?? Date())
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("目標起床時刻") {
                    DatePicker("毎朝の起床時刻", selection: $wakeUpDate, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                }
                
                Section("通知設定") {
                    Toggle("起床通知", isOn: $viewModel.preferences.enableWakeUpAlarm)
                    Toggle("就寝リマインダー", isOn: $viewModel.preferences.enableBedtimeReminder)
                    Toggle("最適就寝時刻通知", isOn: $viewModel.preferences.enableOptimalSleepNotification)
                }
                
                Section("リマインダー時間") {
                    Stepper(
                        value: $viewModel.preferences.bedtimeReminderOffsetMinutes,
                        in: 15...180,
                        step: 15
                    ) {
                        Text("就寝 \(viewModel.preferences.bedtimeReminderOffsetMinutes)分前に通知")
                    }
                }
                
                Section {
                    Button {
                        requestNotificationAuthorization()
                    } label: {
                        HStack {
                            Image(systemName: "bell.badge.fill")
                                .foregroundColor(.indigo)
                            Text("通知の許可を確認")
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("睡眠設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let comps = Calendar.current.dateComponents([.hour, .minute], from: wakeUpDate)
                        viewModel.preferences.targetWakeUpTime = DateComponents(
                            hour: comps.hour ?? 7,
                            minute: comps.minute ?? 0
                        )
                        viewModel.savePreferences()
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
        }
    }
    
    private func requestNotificationAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }
}
