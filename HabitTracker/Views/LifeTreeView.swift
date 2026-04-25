import SwiftUI
import SwiftData

struct LifeTreeView: View {
    @Environment(\.modelContext) private var mc
    @Environment(\.dismiss) private var dismiss
    @Query(sort: [SortDescriptor<LifeTreeNodeModel>(\.posY), SortDescriptor<LifeTreeNodeModel>(\.posX)]) private var nodes: [LifeTreeNodeModel]
    @State private var sel: LifeTreeNodeModel? = nil
    @State private var mode: Int = 0
    @State private var ph: LifeTreePhase? = nil
    private var done: Int { nodes.filter { $0.status == .completed }.count }
    private var active: Int { nodes.filter { $0.status == .active }.count }
    private var f: [LifeTreeNodeModel] { ph == nil ? nodes : nodes.filter { $0.phase == ph } }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    sp("達成", "\(done)/\(nodes.count)", "checkmark.seal.fill", .green)
                    sp("進行中", "\(active)", "flame.fill", .orange)
                    sp("エピソード", "\(nodes.reduce(0){$0+$1.entries.count})", "book.fill", .blue)
                }.padding(.horizontal,14).padding(.vertical,10)
                Picker("", selection: $mode) { Text("ツリー").tag(0); Text("リスト").tag(1) }
                    .pickerStyle(.segmented).padding(.horizontal,14).padding(.bottom,8)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ch("すべて", nil)
                        ForEach(LifeTreePhase.allCases) { ch($0.rawValue, $0) }
                    }.padding(.horizontal,14)
                }.padding(.bottom,8)
                if mode == 0 { tree } else { list }
            }
            .navigationTitle("人生成長ツリー").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("閉じる"){dismiss()} } }
            .onAppear { LifeTreeNodeModel.seedCatalogIfNeeded(context: mc) }
            .sheet(item: $sel) { n in LTDetailSheet(node: n) }
        }
    }

    private func sp(_ t: String, _ v: String, _ i: String, _ c: Color) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) { Image(systemName: i).font(.caption2); Text(v).font(.system(size: 13, weight: .bold, design: .rounded)) }.foregroundColor(c)
            Text(t).font(.system(size: 9)).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 8)
        .background(c.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
    }

    private func ch(_ t: String, _ p: LifeTreePhase?) -> some View {
        let s = ph == p
        return Button { ph = p } label: {
            HStack(spacing: 4) {
                if let x = p { Image(systemName: x.icon).font(.caption2) }
                Text(t).font(.caption).fontWeight(.semibold)
            }
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(s ? (p?.color ?? .purple) : Color.secondary.opacity(0.15), in: Capsule())
            .foregroundColor(s ? .white : .primary)
        }
    }

    private var tree: some View {
        ScrollView([.horizontal, .vertical], showsIndicators: false) {
            ZStack {
                Canvas { ctx, size in
                    let d = poss()
                    for n in f {
                        guard let to = d[n.nodeID] else { continue }
                        for pr in n.prerequisiteIDs {
                            guard let fr = d[pr] else { continue }
                            var p = Path(); p.move(to: fr)
                            let m = CGPoint(x: (fr.x + to.x)/2, y: (fr.y + to.y)/2 + 20)
                            p.addQuadCurve(to: to, control: m)
                            let ok = nodes.first { $0.nodeID == pr }?.status == .completed
                            ctx.stroke(p, with: .color(ok ? .green.opacity(0.5) : .secondary.opacity(0.3)),
                                       style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: ok ? [] : [4,4]))
                        }
                    }
                }.frame(width: 910, height: 1040)
                ForEach(f) { n in
                    LTNodeView(node: n) { sel = n }
                        .position(x: n.posX*140+70, y: n.posY*160+80)
                }
            }.frame(width: 910, height: 1040)
        }
    }

    private func poss() -> [String: CGPoint] {
        var d: [String: CGPoint] = [:]
        for n in f { d[n.nodeID] = CGPoint(x: n.posX*140+70, y: n.posY*160+80) }
        return d
    }

    private var list: some View {
        List {
            ForEach(LifeTreePhase.allCases) { p in
                let a = nodes.filter { $0.phase == p && (ph == nil || ph == p) }
                if !a.isEmpty {
                    Section(header: Text(p.rawValue).foregroundColor(p.color)) {
                        ForEach(a) { n in
                            Button { sel = n } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: LifeTreeView.icn(n.status)).foregroundColor(n.color)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(n.title).font(.system(size: 15, weight: .semibold))
                                        if !n.subtitle.isEmpty { Text(n.subtitle).font(.caption2).foregroundColor(.secondary) }
                                    }
                                    Spacer()
                                    if n.status == .completed { Image(systemName: "checkmark.circle.fill").foregroundColor(.green) }
                                    else if n.status == .active { Image(systemName: "flame.fill").foregroundColor(.orange) }
                                }
                            }.buttonStyle(.plain)
                        }
                    }
                }
            }
        }.listStyle(.plain)
    }

    static func icn(_ s: LifeTreeStatus) -> String {
        switch s { case .locked: return "lock.fill"; case .unlocked: return "circle"; case .active: return "flame"; case .completed: return "checkmark.circle" }
    }
}

struct LTNodeView: View {
    let node: LifeTreeNodeModel
    var onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 6) {
                ZStack {
                    Circle().stroke(Color.secondary.opacity(0.2), lineWidth: 4).frame(width: 68, height: 68)
                    Circle().trim(from: 0, to: max(0.02, node.progressToComplete))
                        .stroke(node.color, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 68, height: 68).rotationEffect(.degrees(-90))
                    Circle().fill(node.status == .locked ? Color.secondary.opacity(0.35) : node.color.opacity(0.9))
                        .frame(width: 56, height: 56)
                        .shadow(color: node.status == .locked ? .clear : node.color.opacity(0.4), radius: 8)
                    Image(systemName: LifeTreeView.icn(node.status)).font(.system(size: 22, weight: .bold)).foregroundColor(.white)
                    if node.entries.count > 0 {
                        Text("\(node.entries.count)").font(.system(size: 10, weight: .black, design: .rounded)).foregroundColor(.white)
                            .frame(width: 18, height: 18).background(Color.orange, in: Circle())
                            .overlay(Circle().stroke(.white, lineWidth: 1.5)).offset(x: 22, y: -22)
                    }
                }
                Text(node.title).font(.system(size: 10, weight: .semibold)).foregroundColor(.primary)
                    .multilineTextAlignment(.center).lineLimit(2).frame(width: 100)
            }
        }.buttonStyle(.plain)
    }
}

struct LTDetailSheet: View {
    let node: LifeTreeNodeModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var mc
    @State private var note = ""
    @State private var mood = 3

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ZStack {
                        Circle().fill(node.color.opacity(0.15)).frame(width: 80, height: 80)
                        Image(systemName: LifeTreeView.icn(node.status)).font(.system(size: 32)).foregroundColor(node.color)
                    }
                    VStack(spacing: 4) {
                        Text(node.title).font(.system(size: 20, weight: .bold, design: .rounded))
                        if !node.subtitle.isEmpty { Text(node.subtitle).font(.system(size: 14)).foregroundColor(.secondary) }
                    }
                    Text(node.detail).font(.system(size: 15)).foregroundColor(.primary)
                        .multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16).background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemGroupedBackground)))
                    Picker("状態", selection: Binding(get: { node.status }, set: { node.status = $0; try? mc.save() })) {
                        ForEach(LifeTreeStatus.allCases, id: \.self) { s in Text(s.label).tag(s) }
                    }.pickerStyle(.segmented).padding(.horizontal)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("エピソードを追加").font(.system(size: 14, weight: .bold)).foregroundColor(.secondary)
                        TextEditor(text: $note).frame(height: 80)
                            .padding(8).background(RoundedRectangle(cornerRadius: 8).fill(Color(.tertiarySystemGroupedBackground)))
                        HStack {
                            Text("気分: \(mood)").font(.caption)
                            Slider(value: .init(get: { Double(mood) }, set: { mood = Int($0) }), in: 1...5, step: 1)
                        }
                        Button("追加") {
                            let e = LifeTreeEntry(date: Date(), note: note, insight: "", mood: mood)
                            node.addEntry(e); try? mc.save(); note = ""
                        }.buttonStyle(.borderedProminent)
                    }.padding(16).background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemGroupedBackground)))
                    if !node.entries.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("過去のエピソード").font(.system(size: 14, weight: .bold)).foregroundColor(.secondary)
                            ForEach(node.entries) { e in
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(e.date, style: .date).font(.caption).foregroundColor(.secondary)
                                        Spacer()
                                        Text(e.moodEmoji).font(.caption)
                                    }
                                    Text(e.note).font(.system(size: 14))
                                }.padding(10).background(RoundedRectangle(cornerRadius: 8).fill(Color(.tertiarySystemGroupedBackground)))
                            }
                        }.padding(16).background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemGroupedBackground)))
                    }
                }.padding(20)
            }
            .navigationTitle(node.phase.rawValue).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("閉じる") { dismiss() } } }
        }
    }
}
