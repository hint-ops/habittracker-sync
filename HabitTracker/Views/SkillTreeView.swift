import SwiftUI
import SwiftData

/// 神経スキルツリーのメイン画面
struct SkillTreeView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: [SortDescriptor(\NeuralSkill.categoryRaw), SortDescriptor(\NeuralSkill.posY)])
    private var allSkills: [NeuralSkill]

    @State private var selectedSkill: NeuralSkill?
    @State private var filterCategory: SkillCategory? = nil
    @State private var viewMode: ViewMode = .tree

    enum ViewMode: String, CaseIterable {
        case tree = "ツリー"
        case list = "リスト"
        case stats = "統計"
    }

    // MARK: - Computed

    private var totalXP: Int {
        allSkills.reduce(0) { $0 + $1.xp }
    }

    private var masteredCount: Int {
        allSkills.filter { $0.level == .mastery }.count
    }

    private var unlockedCount: Int {
        allSkills.filter { isUnlocked($0) }.count
    }

    private var avgLevel: Double {
        guard !allSkills.isEmpty else { return 0 }
        let total = allSkills.reduce(0) { $0 + max(0, $1.level.rawValue) }
        return Double(total) / Double(allSkills.count)
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                headerStats
                modePicker
                content
            }
            .navigationTitle("神経スキルツリー")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("閉じる") { dismiss() }
                }
            }
            .onAppear {
                SkillCatalog.seedIfNeeded(context: modelContext)
            }
            .sheet(item: $selectedSkill) { skill in
                SkillDetailView(skill: skill, allSkills: allSkills)
            }
        }
    }

    // MARK: - Header

    private var headerStats: some View {
        HStack(spacing: 10) {
            statPill(title: "総XP", value: "\(totalXP)", icon: "sparkles", color: .purple)
            statPill(title: "習得", value: "\(unlockedCount)/\(allSkills.count)", icon: "checkmark.seal", color: .blue)
            statPill(title: "マスター", value: "\(masteredCount)", icon: "crown.fill", color: .yellow)
            statPill(title: "平均Lv", value: String(format: "%.1f", avgLevel), icon: "chart.bar.fill", color: .green)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private func statPill(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.caption2)
                Text(value).font(.system(size: 13, weight: .bold, design: .rounded)).monospacedDigit()
            }
            .foregroundColor(color)
            Text(title).font(.system(size: 9)).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
    }

    private var modePicker: some View {
        Picker("", selection: $viewMode) {
            ForEach(ViewMode.allCases, id: \.self) { mode in
                Text(mode.rawValue).tag(mode)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 14)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private var content: some View {
        switch viewMode {
        case .tree:
            treeView
        case .list:
            listView
        case .stats:
            statsView
        }
    }

    // MARK: - Tree View

    private var treeView: some View {
        ScrollView([.horizontal, .vertical], showsIndicators: false) {
            ZStack {
                // Prereq connection lines
                Canvas { ctx, size in
                    let positions = buildPositions()
                    for skill in allSkills {
                        guard let to = positions[skill.id] else { continue }
                        for prereqID in skill.prerequisiteIDs {
                            guard let from = positions[prereqID] else { continue }
                            var path = Path()
                            path.move(to: from)
                            // Bezier curve between nodes
                            let mid = CGPoint(x: (from.x + to.x) / 2, y: (from.y + to.y) / 2 + 20)
                            path.addQuadCurve(to: to, control: mid)
                            let isSatisfied = (allSkills.first { $0.id == prereqID }?.xp ?? 0) >= 10
                            ctx.stroke(path,
                                       with: .color(isSatisfied ? .green.opacity(0.5) : .secondary.opacity(0.3)),
                                       style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: isSatisfied ? [] : [4, 4]))
                        }
                    }
                }
                .frame(width: 7 * 140, height: 5 * 180)

                // Nodes
                ForEach(allSkills) { skill in
                    SkillNodeView(skill: skill, unlocked: isUnlocked(skill)) {
                        selectedSkill = skill
                    }
                    .position(x: skill.posX * 140 + 70, y: skill.posY * 180 + 90)
                }
            }
            .frame(width: 7 * 140, height: 5 * 180)
        }
    }

    private func buildPositions() -> [String: CGPoint] {
        var dict: [String: CGPoint] = [:]
        for skill in allSkills {
            dict[skill.id] = CGPoint(x: skill.posX * 140 + 70, y: skill.posY * 180 + 90)
        }
        return dict
    }

    // MARK: - List View

    private var listView: some View {
        ScrollView {
            // Category filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip(title: "すべて", category: nil)
                    ForEach(SkillCategory.allCases) { cat in
                        filterChip(title: cat.rawValue, category: cat)
                    }
                }
                .padding(.horizontal, 14)
            }
            .padding(.bottom, 8)

            VStack(spacing: 8) {
                ForEach(filteredSkills) { skill in
                    SkillRowView(skill: skill, unlocked: isUnlocked(skill)) {
                        selectedSkill = skill
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 40)
        }
    }

    private var filteredSkills: [NeuralSkill] {
        if let cat = filterCategory {
            return allSkills.filter { $0.category == cat }
        }
        return allSkills
    }

    private func filterChip(title: String, category: SkillCategory?) -> some View {
        let isSelected = filterCategory == category
        return Button { filterCategory = category } label: {
            HStack(spacing: 4) {
                if let cat = category {
                    Image(systemName: cat.icon).font(.caption2)
                }
                Text(title).font(.caption).fontWeight(.semibold)
            }
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(isSelected ? (category?.color ?? Color.purple) : Color.secondary.opacity(0.15), in: Capsule())
            .foregroundColor(isSelected ? .white : .primary)
        }
    }

    // MARK: - Stats View

    private var statsView: some View {
        ScrollView {
            VStack(spacing: 14) {
                ForEach(SkillCategory.allCases) { cat in
                    categoryStatCard(cat)
                }
            }
            .padding(14)
        }
    }

    private func categoryStatCard(_ cat: SkillCategory) -> some View {
        let skills = allSkills.filter { $0.category == cat }
        let totalPossible = skills.count * SkillLevel.mastery.rawValue
        let current = skills.reduce(0) { $0 + max(0, $1.level.rawValue) }
        let progress = totalPossible > 0 ? Double(current) / Double(totalPossible) : 0

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: cat.icon).foregroundColor(cat.color)
                Text(cat.rawValue).font(.headline)
                Spacer()
                Text("\(Int(progress * 100))%").fontWeight(.bold).foregroundColor(cat.color)
            }
            ProgressView(value: progress).tint(cat.color)
            HStack(spacing: 4) {
                ForEach(skills) { skill in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(levelColor(skill.level, base: cat.color))
                        .frame(height: 14)
                }
            }
        }
        .padding(14)
        .background(cat.color.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
    }

    private func levelColor(_ level: SkillLevel, base: Color) -> Color {
        switch level {
        case .locked, .novice: return Color.secondary.opacity(0.3)
        case .aware: return base.opacity(0.3)
        case .practiced: return base.opacity(0.5)
        case .proficient: return base.opacity(0.7)
        case .integrated: return base.opacity(0.9)
        case .mastery: return base
        }
    }

    // MARK: - Helpers

    func isUnlocked(_ skill: NeuralSkill) -> Bool {
        if skill.prerequisiteIDs.isEmpty { return true }
        for prereq in skill.prerequisiteIDs {
            let p = allSkills.first { $0.id == prereq }
            if (p?.xp ?? 0) < 10 { return false }  // Need at least .aware
        }
        return true
    }
}

// MARK: - Skill Node (tree)

struct SkillNodeView: View {
    let skill: NeuralSkill
    let unlocked: Bool
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 6) {
                ZStack {
                    // Progress ring
                    Circle()
                        .stroke(Color.secondary.opacity(0.2), lineWidth: 4)
                        .frame(width: 68, height: 68)
                    Circle()
                        .trim(from: 0, to: max(0.02, skill.progressToNext))
                        .stroke(skill.category.color, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 68, height: 68)
                        .rotationEffect(.degrees(-90))

                    // Node body
                    Circle()
                        .fill(unlocked ? skill.category.color.opacity(0.9) : Color.secondary.opacity(0.35))
                        .frame(width: 56, height: 56)
                        .shadow(color: unlocked ? skill.category.color.opacity(0.4) : .clear, radius: 8)

                    Image(systemName: unlocked ? skill.iconName : "lock.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)

                    // Level badge
                    if skill.level.rawValue > 0 {
                        Text("\(skill.level.rawValue)")
                            .font(.system(size: 10, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .frame(width: 18, height: 18)
                            .background(Color.orange, in: Circle())
                            .overlay(Circle().stroke(.white, lineWidth: 1.5))
                            .offset(x: 22, y: -22)
                    }
                }
                Text(skill.name)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(width: 100)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Skill Row (list)

struct SkillRowView: View {
    let skill: NeuralSkill
    let unlocked: Bool
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(unlocked ? skill.category.color.opacity(0.9) : Color.secondary.opacity(0.3))
                        .frame(width: 44, height: 44)
                    Image(systemName: unlocked ? skill.iconName : "lock.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(skill.name).font(.system(size: 14, weight: .semibold)).foregroundColor(.primary)
                    Text(skill.subtitle).font(.caption2).foregroundColor(.secondary).lineLimit(1)
                    HStack(spacing: 6) {
                        ForEach(0..<5) { i in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(i < skill.level.rawValue ? skill.category.color : Color.secondary.opacity(0.2))
                                .frame(height: 4)
                        }
                    }
                    .frame(maxWidth: 100)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("Lv \(max(0, skill.level.rawValue))")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(skill.category.color)
                    Text("\(skill.xp) XP")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundColor(.secondary)
                }
            }
            .padding(12)
            .background(skill.category.color.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

}

// MARK: - HST Roadmap View

struct HSTRoadmapView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var root: HSTTreeNode = HSTTreeNode.buildTree()
    @State private var selectedNode: HSTTreeNode? = nil
    @State private var displayMode: DisplayMode = .tree
    @State private var expandAll: Bool = false

    enum DisplayMode: String, CaseIterable {
        case tree = "ツリー"
        case list = "リスト"
        case timeline = "年表"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("表示", selection: $displayMode) {
                    ForEach(DisplayMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.top, 8)

                if displayMode == .tree {
                    treeBody
                } else if displayMode == .list {
                    listBody
                } else {
                    timelineBody
                }
            }
            .navigationTitle("HST進学ロードマップ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("閉じる") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        expandAll.toggle()
                        setExpanded(root, expandAll)
                    } label: {
                        Image(systemName: expandAll ? "arrow.up.backward.and.arrow.down.forward" : "arrow.down.right.and.arrow.up.left")
                            .font(.system(size: 18))
                    }
                }
            }
            .sheet(item: $selectedNode) { node in
                NodeDetailSheet(node: node)
            }
        }
    }

    private var treeBody: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                nodeView(node: root, depth: 0, isLast: true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
    }

    @ViewBuilder
    private func nodeView(node: HSTTreeNode, depth: Int, isLast: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                if !node.children.isEmpty {
                    toggleNode(node)
                }
                selectedNode = node
            } label: {
                HStack(spacing: 12) {
                    ZStack {
                        if depth > 0 {
                            Rectangle()
                                .fill(node.color.opacity(0.3))
                                .frame(width: 2)
                                .offset(y: -20)
                                .frame(height: 40)
                        }
                        Circle()
                            .fill(node.color.opacity(node.isCompleted ? 1.0 : 0.3))
                            .frame(width: 36, height: 36)
                            .overlay(
                                Group {
                                    if node.isCompleted {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(.white)
                                    } else {
                                        Image(systemName: node.icon)
                                            .font(.system(size: 14))
                                            .foregroundColor(node.color)
                                    }
                                }
                            )
                    }
                    .frame(width: 36)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(node.title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.primary)
                        if let subtitle = node.subtitle {
                            Text(subtitle)
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                        }
                    }

                    Spacer()

                    if !node.children.isEmpty {
                        Image(systemName: node.isExpanded ? "chevron.down" : "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.secondary)
                    } else {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 6))
                            .foregroundColor(node.color.opacity(0.5))
                    }
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.secondarySystemGroupedBackground))
                )
            }
            .buttonStyle(.plain)
            .padding(.leading, CGFloat(depth) * 28)

            if node.isExpanded {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(node.children.enumerated()), id: \.offset) { index, child in
                        AnyView(nodeView(node: child, depth: depth + 1, isLast: index == node.children.count - 1))
                    }
                }
            }
        }
    }

    private var listBody: some View {
        List {
            Section {
                ForEach(flatten(root), id: \.id) { node in
                    Button {
                        selectedNode = node
                    } label: {
                        HStack(spacing: 12) {
                            Circle()
                                .fill(node.color.opacity(0.3))
                                .frame(width: 32, height: 32)
                                .overlay(
                                    Image(systemName: node.icon)
                                        .font(.system(size: 12))
                                        .foregroundColor(node.color)
                                )
                            VStack(alignment: .leading, spacing: 2) {
                                Text(node.title)
                                    .font(.system(size: 15, weight: .semibold))
                                if let subtitle = node.subtitle {
                                    Text(subtitle)
                                        .font(.system(size: 11))
                                        .foregroundColor(.secondary)
                                }
                            }
                            Spacer()
                            if node.isCompleted {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .listStyle(.plain)
    }

    private var timelineBody: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(Array(timelineNodes().enumerated()), id: \.offset) { index, node in
                    HStack(spacing: 16) {
                        VStack(spacing: 0) {
                            Circle()
                                .fill(node.color)
                                .frame(width: 14, height: 14)
                                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                            if index < timelineNodes().count - 1 {
                                Rectangle()
                                    .fill(node.color.opacity(0.4))
                                    .frame(width: 2)
                            }
                        }
                        .frame(width: 14)

                        Button {
                            selectedNode = node
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(node.phase.rawValue)
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(node.color)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(node.color.opacity(0.12))
                                    .cornerRadius(4)
                                Text(node.title)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.primary)
                                if let subtitle = node.subtitle {
                                    Text(subtitle)
                                        .font(.system(size: 12))
                                        .foregroundColor(.secondary)
                                }
                                Text(node.detail)
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(.secondarySystemGroupedBackground))
                            )
                        }
                        .buttonStyle(.plain)
                        .padding(.bottom, 12)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
    }

    private func timelineNodes() -> [HSTTreeNode] {
        var result: [HSTTreeNode] = []
        result.append(root)
        for step in root.children {
            result.append(step)
        }
        return result
    }

    private func flatten(_ node: HSTTreeNode) -> [HSTTreeNode] {
        var result = [node]
        for child in node.children {
            result.append(contentsOf: flatten(child))
        }
        return result
    }

    private func toggleNode(_ target: HSTTreeNode) {
        root = mutate(root, targetID: target.id) { $0.isExpanded.toggle() }
    }

    private func setExpanded(_ node: HSTTreeNode, _ expanded: Bool) {
        root = mutate(root, targetID: node.id) { $0.isExpanded = expanded }
        for child in node.children {
            setExpanded(child, expanded)
        }
    }

    private func mutate(_ node: HSTTreeNode, targetID: UUID, mutation: (inout HSTTreeNode) -> Void) -> HSTTreeNode {
        if node.id == targetID {
            var copy = node
            mutation(&copy)
            return copy
        }
        var copy = node
        copy.children = node.children.map { mutate($0, targetID: targetID, mutation: mutation) }
        return copy
    }
}

// MARK: - Node Detail Sheet

struct NodeDetailSheet: View {
    let node: HSTTreeNode
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(node.color.opacity(0.15))
                            .frame(width: 80, height: 80)
                        Image(systemName: node.icon)
                            .font(.system(size: 32))
                            .foregroundColor(node.color)
                    }

                    VStack(spacing: 4) {
                        Text(node.title)
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)
                        if let subtitle = node.subtitle {
                            Text(subtitle)
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }

                    Text(node.detail)
                        .font(.system(size: 15))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.secondarySystemGroupedBackground))
                        )

                    if !node.children.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("次のステップ")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.secondary)
                            ForEach(node.children) { child in
                                HStack(spacing: 10) {
                                    Circle()
                                        .fill(child.color)
                                        .frame(width: 8, height: 8)
                                    Text(child.title)
                                        .font(.system(size: 14))
                                    Spacer()
                                }
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.secondarySystemGroupedBackground))
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(20)
            }
            .navigationTitle(node.phase.rawValue)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }
}
