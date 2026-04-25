import SwiftUI
import SwiftData

/// スキルの詳細＋練習ログ＋練習記録シート
struct SkillDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let skill: NeuralSkill
    let allSkills: [NeuralSkill]

    @State private var showLogSheet = false

    private var prereqs: [NeuralSkill] {
        skill.prerequisiteIDs.compactMap { id in allSkills.first { $0.id == id } }
    }
    private var unlocks: [NeuralSkill] {
        allSkills.filter { $0.prerequisiteIDs.contains(skill.id) }
    }
    private var isUnlocked: Bool {
        prereqs.allSatisfy { $0.xp >= 10 }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    headerCard
                    progressCard
                    descriptionCard
                    if !prereqs.isEmpty {
                        prereqCard
                    }
                    if !unlocks.isEmpty {
                        unlocksCard
                    }
                    practiceLogCard
                }
                .padding(16)
            }
            .navigationTitle(skill.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("閉じる") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        skill.pinned.toggle()
                        try? modelContext.save()
                    } label: {
                        Image(systemName: skill.pinned ? "pin.fill" : "pin")
                    }
                }
            }
            .sheet(isPresented: $showLogSheet) {
                LogPracticeSheet(skill: skill) {
                    try? modelContext.save()
                }
            }
        }
    }

    // MARK: - Header

    private var headerCard: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(skill.category.color.opacity(0.9))
                    .frame(width: 76, height: 76)
                    .shadow(color: skill.category.color.opacity(0.4), radius: 10)
                Image(systemName: skill.iconName)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: skill.category.icon)
                        .font(.caption2)
                    Text(skill.category.rawValue).font(.caption2).fontWeight(.semibold)
                }
                .foregroundColor(skill.category.color)
                Text(skill.name).font(.title3).fontWeight(.bold)
                Text(skill.subtitle).font(.subheadline).foregroundColor(.secondary)
            }
            Spacer()
        }
    }

    // MARK: - Progress

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("現在レベル").font(.caption2).foregroundColor(.secondary)
                    Text("Lv \(max(0, skill.level.rawValue)) · \(skill.level.label)")
                        .font(.title3).fontWeight(.bold)
                        .foregroundColor(skill.category.color)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("累計XP").font(.caption2).foregroundColor(.secondary)
                    Text("\(skill.xp) XP")
                        .font(.title3).fontWeight(.bold)
                        .monospacedDigit()
                }
            }
            if skill.level != .mastery {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("次のレベルまで").font(.caption2).foregroundColor(.secondary)
                        Spacer()
                        Text("\(skill.level.nextXP - skill.xp) XP")
                            .font(.caption2).fontWeight(.bold).foregroundColor(skill.category.color)
                    }
                    ProgressView(value: skill.progressToNext).tint(skill.category.color)
                }
            } else {
                HStack {
                    Image(systemName: "crown.fill").foregroundColor(.yellow)
                    Text("このスキルはマスターしました").fontWeight(.semibold)
                }
                .padding(8)
                .background(Color.yellow.opacity(0.15), in: RoundedRectangle(cornerRadius: 8))
            }

            HStack(spacing: 6) {
                ForEach(1...5, id: \.self) { lv in
                    VStack(spacing: 2) {
                        Circle()
                            .fill(lv <= skill.level.rawValue ? skill.category.color : Color.secondary.opacity(0.2))
                            .frame(width: 16, height: 16)
                        Text("\(lv)").font(.system(size: 9)).foregroundColor(.secondary)
                    }
                    if lv < 5 {
                        Rectangle()
                            .fill(lv < skill.level.rawValue ? skill.category.color : Color.secondary.opacity(0.2))
                            .frame(height: 2)
                    }
                }
            }

            if isUnlocked {
                Button {
                    showLogSheet = true
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("練習を記録").fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(skill.category.color, in: Capsule())
                    .foregroundColor(.white)
                }
            } else {
                HStack {
                    Image(systemName: "lock.fill")
                    Text("前提スキルを習得してください").fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.secondary.opacity(0.15), in: Capsule())
                .foregroundColor(.secondary)
            }
        }
        .padding(16)
        .background(skill.category.color.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Description

    private var descriptionCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("解説", systemImage: "text.book.closed.fill")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.primary)
            Text(skill.detail)
                .font(.subheadline)
                .foregroundColor(.primary.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
            Text("レベル状態: \(skill.level.description)")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.top, 4)
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Prereq

    private var prereqCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("前提スキル", systemImage: "arrow.up.forward.square.fill")
                .font(.system(size: 13, weight: .bold))
            ForEach(prereqs) { p in
                HStack(spacing: 8) {
                    Image(systemName: p.xp >= 10 ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(p.xp >= 10 ? .green : .secondary)
                    Text(p.name).font(.subheadline)
                    Spacer()
                    Text("Lv \(max(0, p.level.rawValue))")
                        .font(.caption).fontWeight(.semibold)
                        .foregroundColor(p.category.color)
                }
                .padding(8)
                .background(Color.secondary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    // MARK: - Unlocks

    private var unlocksCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("このスキルで解放", systemImage: "key.fill")
                .font(.system(size: 13, weight: .bold))
            ForEach(unlocks) { u in
                HStack(spacing: 8) {
                    Image(systemName: u.iconName)
                        .foregroundColor(u.category.color)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(u.name).font(.subheadline)
                        Text(u.subtitle).font(.caption2).foregroundColor(.secondary).lineLimit(1)
                    }
                    Spacer()
                }
                .padding(8)
                .background(u.category.color.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    // MARK: - Practice log

    private var practiceLogCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("練習ログ (\(skill.practiceLog.count)回)", systemImage: "calendar")
                .font(.system(size: 13, weight: .bold))
            if skill.practiceLog.isEmpty {
                Text("まだ記録がありません")
                    .font(.caption).foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(14)
                    .background(Color.secondary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
            } else {
                ForEach(skill.practiceLog.prefix(10)) { entry in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(entry.date.formatted(.dateTime.month().day().hour().minute()))
                                .font(.caption).foregroundColor(.secondary)
                            Spacer()
                            Text("+\(entry.xpEarned) XP")
                                .font(.caption).fontWeight(.bold)
                                .foregroundColor(skill.category.color)
                        }
                        HStack(spacing: 4) {
                            Text("\(entry.durationMin)分").font(.subheadline).fontWeight(.semibold)
                            Text("·").foregroundColor(.secondary)
                            HStack(spacing: 2) {
                                ForEach(1...5, id: \.self) { i in
                                    Image(systemName: i <= entry.quality ? "star.fill" : "star")
                                        .font(.caption2)
                                        .foregroundColor(i <= entry.quality ? .yellow : .secondary.opacity(0.4))
                                }
                            }
                        }
                        if !entry.notes.isEmpty {
                            Text(entry.notes).font(.caption).foregroundColor(.secondary).lineLimit(2)
                        }
                    }
                    .padding(10)
                    .background(Color.secondary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
                }
            }
        }
    }
}

// MARK: - Log Practice Sheet

struct LogPracticeSheet: View {
    @Environment(\.dismiss) private var dismiss
    let skill: NeuralSkill
    var onSave: () -> Void

    @State private var duration: Double = 10
    @State private var quality: Int = 3
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Image(systemName: skill.iconName)
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(skill.category.color, in: Circle())
                        VStack(alignment: .leading, spacing: 1) {
                            Text(skill.name).font(.headline)
                            Text(skill.category.rawValue).font(.caption).foregroundColor(.secondary)
                        }
                    }
                }

                Section("練習時間") {
                    HStack {
                        Text("\(Int(duration)) 分")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(skill.category.color)
                            .monospacedDigit()
                        Spacer()
                    }
                    Slider(value: $duration, in: 1...60, step: 1) {
                        Text("時間")
                    } minimumValueLabel: {
                        Text("1分").font(.caption2)
                    } maximumValueLabel: {
                        Text("60分").font(.caption2)
                    }
                    .tint(skill.category.color)
                }

                Section("感触 (クオリティ)") {
                    HStack {
                        ForEach(1...5, id: \.self) { i in
                            Button {
                                quality = i
                            } label: {
                                VStack(spacing: 2) {
                                    Image(systemName: i <= quality ? "star.fill" : "star")
                                        .font(.title2)
                                        .foregroundColor(i <= quality ? .yellow : .secondary.opacity(0.4))
                                    Text(qualityLabel(i))
                                        .font(.system(size: 9))
                                        .foregroundColor(.secondary)
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Section("メモ (任意)") {
                    TextField("何を意識したか、次回へのヒントなど", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section {
                    HStack {
                        Text("獲得XP予定")
                        Spacer()
                        Text("+\(predictedXP) XP")
                            .fontWeight(.bold)
                            .foregroundColor(skill.category.color)
                    }
                }
            }
            .navigationTitle("練習を記録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存") { save() }.fontWeight(.bold)
                }
            }
        }
    }

    private var predictedXP: Int {
        SkillPracticeEntry(date: Date(), durationMin: Int(duration), quality: quality, notes: notes).xpEarned
    }

    private func qualityLabel(_ n: Int) -> String {
        switch n {
        case 1: return "困難"
        case 2: return "苦戦"
        case 3: return "普通"
        case 4: return "良好"
        case 5: return "容易"
        default: return ""
        }
    }

    private func save() {
        let entry = SkillPracticeEntry(
            date: Date(),
            durationMin: Int(duration),
            quality: quality,
            notes: notes
        )
        skill.addPractice(entry)
        onSave()
        dismiss()
    }
}
