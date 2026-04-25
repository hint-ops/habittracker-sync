import SwiftUI
import SwiftData

struct RelationshipMapView: View {
    @Environment(\.modelContext) private var mc
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \RelationshipNode.updatedAt, order: .reverse) private var people: [RelationshipNode]
    @State private var sel: RelationshipNode? = nil
    @State private var showAdd = false
    @State private var catFilter: RelationshipCategory? = nil
    @State private var statusFilter: RelationshipStatus? = nil

    private var filtered: [RelationshipNode] {
        people.filter { p in
            (catFilter == nil || p.category == catFilter) &&
            (statusFilter == nil || p.status == statusFilter)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                statHeader
                filterBar
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filtered) { p in
                            personCard(p)
                        }
                    }.padding(16)
                }
            }
            .navigationTitle("人間関係マップ").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("閉じる") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) { Button { showAdd = true } label: { Image(systemName: "plus") } }
            }
            .sheet(item: $sel) { p in RelationshipDetailSheet(person: p) }
            .sheet(isPresented: $showAdd) { AddPersonSheet { showAdd = false } }
        }
    }

    private var statHeader: some View {
        HStack(spacing: 10) {
            sp("総人数", "\(people.count)", "person.2.fill", .blue)
            sp("活発", "\(people.filter { $0.status == .active }.count)", "bolt.fill", .green)
            sp("距離", "\(people.filter { $0.status == .faded }.count)", "arrow.down.circle.fill", .orange)
            sp("エピ", "\(people.reduce(0){$0+$1.episodes.count})", "book.fill", .purple)
        }.padding(.horizontal,14).padding(.vertical,10)
    }

    private func sp(_ t: String, _ v: String, _ i: String, _ c: Color) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) { Image(systemName: i).font(.caption2); Text(v).font(.system(size: 13, weight: .bold, design: .rounded)) }.foregroundColor(c)
            Text(t).font(.system(size: 9)).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 8)
        .background(c.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button { catFilter = nil; statusFilter = nil } label: {
                    Text("すべて").font(.caption).fontWeight(.semibold)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(catFilter == nil && statusFilter == nil ? Color.blue : Color.secondary.opacity(0.15), in: Capsule())
                        .foregroundColor(catFilter == nil && statusFilter == nil ? .white : .primary)
                }
                ForEach(RelationshipCategory.allCases) { c in
                    Button { catFilter = (catFilter == c ? nil : c) } label: {
                        HStack(spacing: 4) { Image(systemName: c.icon).font(.caption2); Text(c.rawValue).font(.caption) }
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(catFilter == c ? c.color : Color.secondary.opacity(0.15), in: Capsule())
                            .foregroundColor(catFilter == c ? .white : .primary)
                    }
                }
            }.padding(.horizontal,14)
        }.padding(.bottom, 8)
    }

    private func personCard(_ p: RelationshipNode) -> some View {
        Button { sel = p } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle().fill(p.category.color.opacity(0.2)).frame(width: 44, height: 44)
                        Text(p.avatarEmoji).font(.system(size: 22))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(p.name).font(.system(size: 16, weight: .semibold))
                        Text(p.category.rawValue).font(.caption2).foregroundColor(.secondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(p.status.label).font(.caption2).fontWeight(.bold).foregroundColor(p.status.color)
                        Text(p.energyFlow.emoji).font(.caption)
                    }
                }
                HStack(spacing: 16) {
                    miniBar(label: "親密度", value: p.intimacy, color: .pink)
                    miniBar(label: "信頼度", value: p.trust, color: .blue)
                    if let d = p.daysSinceMet { Text("\(d)日目").font(.caption2).foregroundColor(.secondary) }
                }
                if let goal = p.growthGoal, !goal.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "chart.line.uptrend.xyaxis").font(.caption2).foregroundColor(.orange)
                        Text("目標: \(goal)").font(.caption2).foregroundColor(.orange)
                        Spacer()
                        Text("回数: \(p.contactCount)").font(.caption2).foregroundColor(.secondary)
                    }
                }
                if !p.episodes.isEmpty {
                    Text("\(p.episodes.first!.moodEmoji) \(p.episodes.first!.title)")
                        .font(.caption).foregroundColor(.secondary).lineLimit(1)
                }
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemGroupedBackground)))
        }.buttonStyle(.plain)
    }

    private func miniBar(label: String, value: Int, color: Color) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 2) {
                ForEach(1...10, id: \.self) { i in
                    Rectangle().fill(i <= value ? color : Color.secondary.opacity(0.15)).frame(width: 4, height: 8).cornerRadius(2)
                }
            }
            Text(label).font(.system(size: 9)).foregroundColor(.secondary)
        }
    }
}

struct RelationshipDetailSheet: View {
    let person: RelationshipNode
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var mc
    @State private var note = ""
    @State private var title = ""
    @State private var mood = 3
    @State private var energy: EnergyFlow = .neutral

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    HStack(spacing: 12) {
                        Text(person.avatarEmoji).font(.system(size: 44))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(person.name).font(.system(size: 20, weight: .bold))
                            Text(person.category.rawValue).font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(person.status.label).font(.caption).fontWeight(.bold).foregroundColor(person.status.color)
                            Text("\(person.energyFlow.emoji) \(person.energyFlow.label)").font(.caption)
                        }
                    }
                    HStack(spacing: 16) {
                        VStack(spacing: 2) { Text("\(person.intimacy)").font(.title2).fontWeight(.bold).foregroundColor(.pink); Text("親密度").font(.caption2).foregroundColor(.secondary) }
                        VStack(spacing: 2) { Text("\(person.trust)").font(.title2).fontWeight(.bold).foregroundColor(.blue); Text("信頼度").font(.caption2).foregroundColor(.secondary) }
                        VStack(spacing: 2) { Text("\(person.contactCount)").font(.title2).fontWeight(.bold).foregroundColor(.orange); Text("接触回").font(.caption2).foregroundColor(.secondary) }
                    }
                    if let goal = person.growthGoal, !goal.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "target").font(.caption2).foregroundColor(.orange)
                            Text("成長目標: \(goal)").font(.caption).foregroundColor(.orange)
                        }
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        Text("エピソード追加").font(.system(size: 14, weight: .bold)).foregroundColor(.secondary)
                        TextField("タイトル", text: $title)
                            .padding(8).background(RoundedRectangle(cornerRadius: 8).fill(Color(.tertiarySystemGroupedBackground)))
                        TextEditor(text: $note).frame(height: 80)
                            .padding(8).background(RoundedRectangle(cornerRadius: 8).fill(Color(.tertiarySystemGroupedBackground)))
                        HStack {
                            Text("気分: \(mood)").font(.caption)
                            Slider(value: .init(get: { Double(mood) }, set: { mood = Int($0) }), in: 1...5, step: 1)
                        }
                        Picker("エネルギー", selection: $energy) {
                            ForEach(EnergyFlow.allCases, id: \.self) { e in Text("\(e.emoji) \(e.label)").tag(e) }
                        }.pickerStyle(.segmented)
                        Button("追加") {
                            let e = RelationshipEpisode(date: Date(), title: title, content: note, mood: mood, energyFlowRaw: energy.rawValue, lesson: "", tags: [])
                            person.addEpisode(e)
                            person.contactCount += 1
                            person.lastContactDate = Date()
                            if person.intimacy < person.growthTargetIntimacy {
                                let newInt = min(10, person.intimacy + max(1, Int(Double(person.growthTargetIntimacy - person.intimacy) * person.growthRate)))
                                person.intimacy = newInt
                            }
                            try? mc.save()
                            note = ""; title = ""
                        }.buttonStyle(.borderedProminent)
                    }.padding(16).background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemGroupedBackground)))
                    if !person.episodes.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("エピソード履歴").font(.system(size: 14, weight: .bold)).foregroundColor(.secondary)
                            ForEach(person.episodes) { e in
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(e.date, style: .date).font(.caption).foregroundColor(.secondary)
                                        Spacer()
                                        Text("\(e.moodEmoji) \(e.energyFlow.emoji)").font(.caption)
                                    }
                                    if !e.title.isEmpty { Text(e.title).font(.system(size: 14, weight: .semibold)) }
                                    Text(e.content).font(.system(size: 13)).foregroundColor(.secondary)
                                }.padding(10).background(RoundedRectangle(cornerRadius: 8).fill(Color(.tertiarySystemGroupedBackground)))
                            }
                        }.padding(16).background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemGroupedBackground)))
                    }
                }.padding(20)
            }
            .navigationTitle(person.name).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("閉じる") { dismiss() } } }
        }
    }
}

struct AddPersonSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var mc
    @State private var name = ""
    @State private var cat: RelationshipCategory = .friend
    @State private var goal = ""
    var onDone: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("基本情報") {
                    TextField("名前", text: $name)
                    Picker("カテゴリ", selection: $cat) {
                        ForEach(RelationshipCategory.allCases) { c in Text(c.rawValue).tag(c) }
                    }
                }
                Section("成長計画（任意）") {
                    TextField("目標（例: お酒に連れていく）", text: $goal)
                }
            }
            .navigationTitle("関係を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("キャンセル") { dismiss(); onDone() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let p = RelationshipNode(name: name, category: cat, growthGoal: goal.isEmpty ? nil : goal)
                        mc.insert(p); try? mc.save()
                        dismiss(); onDone()
                    }.disabled(name.isEmpty)
                }
            }
        }
    }
}
