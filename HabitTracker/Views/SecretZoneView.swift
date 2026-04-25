import SwiftUI
import SwiftData

struct SecretZoneView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SecretZoneEntry.createdAt, order: .reverse) private var entries: [SecretZoneEntry]
    @Query(sort: \SecretZoneNote.createdAt, order: .reverse) private var allNotes: [SecretZoneNote]
    @State private var showingNewEntrySheet = false
    @State private var showingResetAlert = false
    @State private var showingAddNoteSheet = false
    @State private var selectedGoalDays = 30
    var activeEntry: SecretZoneEntry? { entries.first(where: \.isActive) }
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                if let entry = activeEntry {
                    activeEntrySection(entry: entry)
                    heatmapSection(entry: entry)
                    notesSection(entry: entry)
                } else { emptySection }
                historySection
            }.padding(.vertical, 20).padding(.horizontal, 16)
        }
        .background(Color(.systemBackground).ignoresSafeArea())
        .alert("リセットしますか？", isPresented: $showingResetAlert) {
            Button("キャンセル", role: .cancel) {}
            Button("リセット", role: .destructive) { resetActiveEntry() }
        } message: { Text("現在の連続記録をリセットします。この操作は取り消せません。") }
        .sheet(isPresented: $showingNewEntrySheet) {
            NewSecretZoneEntrySheet(goalDays: $selectedGoalDays) { goal in createNewEntry(goalDays: goal) }
        }
        .sheet(isPresented: $showingAddNoteSheet) {
            if let entry = activeEntry { AddSecretNoteSheet(entry: entry) }
        }
    }

    private func activeEntrySection(entry: SecretZoneEntry) -> some View {
        VStack(spacing: 20) {
            VStack(spacing: 8) {
                Text("\(entry.currentStreak)")
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .foregroundStyle(LinearGradient(colors: [.purple, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing))
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill").font(.title3).foregroundColor(.orange)
                    Text("連続日数").font(.title3).fontWeight(.semibold)
                }
            }
            if entry.goalDays > 0 {
                VStack(spacing: 8) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 10).fill(Color(.tertiarySystemFill)).frame(height: 16)
                            RoundedRectangle(cornerRadius: 10).fill(LinearGradient(colors: [.purple, .indigo], startPoint: .leading, endPoint: .trailing))
                                .frame(width: geo.size.width * CGFloat(entry.progressToGoal), height: 16)
                                .animation(.easeInOut(duration: 0.5), value: entry.progressToGoal)
                        }
                    }.frame(height: 16)
                    HStack {
                        Text("目標: \(entry.goalDays)日").font(.caption).foregroundColor(.secondary)
                        Spacer()
                        Text("\(Int(entry.progressToGoal * 100))%").font(.caption).fontWeight(.bold).foregroundColor(.purple)
                    }
                }
            }
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                StatPill(icon: "trophy.fill", value: "\(entry.bestStreak)", label: "最高記録", color: .yellow)
                StatPill(icon: "arrow.counterclockwise", value: "\(entry.totalResets)", label: "リセット回数", color: .orange)
                StatPill(icon: "calendar", value: formatDate(entry.startDate), label: "開始日", color: .cyan)
                StatPill(icon: "note.text", value: "\(entry.notes.count)", label: "メモ", color: .green)
            }
            HStack(spacing: 12) {
                Button { showingAddNoteSheet = true } label: {
                    Label("メモ", systemImage: "square.and.pencil").font(.subheadline.weight(.semibold)).foregroundColor(.purple)
                        .frame(maxWidth: .infinity).frame(height: 46).background(Color.purple.opacity(0.12)).cornerRadius(12)
                }
                Button { showingResetAlert = true } label: {
                    Label("リセット", systemImage: "arrow.counterclockwise.circle.fill").font(.subheadline.weight(.semibold)).foregroundColor(.red)
                        .frame(maxWidth: .infinity).frame(height: 46).background(Color.red.opacity(0.12)).cornerRadius(12)
                }
            }
        }
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 24).fill(Color(.secondarySystemGroupedBackground)).shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4))
    }

    private var emptySection: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle().fill(LinearGradient(colors: [.purple.opacity(0.2), .indigo.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: 120, height: 120)
                Image(systemName: "bolt.heart.fill").font(.system(size: 50))
                    .foregroundStyle(LinearGradient(colors: [.purple, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing))
            }
            VStack(spacing: 8) {
                Text("新しい挑戦を始めよう").font(.title2.bold())
                Text("精力を集中させて、より良い自分へ。\n連続日数を記録して成長を実感しよう。").font(.subheadline).foregroundColor(.secondary).multilineTextAlignment(.center).lineSpacing(4)
            }
            Button { showingNewEntrySheet = true } label: {
                Label("新規エントリーを作成", systemImage: "plus.circle.fill").font(.headline).foregroundColor(.white)
                    .frame(maxWidth: .infinity).frame(height: 54)
                    .background(LinearGradient(colors: [.purple, .indigo], startPoint: .leading, endPoint: .trailing))
                    .cornerRadius(16).shadow(color: .purple.opacity(0.4), radius: 12, x: 0, y: 6)
            }
        }
        .padding(30)
        .background(RoundedRectangle(cornerRadius: 24).fill(Color(.secondarySystemGroupedBackground)).shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4))
    }

    private func heatmapSection(entry: SecretZoneEntry) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("ヒートマップ").font(.title3.bold()); Spacer()
                HStack(spacing: 4) {
                    Circle().fill(Color.purple.opacity(0.6)).frame(width: 10, height: 10)
                    Text("達成").font(.caption2)
                    Circle().fill(Color.red.opacity(0.6)).frame(width: 10, height: 10)
                    Text("リセット").font(.caption2)
                }.foregroundColor(.secondary)
            }
            HeatmapGrid(data: entry.heatmapData(weeks: 12))
        }
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 24).fill(Color(.secondarySystemGroupedBackground)).shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4))
    }

    private func notesSection(entry: SecretZoneEntry) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("最近のメモ").font(.title3.bold()); Spacer()
                Button { showingAddNoteSheet = true } label: {
                    Image(systemName: "plus.circle.fill").font(.title3).foregroundColor(.purple)
                }
            }
            let entryNotes = allNotes.filter { $0.entry?.id == entry.id }.prefix(5)
            if entryNotes.isEmpty {
                Text("まだメモがありません。気分や気づきを残しましょう。").font(.subheadline).foregroundColor(.secondary).multilineTextAlignment(.center).frame(maxWidth: .infinity).padding(.vertical, 20)
            } else {
                VStack(spacing: 10) {
                    ForEach(Array(entryNotes), id: \.id) { note in NoteRow(note: note) }
                }
            }
        }
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 24).fill(Color(.secondarySystemGroupedBackground)).shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4))
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack { Text("過去の記録").font(.title3.bold()); Spacer() }
            if entries.isEmpty {
                Text("履歴はありません").font(.subheadline).foregroundColor(.secondary).frame(maxWidth: .infinity, alignment: .center).padding(.vertical, 20)
            } else {
                VStack(spacing: 8) {
                    ForEach(entries.filter { !$0.isActive }.prefix(5), id: \.id) { entry in HistoryRow(entry: entry) }
                }
            }
        }
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 24).fill(Color(.secondarySystemGroupedBackground)).shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4))
    }

    private func createNewEntry(goalDays: Int) {
        for e in entries where e.isActive { e.isActive = false }
        let newEntry = SecretZoneEntry(startDate: Date(), isActive: true, goalDays: goalDays)
        modelContext.insert(newEntry)
        try? modelContext.save()
    }

    private func resetActiveEntry() {
        guard let entry = activeEntry else { return }
        entry.relapseDates.append(Date())
        try? modelContext.save()
    }

    private func formatDate(_ date: Date) -> String {
        let f = DateFormatter(); f.locale = Locale(identifier: "ja_JP"); f.dateStyle = .short; return f.string(from: date)
    }
}

struct HeatmapGrid: View {
    let data: [Date: Bool?]
    private let weeks = 12
    private let days = 7
    var body: some View {
        let sorted = data.keys.sorted()
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 3), count: weeks), spacing: 3) {
            ForEach(0..<(weeks * days), id: \.self) { index in
                let dayIndex = index % days
                let weekIndex = index / days
                let flatIndex = weekIndex + dayIndex * weeks
                if flatIndex < sorted.count {
                    let date = sorted[flatIndex]
                    let value = data[date] ?? nil
                    RoundedRectangle(cornerRadius: 2).fill(cellColor(for: value)).frame(height: 14)
                } else {
                    RoundedRectangle(cornerRadius: 2).fill(Color.clear).frame(height: 14)
                }
            }
        }
    }
    private func cellColor(for value: Bool?) -> Color {
        guard let value else { return Color(.systemFill) }
        return value ? Color.purple.opacity(0.6) : Color.red.opacity(0.5)
    }
}

struct NoteRow: View {
    let note: SecretZoneNote
    var body: some View {
        HStack(spacing: 10) {
            Text(note.mood.emoji).font(.title3)
            VStack(alignment: .leading, spacing: 2) {
                Text(note.note).font(.subheadline).lineLimit(2)
                Text(formatDate(note.date)).font(.caption2).foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.tertiarySystemFill)))
    }
    private func formatDate(_ date: Date) -> String {
        let f = DateFormatter(); f.locale = Locale(identifier: "ja_JP"); f.dateStyle = .short; f.timeStyle = .short; return f.string(from: date)
    }
}

struct HistoryRow: View {
    let entry: SecretZoneEntry
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: entry.type.icon).font(.title3).foregroundColor(.secondary).frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(entry.bestStreak)日間の記録").font(.subheadline.weight(.semibold))
                Text("開始: \(formatDate(entry.startDate)) · リセット: \(entry.totalResets)回").font(.caption).foregroundColor(.secondary)
            }
            Spacer()
            Text("完了").font(.caption2.weight(.bold)).foregroundColor(.white).padding(.horizontal, 8).padding(.vertical, 4).background(Color.gray.opacity(0.5)).cornerRadius(6)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.tertiarySystemFill)))
    }
    private func formatDate(_ date: Date) -> String {
        let f = DateFormatter(); f.locale = Locale(identifier: "ja_JP"); f.dateStyle = .short; return f.string(from: date)
    }
}

struct NewSecretZoneEntrySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var goalDays: Int
    let onCreate: (Int) -> Void
    let goalOptions = [7, 14, 30, 60, 90, 180, 365]
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("目標設定")) {
                    Picker("目標日数", selection: $goalDays) {
                        ForEach(goalOptions, id: \.self) { days in Text("\(days)日").tag(days) }
                    }.pickerStyle(.wheel)
                }
                Section(footer: Text("目標を達成すると新しい挑戦に進めます。リセットしても記録は残ります。")) {
                    EmptyView()
                }
            }
            .navigationTitle("新しい挑戦")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("キャンセル") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("開始") {
                        onCreate(goalDays)
                        dismiss()
                    }.fontWeight(.bold)
                }
            }
        }
    }
}

struct AddSecretNoteSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let entry: SecretZoneEntry
    @State private var noteText = ""
    @State private var selectedMood: SecretZoneMood = .calm
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("気分")) {
                    Picker("気分", selection: $selectedMood) {
                        ForEach(SecretZoneMood.allCases, id: \.self) { mood in
                            HStack(spacing: 8) {
                                Text(mood.emoji)
                                Text(mood.displayName)
                            }.tag(mood)
                        }
                    }.pickerStyle(.segmented)
                }
                Section(header: Text("メモ")) {
                    TextEditor(text: $noteText)
                        .frame(minHeight: 120)
                }
            }
            .navigationTitle("今日の記録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("キャンセル") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveNote()
                        dismiss()
                    }.disabled(noteText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    private func saveNote() {
        let newNote = SecretZoneNote(date: Date(), note: noteText, mood: selectedMood)
        newNote.entry = entry
        modelContext.insert(newNote)
        try? modelContext.save()
    }
}
