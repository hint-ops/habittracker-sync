import SwiftUI

struct JournalView: View {
    @StateObject private var viewModel = JournalViewModel()
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemBackground).ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search bar
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("検索...", text: $viewModel.searchText)
                            .font(.system(size: 15))
                    }
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    
                    // Category filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            catPill("すべて", emoji: "📋", selected: viewModel.selectedCategoryFilter == nil) {
                                viewModel.selectedCategoryFilter = nil
                            }
                            ForEach(JournalCategory.allCases, id: \.self) { cat in
                                catPill(cat.displayName, emoji: cat.emoji, selected: viewModel.selectedCategoryFilter == cat) {
                                    viewModel.selectedCategoryFilter = cat
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 10)
                    
                    if viewModel.filteredEntries.isEmpty {
                        emptyState
                    } else {
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 16) {
                                // Stats
                                statsRow
                                
                                // Entries grouped by date
                                ForEach(viewModel.groupedByDate, id: \.0) { dateKey, entries in
                                    VStack(alignment: .leading, spacing: 10) {
                                        Text(dateKey)
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(.secondary)
                                            .padding(.leading, 4)
                                        
                                        ForEach(entries) { entry in
                                            JournalCard(entry: entry, viewModel: viewModel)
                                        }
                                    }
                                }
                                
                                Spacer(minLength: 80)
                            }
                            .padding(.horizontal, 16)
                            .padding(.top, 4)
                        }
                    }
                }
                
                // Floating add
                VStack {
                    Spacer()
                    Button { viewModel.showAddSheet = true } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.pencil")
                                .font(.system(size: 16, weight: .bold))
                            Text("書く")
                                .font(.system(size: 16, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(LinearGradient(colors: [.purple, .indigo], startPoint: .leading, endPoint: .trailing))
                                .shadow(color: .purple.opacity(0.4), radius: 12, y: 6)
                        )
                    }
                    .padding(.bottom, 16)
                }
            }
            .navigationTitle("ジャーナル")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddSheet) {
                JournalEditorSheet(viewModel: viewModel, isNew: true)
            }
            .sheet(isPresented: $viewModel.showEditSheet) {
                JournalEditorSheet(viewModel: viewModel, isNew: false)
            }
            .onAppear {
                viewModel.setup(context: modelContext)
            }
        }
    }
    
    // MARK: - Category Pill
    private func catPill(_ title: String, emoji: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(emoji)
                    .font(.system(size: 12))
                Text(title)
                    .font(.system(size: 13, weight: selected ? .bold : .medium))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(selected ? Color.purple : Color(.systemGray5))
            .foregroundColor(selected ? .white : .primary)
            .clipShape(Capsule())
        }
    }
    
    // MARK: - Stats Row
    private var statsRow: some View {
        HStack(spacing: 0) {
            statItem(value: "\(viewModel.totalCount)", label: "合計", icon: "doc.text")
            Divider().frame(height: 30)
            statItem(value: "\(viewModel.thisWeekCount)", label: "今週", icon: "calendar")
            Divider().frame(height: 30)
            statItem(value: "\(viewModel.streak)日", label: "連続", icon: "flame.fill")
        }
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemGroupedBackground)))
    }
    
    private func statItem(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 11))
                    .foregroundColor(.purple)
                Text(value)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
            }
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "book.closed")
                .font(.system(size: 56))
                .foregroundStyle(
                    LinearGradient(colors: [.purple.opacity(0.6), .indigo], startPoint: .top, endPoint: .bottom)
                )
            Text("ジャーナルを始めよう")
                .font(.system(size: 20, weight: .bold))
            Text("学んだこと、気づきを\n記録しよう")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
    }
}

// MARK: - Journal Card (Paper Style)
struct JournalCard: View {
    let entry: JournalEntry
    @ObservedObject var viewModel: JournalViewModel
    @State private var isExpanded = false

    private var chatMessages: [ChatMessage]? {
        entry.category == .aiChat ? entry.content.parseChatMessages() : nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            paperTopAccent

            VStack(alignment: .leading, spacing: 0) {
                paperHeader
                    .padding(.horizontal, 16)
                    .padding(.top, 12)

                Divider()
                    .background(Color.brown.opacity(0.3))
                    .padding(.horizontal, 12)

                contentSection
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)

                if !entry.aiSummary.isEmpty {
                    aiSummarySection
                        .padding(.horizontal, 16)
                }

                if !entry.tags.isEmpty {
                    tagsSection
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)
                } else {
                    Spacer(minLength: 8)
                }
            }
            .background(paperTexture)
        }
        .background(Color(red: 0.98, green: 0.96, blue: 0.90))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.brown.opacity(0.2), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: Color.black.opacity(0.08), radius: 6, x: 2, y: 3)
        .contextMenu {
            Button { viewModel.toggleFavorite(entry) } label: {
                Label(entry.isFavorite ? "お気に入り解除" : "お気に入り", systemImage: entry.isFavorite ? "star.slash" : "star")
            }
            Button { viewModel.startEditing(entry) } label: {
                Label("編集", systemImage: "pencil")
            }
            Divider()
            Button(role: .destructive) { viewModel.deleteEntry(entry) } label: {
                Label("削除", systemImage: "trash")
            }
        }
        .onTapGesture { withAnimation(.spring(response: 0.3)) { isExpanded.toggle() } }
    }

    private var paperTopAccent: some View {
        HStack(spacing: 0) {
            ForEach(0..<5, id: \.self) { _ in
                Rectangle()
                    .fill(entry.category.tintColor.opacity(0.6))
                    .frame(width: 8, height: 4)
            }
            Spacer()
        }
        .padding(.top, 4)
    }

    private var paperTexture: some View {
        GeometryReader { geo in
            ZStack {
                Color.clear

                Path { path in
                    let lineSpacing: CGFloat = 24
                    var y: CGFloat = 50
                    while y < geo.size.height {
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: geo.size.width, y: y))
                        y += lineSpacing
                    }
                }
                .stroke(Color.blue.opacity(0.12), lineWidth: 1)

                Path { path in
                    path.move(to: CGPoint(x: 32, y: 0))
                    path.addLine(to: CGPoint(x: 32, y: geo.size.height))
                }
                .stroke(Color.red.opacity(0.15), lineWidth: 1)
            }
        }
    }

    private var paperHeader: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(entry.category.emoji)
                        .font(.system(size: 20))

                    Text(entry.title.isEmpty ? "無題のエントリ" : entry.title)
                        .font(.system(size: 16, weight: .semibold, design: .serif))
                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                        .lineLimit(1)
                }

                HStack(spacing: 8) {
                    Text(dateString(entry.date))
                        .font(.system(size: 11, design: .serif))
                        .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.3))

                    Text(timeString(entry.date))
                        .font(.system(size: 11, design: .serif))
                        .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.3))

                    if chatMessages != nil {
                        Label("AI", systemImage: "bubble.left.and.bubble.right.fill")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.purple)
                    }
                }
            }

            Spacer()

            VStack(spacing: 4) {
                Text(entry.mood.emoji)
                    .font(.system(size: 24))
                if entry.isFavorite {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.yellow)
                }
            }
        }
    }

    @ViewBuilder
    private var contentSection: some View {
        if let messages = chatMessages {
            ChatBubblePreview(messages: messages)
        } else {
            Text(entry.content)
                .font(.system(size: 14, design: .serif))
                .foregroundColor(Color(red: 0.25, green: 0.2, blue: 0.15))
                .lineLimit(isExpanded ? 0 : 4)
                .tracking(0.5)
        }
    }

    private var aiSummarySection: some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: "sparkles")
                .font(.system(size: 11))
                .foregroundColor(.purple)
            Text(entry.aiSummary)
                .font(.system(size: 12, design: .serif))
                .foregroundColor(.purple.opacity(0.8))
                .lineLimit(isExpanded ? 0 : 2)
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.purple.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color.purple.opacity(0.15), lineWidth: 0.5)
                )
        )
    }

    private var tagsSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(entry.tags, id: \.self) { tag in
                    Text("#\(tag)")
                        .font(.system(size: 11, weight: .medium, design: .serif))
                        .foregroundColor(.indigo)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(
                            Capsule()
                                .fill(Color.indigo.opacity(0.08))
                        )
                        .overlay(
                            Capsule()
                                .stroke(Color.indigo.opacity(0.2), lineWidth: 0.5)
                        )
                }
            }
        }
    }

    private func dateString(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "yyyy年M月d日"
        return f.string(from: date)
    }

    private func timeString(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }
}

// MARK: - Chat Bubble Preview (card thumbnail)
struct ChatBubblePreview: View {
    let messages: [ChatMessage]
    private var preview: [ChatMessage] { Array(messages.prefix(3)) }
    
    var body: some View {
        VStack(spacing: 4) {
            ForEach(preview) { msg in
                HStack {
                    if msg.role.isUser { Spacer(minLength: 40) }
                    Text(msg.content)
                        .font(.system(size: 12))
                        .foregroundColor(msg.role.isUser ? .white : .primary)
                        .lineLimit(2)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(msg.role.isUser ? Color.purple : Color(.tertiarySystemGroupedBackground))
                        )
                    if !msg.role.isUser { Spacer(minLength: 40) }
                }
            }
            if messages.count > 3 {
                Text("他 \(messages.count - 3) 件のメッセージ")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
    }
}

// MARK: - Journal Editor Sheet
struct JournalEditorSheet: View {
    @ObservedObject var viewModel: JournalViewModel
    let isNew: Bool
    @FocusState private var contentFocused: Bool
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Mood selector
                    VStack(alignment: .leading, spacing: 8) {
                        Text("今の気分")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.secondary)
                        HStack(spacing: 12) {
                            ForEach(JournalMood.allCases, id: \.self) { mood in
                                Button {
                                    viewModel.entryMood = mood
                                } label: {
                                    VStack(spacing: 4) {
                                        Text(mood.emoji)
                                            .font(.system(size: 28))
                                            .scaleEffect(viewModel.entryMood == mood ? 1.2 : 1.0)
                                        Text(mood.displayName)
                                            .font(.system(size: 10, weight: viewModel.entryMood == mood ? .bold : .regular))
                                            .foregroundColor(viewModel.entryMood == mood ? .purple : .secondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(viewModel.entryMood == mood ? Color.purple.opacity(0.12) : Color.clear)
                                    )
                                }
                                .buttonStyle(.plain)
                                .animation(.spring(response: 0.2), value: viewModel.entryMood)
                            }
                        }
                    }
                    
                    // Category
                    VStack(alignment: .leading, spacing: 8) {
                        Text("カテゴリ")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.secondary)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(JournalCategory.allCases, id: \.self) { cat in
                                    Button {
                                        viewModel.entryCategory = cat
                                    } label: {
                                        HStack(spacing: 4) {
                                            Text(cat.emoji)
                                            Text(cat.displayName)
                                                .font(.system(size: 13, weight: viewModel.entryCategory == cat ? .bold : .medium))
                                        }
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 7)
                                        .background(viewModel.entryCategory == cat ? Color.purple : Color(.systemGray5))
                                        .foregroundColor(viewModel.entryCategory == cat ? .white : .primary)
                                        .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    
                    // Title
                    VStack(alignment: .leading, spacing: 8) {
                        Text("タイトル（任意）")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.secondary)
                        TextField("自動生成されます", text: $viewModel.entryTitle)
                            .font(.system(size: 16))
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
                    }
                    
                    // Main content — show chat bubble preview when AI conversation detected
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("内容 *")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.secondary)
                            Spacer()
                            // If content looks like a chat, show a "chat detected" badge
                            if viewModel.entryContent.parseChatMessages() != nil {
                                Label("AI会話を検出", systemImage: "bubble.left.and.bubble.right.fill")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(.purple)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color.purple.opacity(0.1))
                                    .clipShape(Capsule())
                            }
                        }
                        
                        // Content text editor
                        TextEditor(text: $viewModel.entryContent)
                            .font(.system(size: 15))
                            .frame(minHeight: 160)
                            .padding(8)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
                            .focused($contentFocused)
                            .overlay(alignment: .topLeading) {
                                if viewModel.entryContent.isEmpty {
                                    Text("学んだこと、気づき、考えなど...")
                                        .font(.system(size: 15))
                                        .foregroundColor(Color(.placeholderText))
                                        .padding(.top, 16)
                                        .padding(.leading, 13)
                                        .allowsHitTesting(false)
                                }
                            }
                        
                        // Parsed chat bubble preview (collapsed)
                        if let msgs = viewModel.entryContent.parseChatMessages() {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("プレビュー")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(.secondary)
                                ChatBubblePreview(messages: msgs)
                            }
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color(.tertiarySystemGroupedBackground)))
                        }
                    }
                    
                    // Summary (manual)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Image(systemName: "sparkles")
                                .foregroundColor(.purple)
                            Text("まとめ")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.secondary)
                        }

                        TextEditor(text: $viewModel.entryAISummary)
                            .font(.system(size: 14))
                            .frame(minHeight: 80)
                            .padding(8)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color.purple.opacity(0.05)))
                            .overlay(alignment: .topLeading) {
                                if viewModel.entryAISummary.isEmpty {
                                    Text("要点を入力...")
                                        .font(.system(size: 14))
                                        .foregroundColor(Color(.placeholderText))
                                        .padding(.top, 16)
                                        .padding(.leading, 13)
                                        .allowsHitTesting(false)
                                }
                            }
                    }
                    
                    // Tags
                    VStack(alignment: .leading, spacing: 8) {
                        Text("タグ（カンマ区切り）")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.secondary)
                        TextField("例: プログラミング, キャリア, 健康", text: $viewModel.entryTags)
                            .font(.system(size: 14))
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
                    }
                }
                .padding(16)
            }
            .background(Color(.systemBackground))
            .navigationTitle(isNew ? "新しいジャーナル" : "編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { viewModel.resetForm() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isNew ? "保存" : "更新") {
                        if isNew { viewModel.addEntry() } else { viewModel.updateEntry() }
                    }
                    .fontWeight(.bold)
                    .disabled(viewModel.entryContent.isEmpty)
                }
            }
            .onAppear {
                if isNew { contentFocused = true }
            }
        }
    }
}
