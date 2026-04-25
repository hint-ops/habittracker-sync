import SwiftUI
import SwiftData

enum MoreDestination: Identifiable {
    case support, report, profile, notifications, bucketList, sportsKnowledge, subcultureKnowledge, quiz, scholarshipTodo, premierLeague, hstRoadmap, habitTree, knowledgeTree, mangaReading, keioSportsClubs
    var id: Self { self }
}

struct MoreView: View {
    @State private var activeSheet: MoreDestination? = nil
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemBackground).ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        moreSection(title: "ツール") {
                            moreRow(icon: "graduationcap.fill", title: "学習サポート", subtitle: "時間割・Gmail TODO・学習タイマー", color: .indigo) {
                                activeSheet = .support
                            }
                            moreRow(icon: "chart.bar.fill", title: "レポート", subtitle: "統計と分析", color: .progressGreen) {
                                activeSheet = .report
                            }
                            moreRow(icon: "list.star", title: "バケットリスト", subtitle: "死ぬまでにやりたいこと", color: .orange) {
                                activeSheet = .bucketList
                            }
                            moreRow(icon: "graduationcap.circle.fill", title: "奨学金 TODO", subtitle: "締切管理・応募進捗", color: .cyan) {
                                activeSheet = .scholarshipTodo
                            }
                            moreRow(icon: "book.closed.fill", title: "漫画読破計画", subtitle: "デスノート・ワンピースなど", color: .indigo) {
                                activeSheet = .mangaReading
                            }
                        }
                        
                        moreSection(title: "将来計画") {
                            moreRow(icon: "arrow.triangle.branch", title: "HST ロードマップ", subtitle: "ツリー・リスト・年表で進学計画を可視化", color: .purple) {
                                activeSheet = .hstRoadmap
                            }
                            moreRow(icon: "square.grid.2x2", title: "習慣ツリー", subtitle: "カテゴリー・時間帯・チェーン表示", color: .teal) {
                                activeSheet = .habitTree
                            }
                            moreRow(icon: "brain.head.profile", title: "知識ツリー", subtitle: "マークダウン知識ベースのツリー表示", color: .indigo) {
                                activeSheet = .knowledgeTree
                            }
                        }
                        
                        moreSection(title: "知識・情報") {
                            moreRow(icon: "sportscourt.fill", title: "スポーツ知識", subtitle: "サッカー・バレー・バスケ・弓道", color: .green) {
                                activeSheet = .sportsKnowledge
                            }
                            moreRow(icon: "sparkles.tv.fill", title: "サブカルチャー知識", subtitle: "妖怪ウォッチ・イナイレなど", color: .purple) {
                                activeSheet = .subcultureKnowledge
                            }
                            moreRow(icon: "brain.head.profile", title: "知識クイズ", subtitle: "状況判断・にわかテスト", color: .red) {
                                activeSheet = .quiz
                            }
                            moreRow(icon: "trophy.fill", title: "プレミアリーグ情報", subtitle: "速報・ニュース・試合結果", color: .green) {
                                activeSheet = .premierLeague
                            }
                            moreRow(icon: "building.columns.fill", title: "慶應体育会", subtitle: "59部活のプロフィール・Instagram", color: .red) {
                                activeSheet = .keioSportsClubs
                            }
                        }
                        
                        moreSection(title: "設定") {
                            moreRow(icon: "person.fill", title: "プロフィール", subtitle: "アカウント・実績・設定", color: .blue) {
                                activeSheet = .profile
                            }
                            moreRow(icon: "bell.badge.fill", title: "通知設定", subtitle: "就寝リマインダー・朝サマリー", color: .pink) {
                                activeSheet = .notifications
                            }
                        }

                    }
                    .padding(.top, 8)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("その他")
            .navigationBarTitleDisplayMode(.large)
        }
        .fullScreenCover(item: $activeSheet) { dest in
            sheetContent(dest)
        }
    }
    
    @ViewBuilder
    private func sheetContent(_ dest: MoreDestination) -> some View {
        switch dest {
        case .support:
            StudySupportView()
        case .report: ReportView()
        case .profile: ProfileView()
        case .bucketList:
            NavigationStack {
                BucketListView()
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("閉じる") { activeSheet = nil }
                        }
                    }
            }
        case .notifications:
            NavigationStack {
                NotificationSettingsView()
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("閉じる") { activeSheet = nil }
                        }
                    }
            }
        case .sportsKnowledge:
            NavigationStack {
                KnowledgeBaseView(category: .sports)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("閉じる") { activeSheet = nil }
                        }
                    }
            }
        case .subcultureKnowledge:
            NavigationStack {
                KnowledgeBaseView(category: .subculture)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("閉じる") { activeSheet = nil }
                        }
                    }
            }
        case .quiz:
            NavigationStack {
                KnowledgeQuizView()
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("閉じる") { activeSheet = nil }
                        }
                    }
            }
        case .scholarshipTodo:
            ScholarshipTodoListView()
        case .premierLeague:
            PremierLeagueNewsView()
        case .hstRoadmap:
            NavigationStack {
                HSTRoadmapView()
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("閉じる") { activeSheet = nil }
                        }
                    }
            }
        case .habitTree:
            NavigationStack {
                HabitChainView()
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("閉じる") { activeSheet = nil }
                        }
                    }
            }
        case .knowledgeTree:
            NavigationStack {
                KnowledgeTreeView()
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("閉じる") { activeSheet = nil }
                        }
                    }
            }
        case .mangaReading:
            NavigationStack {
                MangaReadingView()
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("閉じる") { activeSheet = nil }
                        }
                    }
            }
        case .keioSportsClubs:
            NavigationStack {
                KeioSportsClubsView()
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("閉じる") { activeSheet = nil }
                        }
                    }
            }
        }
    }
    
    @ViewBuilder
    private func moreSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.secondary)
                .textCase(.uppercase)
                .padding(.horizontal, 20)
            
            VStack(spacing: 8) {
                content()
            }
            .padding(.horizontal, 16)
        }
    }
    
    private func moreRow(icon: String, title: String, subtitle: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11)
                        .fill(
                            LinearGradient(
                                colors: [color, color.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: color.opacity(0.4), radius: 8, x: 0, y: 4)

                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white)
                }
                .frame(width: 42, height: 42)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(.tertiaryLabel))
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [color.opacity(0.2), color.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - BucketListView
struct BucketListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \BucketListItem.createdAt, order: .reverse) private var items: [BucketListItem]
    
    @State private var showingAddSheet = false
    @State private var selectedFilter: FilterType = .all
    @State private var itemToEdit: BucketListItem?
    
    enum FilterType: String, CaseIterable {
        case all = "すべて"
        case active = "未達成"
        case completed = "達成済み"
    }
    
    var filteredItems: [BucketListItem] {
        switch selectedFilter {
        case .all: return items
        case .active: return items.filter { !$0.isCompleted }
        case .completed: return items.filter { $0.isCompleted }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            Picker("フィルター", selection: $selectedFilter) {
                ForEach(FilterType.allCases, id: \.self) { filter in
                    Text(filter.rawValue).tag(filter)
                }
            }
            .pickerStyle(.segmented)
            .padding()
            
            if items.isEmpty {
                emptyStateView
            } else {
                List {
                    ForEach(filteredItems) { item in
                        BucketListRow(item: item) {
                            toggleCompletion(for: item)
                        }
                        .onTapGesture {
                            itemToEdit = item
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                deleteItem(item)
                            } label: {
                                Label("削除", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("バケットリスト")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingAddSheet = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddEditBucketListItemView()
        }
        .sheet(item: $itemToEdit) { item in
            AddEditBucketListItemView(item: item)
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "list.star")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            Text("死ぬまでにやりたいことを\n追加しましょう！")
                .multilineTextAlignment(.center)
                .font(.headline)
                .foregroundColor(.secondary)
            
            Button {
                showingAddSheet = true
            } label: {
                Text("夢を追加する")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.orange)
                    .cornerRadius(20)
            }
            Spacer()
        }
    }
    
    private func toggleCompletion(for item: BucketListItem) {
        withAnimation {
            item.isCompleted.toggle()
            item.completedAt = item.isCompleted ? Date() : nil
            try? modelContext.save()
        }
    }
    
    private func deleteItem(_ item: BucketListItem) {
        withAnimation {
            modelContext.delete(item)
            try? modelContext.save()
        }
    }
}

struct BucketListRow: View {
    let item: BucketListItem
    let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            Button(action: onToggle) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(item.isCompleted ? .green : .gray)
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.system(size: 16, weight: .semibold))
                    .strikethrough(item.isCompleted)
                    .foregroundColor(item.isCompleted ? .secondary : .primary)
                
                HStack(spacing: 8) {
                    Label(item.category.rawValue, systemImage: item.category.icon)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(item.category.color.opacity(0.1))
                        .foregroundColor(item.category.color)
                        .cornerRadius(8)
                    
                    if let target = item.targetDate, !item.isCompleted {
                        Label(formatDate(target), systemImage: "calendar")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if item.isCompleted, let completed = item.completedAt {
                        Label(formatDate(completed), systemImage: "flag.checkered")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
            }
            Spacer()
        }
        .padding(.vertical, 4)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: date)
    }
}

struct AddEditBucketListItemView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let item: BucketListItem?
    
    @State private var title: String = ""
    @State private var details: String = ""
    @State private var priority: BucketListItem.Priority = .medium
    @State private var category: BucketListItem.Category = .experience
    @State private var hasTargetDate: Bool = false
    @State private var targetDate: Date = Date()
    
    init(item: BucketListItem? = nil) {
        self.item = item
        _title = State(initialValue: item?.title ?? "")
        _details = State(initialValue: item?.details ?? "")
        _priority = State(initialValue: item?.priority ?? .medium)
        _category = State(initialValue: item?.category ?? .experience)
        _hasTargetDate = State(initialValue: item?.targetDate != nil)
        _targetDate = State(initialValue: item?.targetDate ?? Date())
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("夢・目標")) {
                    TextField("タイトル", text: $title)
                    ZStack(alignment: .topLeading) {
                        if details.isEmpty {
                            Text("詳細や理由を記入...")
                                .foregroundColor(.secondary)
                                .padding(.top, 8)
                                .padding(.leading, 4)
                        }
                        TextEditor(text: $details)
                            .frame(minHeight: 100)
                    }
                }
                
                Section(header: Text("設定")) {
                    Picker("カテゴリー", selection: $category) {
                        ForEach(BucketListItem.Category.allCases, id: \.self) { cat in
                            Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                        }
                    }
                    
                    Picker("優先度", selection: $priority) {
                        ForEach(BucketListItem.Priority.allCases, id: \.self) { p in
                            Text(p.title).tag(p)
                        }
                    }
                    
                    Toggle("目標期限を設定", isOn: $hasTargetDate)
                    
                    if hasTargetDate {
                        DatePicker("期限", selection: $targetDate, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle(item == nil ? "新しく追加" : "編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveItem()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    private func saveItem() {
        if let item = item {
            item.title = title
            item.details = details
            item.priority = priority
            item.category = category
            item.targetDate = hasTargetDate ? targetDate : nil
        } else {
            let newItem = BucketListItem(
                title: title,
                details: details,
                targetDate: hasTargetDate ? targetDate : nil,
                priority: priority,
                category: category
            )
            modelContext.insert(newItem)
        }
        try? modelContext.save()
        dismiss()
    }
}
