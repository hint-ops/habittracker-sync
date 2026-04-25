import SwiftUI

struct BathView: View {
    @StateObject private var viewModel = BathViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var timerTick = false
    
    let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.secondarySystemGroupedBackground).ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        if viewModel.isBathing {
                            bathingBanner
                        } else {
                            bathTimerButton
                        }
                        
                        motivationCard
                        
                        if !viewModel.records.isEmpty {
                            bathTimingCard
                            summaryCard
                            statsRow
                            
                            HStack {
                                Image(systemName: "drop.fill").foregroundColor(.blue)
                                Text("入浴記録").font(.system(size: 15, weight: .bold))
                                Text("\(viewModel.records.count)").font(.caption).foregroundColor(.secondary)
                                Spacer()
                            }
                            .padding(.top, 8)
                            
                            ForEach(viewModel.records.sorted { $0.endTime > $1.endTime }.prefix(14)) { record in
                                BathRecordCard(
                                    record: record,
                                    onEdit: { viewModel.startEdit(record) },
                                    onDelete: { viewModel.deleteRecord(record) }
                                )
                            }
                        } else if !viewModel.isBathing {
                            emptyState
                        }
                        
                        Spacer(minLength: 80)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
                
                if !viewModel.isBathing {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Button { viewModel.showAddSheet = true } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 44, height: 44)
                                    .background(Circle().fill(Color.blue.opacity(0.7)))
                            }
                            .padding(.trailing, 20)
                            .padding(.bottom, 16)
                        }
                    }
                }
            }
            .navigationTitle("お風呂記録")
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
                AddBathSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showEditSheet) {
                EditBathSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showFinishSheet) {
                FinishBathSheet(viewModel: viewModel)
            }
            .onReceive(timer) { _ in timerTick.toggle() }
            .onAppear {
                if viewModel.isBathing {
                    viewModel.showFinishSheet = true
                }
            }
        }
    }
    
    private var bathTimerButton: some View {
        Button {
            withAnimation(.spring(response: 0.4)) {
                viewModel.startBathTimer()
            }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 56, height: 56)
                    Image(systemName: "drop.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("入浴開始")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.primary)
                    Text("タップしてタイマーを開始")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.blue)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color(.systemBackground))
                    .shadow(color: .blue.opacity(0.08), radius: 8, y: 4)
            )
        }
        .buttonStyle(.plain)
    }
    
    private var bathingBanner: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [.blue.opacity(0.3), .cyan.opacity(0.2)], startPoint: .top, endPoint: .bottom))
                    .frame(width: 80, height: 80)
                Image(systemName: "drop.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.blue)
                    .symbolEffect(.pulse)
            }
            
            Text("入浴中…")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.blue)
            
            Text(viewModel.elapsedBathTime)
                .font(.system(size: 15))
                .foregroundColor(.secondary)
                .id(timerTick)
            
            if let start = viewModel.bathStartTime {
                Text("開始: \(formatTime(start))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack(spacing: 12) {
                Button {
                    viewModel.showFinishSheet = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                        Text("上がった!")
                    }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing)))
                }
                
                Button {
                    viewModel.cancelBathTimer()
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
                .shadow(color: .blue.opacity(0.1), radius: 12, y: 4)
        )
    }
    
    private var motivationCard: some View {
        Text(viewModel.motivationMessage)
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(.blue)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.blue.opacity(0.08))
            )
    }
    
    private var bathTimingCard: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                VStack(spacing: 4) {
                    Text("目標入浴時間")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text(viewModel.idealBathTimeFormatted)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.blue)
                }
                .frame(maxWidth: .infinity)
                
                Divider().frame(height: 44)
                
                VStack(spacing: 4) {
                    if let time = viewModel.todayBathStartTimeFormatted {
                        Text("今日の入浴")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text(time)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.green)
                    } else {
                        Text("本日の状況")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text("未入浴")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.orange)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            
            if let message = viewModel.bathTimingMessage {
                Text(message)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(viewModel.isBathTimeGood ? .green : .orange)
                    .frame(maxWidth: .infinity)
            } else if viewModel.todayBathStartTime == nil {
                Text(viewModel.timeUntilIdealBath)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.orange)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(14)
    }
    
    private var summaryCard: some View {
        VStack(spacing: 8) {
            Text(String(format: "%.0f", viewModel.averageDurationMinutes))
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(.blue)
            Text("平均入浴時間（分・7日間）")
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
            bathStat(value: "\(viewModel.last7Days.count)", label: "7日間の回数", icon: "drop.fill", color: .blue)
            bathStat(value: satisfactionLabel, label: "満足度", icon: "face.smiling.fill", color: .pink)
        }
    }
    
    private var satisfactionLabel: String {
        let score = viewModel.averageSatisfactionScore
        if score >= 3.5 { return "最高" }
        if score >= 2.5 { return "良い" }
        if score >= 1.5 { return "普通" }
        return "イマイチ"
    }
    
    private func bathStat(value: String, label: String, icon: String, color: Color) -> some View {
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
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "drop.fill")
                .font(.system(size: 50))
                .foregroundColor(.blue.opacity(0.3))
            Text("まだ記録がありません\n目標時間 \(viewModel.idealBathTimeFormatted) に入浴を始めましょう")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 40)
    }
    
    private func formatTime(_ date: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "HH:mm"; return f.string(from: date)
    }
}

// MARK: - Finish Bath Sheet
struct FinishBathSheet: View {
    @ObservedObject var viewModel: BathViewModel
    @State private var selectedSatisfaction: BathSatisfaction = .good
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()
                
                Image(systemName: "drop.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.blue)
                
                Text("お風呂上がり!")
                    .font(.system(size: 24, weight: .bold))
                
                if let start = viewModel.bathStartTime {
                    Text("入浴時間: \(viewModel.elapsedBathTime)")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                    
                    let f = DateFormatter()
                    let _ = (f.dateFormat = "HH:mm")
                    Text("\(f.string(from: start)) → \(f.string(from: Date()))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("今日の満足度は？")
                        .font(.system(size: 15, weight: .semibold))
                    
                    HStack(spacing: 10) {
                        ForEach(BathSatisfaction.allCases, id: \.self) { q in
                            Button {
                                selectedSatisfaction = q
                            } label: {
                                VStack(spacing: 4) {
                                    Text(q.emoji).font(.system(size: 28))
                                    Text(q.displayName).font(.caption2)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(selectedSatisfaction == q ? q.color.opacity(0.15) : Color(.tertiarySystemFill))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(selectedSatisfaction == q ? q.color : .clear, lineWidth: 2)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 8)
                
                Spacer()
                
                Button {
                    viewModel.stopBathTimer(satisfaction: selectedSatisfaction)
                } label: {
                    Text("記録する")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing))
                        )
                }
                .padding(.horizontal, 8)
            }
            .padding()
            .navigationTitle("入浴完了")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("あとで") { viewModel.showFinishSheet = false }
                }
            }
        }
    }
}

// MARK: - Bath Record Card
struct BathRecordCard: View {
    let record: BathRecord
    let onEdit: () -> Void
    let onDelete: () -> Void
    @State private var showMenu = false
    
    var body: some View {
        HStack(spacing: 14) {
            VStack {
                Image(systemName: "drop.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.white)
            }
            .frame(width: 44, height: 44)
            .background(record.satisfaction.color.opacity(0.8))
            .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(record.durationFormatted)
                    .font(.system(size: 16, weight: .semibold))
                
                HStack(spacing: 8) {
                    Text(formatDate(record.endTime))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(record.satisfaction.emoji) \(record.satisfaction.displayName)")
                        .font(.caption)
                        .foregroundColor(record.satisfaction.color)
                }
                
                if let temp = record.temperature {
                    Text("水温 \(temp)℃")
                        .font(.caption2)
                        .foregroundColor(.secondary)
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
}

// MARK: - Add Bath Sheet
struct AddBathSheet: View {
    @ObservedObject var viewModel: BathViewModel
    
    var body: some View {
        NavigationStack {
            Form {
                Section("入浴時刻") {
                    DatePicker("開始", selection: $viewModel.newStartTime, displayedComponents: [.date, .hourAndMinute])
                }
                Section("出浴時刻") {
                    DatePicker("終了", selection: $viewModel.newEndTime, displayedComponents: [.date, .hourAndMinute])
                }
                Section("満足度") {
                    Picker("満足度", selection: $viewModel.newSatisfaction) {
                        ForEach(BathSatisfaction.allCases, id: \.self) { q in
                            Text("\(q.emoji) \(q.displayName)").tag(q)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("水温 (任意)") {
                    TextField("例: 40", text: $viewModel.newTemperature)
                        .keyboardType(.numberPad)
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

// MARK: - Edit Bath Sheet
struct EditBathSheet: View {
    @ObservedObject var viewModel: BathViewModel
    
    var body: some View {
        NavigationStack {
            Form {
                Section("入浴時刻") {
                    DatePicker("開始", selection: $viewModel.editStartTime, displayedComponents: [.date, .hourAndMinute])
                }
                Section("出浴時刻") {
                    DatePicker("終了", selection: $viewModel.editEndTime, displayedComponents: [.date, .hourAndMinute])
                }
                Section("満足度") {
                    Picker("満足度", selection: $viewModel.editSatisfaction) {
                        ForEach(BathSatisfaction.allCases, id: \.self) { q in
                            Text("\(q.emoji) \(q.displayName)").tag(q)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("水温 (任意)") {
                    TextField("例: 40", text: $viewModel.editTemperature)
                        .keyboardType(.numberPad)
                }
                Section("メモ") {
                    TextField("メモ（任意）", text: $viewModel.editNotes)
                }
            }
            .navigationTitle("入浴を編集")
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
