import SwiftUI
import SwiftData

struct RoadmapPhaseEditorSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let config: RoadmapPhaseConfig
    let allPhases: [RoadmapPhase]
    let configs: [RoadmapPhaseConfig]

    @State private var weeks: Double
    @State private var startDate: Date
    @State private var toast: String? = nil

    init(config: RoadmapPhaseConfig, allPhases: [RoadmapPhase], configs: [RoadmapPhaseConfig]) {
        self.config = config
        self.allPhases = allPhases
        self.configs = configs
        _weeks = State(initialValue: Double(config.weeks))
        _startDate = State(initialValue: config.startDate)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Phase Header
                    VStack(spacing: 12) {
                        Circle()
                            .fill(config.color.opacity(0.2))
                            .frame(width: 60, height: 60)
                            .overlay(
                                Text(String(config.phaseID.last ?? "?"))
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(config.color)
                            )

                        Text(config.phaseName)
                            .font(.system(size: 18, weight: .bold))
                        if let phase = allPhases.first(where: { $0.id == config.phaseID }) {
                            Text(phase.description)
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.top, 20)

                    // Weeks Slider
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("期間（週数）")
                                .font(.system(size: 14, weight: .semibold))
                            Spacer()
                            Text("\(Int(weeks)) 週")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(config.color)
                        }
                        Slider(value: $weeks, in: 0...16, step: 1)
                            .tint(config.color)
                        Text("前後のフェーズの開始日も自動で調整されます")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.secondarySystemGroupedBackground))
                    )

                    // Start Date Picker
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("開始日")
                                .font(.system(size: 14, weight: .semibold))
                            Spacer()
                        }
                        DatePicker("", selection: $startDate, displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .labelsHidden()
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.secondarySystemGroupedBackground))
                    )

                    // Impact preview
                    impactPreviewSection
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.secondarySystemGroupedBackground))
                        )

                    // Habit sync button
                    if let phase = allPhases.first(where: { $0.id == config.phaseID }) {
                        Button {
                            applyChanges()
                            // Re-sync habit if linked
                            if config.linkedHabitID != nil {
                                syncHabit(phase: phase)
                            }
                            toast = "設定を保存しました"
                        } label: {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("保存して適用")
                            }
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(colors: [config.color, config.color.opacity(0.7)],
                                               startPoint: .leading, endPoint: .trailing)
                            )
                            .cornerRadius(14)
                        }

                        if config.linkedHabitID != nil {
                            Button {
                                syncHabit(phase: phase)
                                toast = "習慣の日付を更新しました"
                            } label: {
                                HStack {
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                    Text("習慣の日付を再生成")
                                }
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(config.color)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(config.color.opacity(0.1))
                                .cornerRadius(14)
                            }
                        } else {
                            Button {
                                syncHabit(phase: phase)
                                toast = "習慣を作成しました"
                            } label: {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                    Text("このフェーズを習慣に登録")
                                }
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(config.color)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(config.color.opacity(0.1))
                                .cornerRadius(14)
                            }
                        }
                    }

                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Phase設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
            .overlay {
                if let msg = toast {
                    VStack {
                        Spacer()
                        Text(msg)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color.black.opacity(0.75))
                            .cornerRadius(12)
                            .padding(.bottom, 30)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    .animation(.easeInOut(duration: 0.3), value: toast != nil)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            toast = nil
                        }
                    }
                }
            }
        }
    }

    // MARK: - Impact Preview

    private var impactPreviewSection: some View {
        let sortedConfigs = configs.sorted { a, b in
            let order = ["phase0", "phaseA", "phaseB", "phaseC", "phaseD", "phaseE"]
            return (order.firstIndex(of: a.phaseID) ?? 99) < (order.firstIndex(of: b.phaseID) ?? 99)
        }
        let cal = Calendar.current
        var cursor = startDate
        var rows: [(cfg: RoadmapPhaseConfig, isEditing: Bool, start: Date, end: Date)] = []
        for cfg in sortedConfigs {
            let isEditing = cfg.phaseID == config.phaseID
            let effectiveWeeks = isEditing ? Int(weeks) : cfg.weeks
            let end = cal.date(byAdding: .weekOfYear, value: effectiveWeeks, to: cursor) ?? cursor
            rows.append((cfg, isEditing, cursor, end))
            cursor = end
        }
        return VStack(alignment: .leading, spacing: 10) {
            Text("変更後の全体スケジュール")
                .font(.system(size: 14, weight: .semibold))
            ForEach(rows, id: \.cfg.id) { row in
                HStack {
                    Circle()
                        .fill(row.isEditing ? config.color : row.cfg.color)
                        .frame(width: 8, height: 8)
                    Text(row.cfg.phaseName)
                        .font(.system(size: 13))
                    Spacer()
                    Text("\(dateString(row.start)) → \(dateString(row.end))")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                .opacity(row.isEditing ? 1.0 : 0.7)
            }
        }
    }

    // MARK: - Actions

    private func applyChanges() {
        let newWeeks = Int(weeks)
        let newStart = Calendar.current.startOfDay(for: startDate)

        // Update current config
        config.weeks = newWeeks
        config.startDate = newStart

        // Recalculate all subsequent phase start dates
        let sorted = configs.sorted { a, b in
            let order = ["phase0", "phaseA", "phaseB", "phaseC", "phaseD", "phaseE"]
            return (order.firstIndex(of: a.phaseID) ?? 99) < (order.firstIndex(of: b.phaseID) ?? 99)
        }

        var cursor = newStart
        let cal = Calendar.current
        for cfg in sorted {
            cfg.startDate = cursor
            cursor = cal.date(byAdding: .weekOfYear, value: cfg.weeks, to: cursor) ?? cursor
        }

        try? modelContext.save()
    }

    private func syncHabit(phase: RoadmapPhase) {
        let dates = config.computeSpecificDates(using: phase.weeks)
        let cal = Calendar.current

        if let linkedID = config.linkedHabitID,
           let existing = try? modelContext.fetch(
               FetchDescriptor<Habit>(predicate: #Predicate { $0.id.uuidString == linkedID })
           ).first {
            existing.specificDates = dates.sorted()
            existing.scheduleTypeRawValue = HabitScheduleType.specificDates.rawValue
            existing.name = config.phaseName
            try? modelContext.save()
        } else {
            let habit = Habit(
                name: config.phaseName,
                emoji: "🏃",
                color: "pink",
                targetDays: [],
                sortOrder: 900 + (Int(phase.id.last?.asciiValue ?? 0) % 10),
                memo: "30分8800mロードマップの\(phase.name)フェーズ",
                categoryRawValue: HabitCategory.fitness.rawValue
            )
            habit.scheduleTypeRawValue = HabitScheduleType.specificDates.rawValue
            habit.specificDates = dates.sorted()
            habit.weeklyGoal = max(1, dates.count / max(1, config.weeks))
            modelContext.insert(habit)
            config.linkedHabitID = habit.id.uuidString
            try? modelContext.save()
        }
    }

    // MARK: - Helpers

    private func dateString(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "M/d"
        return f.string(from: date)
    }
}
