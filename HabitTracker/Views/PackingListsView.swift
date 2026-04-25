import SwiftUI
import SwiftData

// MARK: - Packing Lists Main View

struct PackingListsView: View {
    @StateObject private var viewModel = PackingListViewModel()
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var selectedList: PackingList? = nil
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemBackground).ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Template quick-create
                        templateSection
                        
                        // Active lists
                        if viewModel.packingLists.isEmpty {
                            emptyStateView
                        } else {
                            listsSection
                        }
                        
                        Spacer(minLength: 40)
                    }
                    .padding(.top, 8)
                }
            }
            .navigationTitle("持ち物リスト")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        viewModel.showAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.turquoise)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddSheet) {
                NewPackingListSheet(viewModel: viewModel)
            }
            .fullScreenCover(item: $selectedList) { list in
                PackingListDetailView(list: list, viewModel: viewModel)
            }
            .onAppear {
                viewModel.setup(context: modelContext)
            }
        }
    }
    
    // MARK: - Template Section
    
    private var templateSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("テンプレートから作成")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.secondary)
                .textCase(.uppercase)
                .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(PackingListTemplate.allCases.filter { $0 != .custom }) { template in
                        Button {
                            viewModel.createFromTemplate(template)
                        } label: {
                            VStack(spacing: 8) {
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [template.color, template.color.opacity(0.6)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 56, height: 56)
                                        .shadow(color: template.color.opacity(0.3), radius: 8, x: 0, y: 4)
                                    
                                    Text(template.emoji)
                                        .font(.system(size: 26))
                                }
                                
                                Text(template.displayName)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.primary)
                            }
                            .frame(width: 76)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }
    
    // MARK: - Lists Section
    
    private var listsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("マイリスト")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.secondary)
                .textCase(.uppercase)
                .padding(.horizontal, 20)
            
            ForEach(viewModel.packingLists) { list in
                packingListCard(list)
                    .padding(.horizontal, 16)
            }
        }
    }
    
    private func packingListCard(_ list: PackingList) -> some View {
        Button {
            selectedList = list
        } label: {
            VStack(spacing: 0) {
                HStack(spacing: 14) {
                    // Emoji badge
                    ZStack {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(
                                LinearGradient(
                                    colors: [list.templateType.color, list.templateType.color.opacity(0.6)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 50, height: 50)
                        
                        Text(list.emoji)
                            .font(.system(size: 24))
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(list.title)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        HStack(spacing: 8) {
                            Text("\(list.checkedCount)/\(list.totalCount) アイテム")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            
                            if list.isComplete && list.totalCount > 0 {
                                Text("✅ 完了")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(.progressGreen)
                            }
                            
                            if let date = list.eventDate {
                                Text("•")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                Text(formatEventDate(date))
                                    .font(.system(size: 11))
                                    .foregroundColor(isUpcoming(date) ? .orange : .secondary)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Progress ring
                    ZStack {
                        Circle()
                            .stroke(Color(.systemGray5), lineWidth: 3)
                            .frame(width: 36, height: 36)
                        
                        Circle()
                            .trim(from: 0, to: list.progress)
                            .stroke(
                                LinearGradient(
                                    colors: list.isComplete ? [.progressGreen, .progressGreen.opacity(0.7)] : [.turquoise, .orange],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 3, lineCap: .round)
                            )
                            .frame(width: 36, height: 36)
                            .rotationEffect(.degrees(-90))
                        
                        Text("\(Int(list.progress * 100))%")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(.tertiaryLabel))
                }
                .padding(16)
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
            )
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                viewModel.duplicateList(list)
            } label: {
                Label("複製", systemImage: "doc.on.doc")
            }
            
            Button {
                viewModel.uncheckAll(in: list)
            } label: {
                Label("すべてチェック解除", systemImage: "arrow.counterclockwise")
            }
            
            Button(role: .destructive) {
                viewModel.deleteList(list)
            } label: {
                Label("削除", systemImage: "trash")
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "bag.fill")
                .font(.system(size: 60))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.turquoise, .orange],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text("持ち物リストがありません")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            Text("テンプレートを選ぶか、\n新しいリストを作成しましょう")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 60)
    }
    
    // MARK: - Helpers
    
    private func formatEventDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M/d"
        return f.string(from: date)
    }
    
    private func isUpcoming(_ date: Date) -> Bool {
        let days = Calendar.current.dateComponents([.day], from: Date(), to: date).day ?? 0
        return days >= 0 && days <= 3
    }
}

// MARK: - New Packing List Sheet

struct NewPackingListSheet: View {
    @ObservedObject var viewModel: PackingListViewModel
    @Environment(\.dismiss) private var dismiss
    
    let emojiOptions = ["🎒", "🧳", "💼", "👜", "🏖️", "🏔️", "🎿", "🏕️", "✈️", "🚗", "🏫", "🏥", "🏋️", "🎵", "🎨", "📸"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("リスト情報")) {
                    TextField("リスト名", text: $viewModel.newTitle)
                        .font(.system(size: 16))
                    
                    // Emoji picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("アイコン")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 10) {
                            ForEach(emojiOptions, id: \.self) { emoji in
                                Button {
                                    viewModel.newEmoji = emoji
                                } label: {
                                    Text(emoji)
                                        .font(.system(size: 24))
                                        .frame(width: 36, height: 36)
                                        .background(
                                            RoundedRectangle(cornerRadius: 8)
                                                .fill(viewModel.newEmoji == emoji ? Color.turquoise.opacity(0.2) : Color.clear)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .strokeBorder(viewModel.newEmoji == emoji ? Color.turquoise : Color.clear, lineWidth: 2)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                
                Section(header: Text("日程（任意）")) {
                    Toggle("予定日を設定", isOn: $viewModel.hasEventDate)
                    
                    if viewModel.hasEventDate {
                        DatePicker(
                            "予定日",
                            selection: $viewModel.newEventDate,
                            displayedComponents: .date
                        )
                    }
                }
                
                Section(header: Text("テンプレート")) {
                    Text("テンプレートを選ぶとデフォルトの持ち物が追加されます")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    ForEach(PackingListTemplate.allCases) { template in
                        Button {
                            viewModel.newTemplate = template
                        } label: {
                            HStack(spacing: 12) {
                                Text(template.emoji)
                                    .font(.system(size: 22))
                                
                                Text(template.displayName)
                                    .font(.system(size: 15))
                                    .foregroundColor(.primary)
                                
                                if template != .custom {
                                    Text("\(template.defaultItems.count)件")
                                        .font(.system(size: 12))
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                if viewModel.newTemplate == template {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.turquoise)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle("新しいリスト")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("作成") {
                        if viewModel.newTemplate == .custom {
                            viewModel.createCustomList()
                        } else {
                            // Use template but with custom title if provided
                            if !viewModel.newTitle.isEmpty {
                                viewModel.createFromTemplate(viewModel.newTemplate)
                            } else {
                                viewModel.createFromTemplate(viewModel.newTemplate)
                            }
                        }
                        dismiss()
                    }
                    .disabled(viewModel.newTitle.isEmpty && viewModel.newTemplate == .custom)
                }
            }
        }
    }
}

// MARK: - Packing List Detail View

struct PackingListDetailView: View {
    let list: PackingList
    @ObservedObject var viewModel: PackingListViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var showDeleteConfirm = false
    @FocusState private var isAddFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemBackground).ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Header Progress
                        progressHeader
                        
                        // Add item field
                        addItemField
                        
                        // Items by category
                        let grouped = viewModel.itemsByCategory(in: list)
                        if grouped.isEmpty {
                            emptyItemsView
                        } else {
                            ForEach(grouped, id: \.category) { group in
                                categorySection(group.category, items: group.items)
                            }
                        }
                        
                        // Uncategorized
                        let uncategorized = list.items.filter { $0.category == .other }.sorted { $0.sortOrder < $1.sortOrder }
                        if !uncategorized.isEmpty && !grouped.contains(where: { $0.category == .other }) {
                            categorySection(.other, items: uncategorized)
                        }
                        
                        Spacer(minLength: 80)
                    }
                    .padding(.top, 8)
                }
            }
            .navigationTitle(list.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            viewModel.uncheckAll(in: list)
                        } label: {
                            Label("すべてチェック解除", systemImage: "arrow.counterclockwise")
                        }
                        
                        Button {
                            viewModel.checkAll(in: list)
                        } label: {
                            Label("すべてチェック", systemImage: "checkmark.circle.fill")
                        }
                        
                        Divider()
                        
                        Button {
                            viewModel.duplicateList(list)
                        } label: {
                            Label("リストを複製", systemImage: "doc.on.doc")
                        }
                        
                        Divider()
                        
                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            Label("リストを削除", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.system(size: 20))
                            .foregroundColor(.turquoise)
                    }
                }
            }
            .alert("このリストを削除しますか？", isPresented: $showDeleteConfirm) {
                Button("キャンセル", role: .cancel) {}
                Button("削除", role: .destructive) {
                    viewModel.deleteList(list)
                    dismiss()
                }
            } message: {
                Text("この操作は取り消せません")
            }
            .onAppear {
                viewModel.setup(context: modelContext)
            }
        }
    }
    
    // MARK: - Progress Header
    
    private var progressHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                // Background ring
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 8)
                    .frame(width: 100, height: 100)
                
                // Progress ring
                Circle()
                    .trim(from: 0, to: list.progress)
                    .stroke(
                        list.isComplete ?
                            LinearGradient(colors: [.progressGreen, .progressGreen.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                            LinearGradient(colors: [.turquoise, .orange], startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 100, height: 100)
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 0.6), value: list.progress)
                
                VStack(spacing: 2) {
                    Text(list.emoji)
                        .font(.system(size: 28))
                    Text("\(Int(list.progress * 100))%")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(list.isComplete ? .progressGreen : .primary)
                }
            }
            
            Text("\(list.checkedCount) / \(list.totalCount) 準備完了")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
            
            if list.isComplete && list.totalCount > 0 {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(.progressGreen)
                    Text("準備完了！")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.progressGreen)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(Color.progressGreen.opacity(0.12))
                )
            }
            
            if let date = list.eventDate {
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.system(size: 12))
                    Text(formatFullDate(date))
                        .font(.system(size: 13))
                }
                .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .padding(.horizontal, 16)
    }
    
    // MARK: - Add Item Field
    
    private var addItemField: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.turquoise)
                
                TextField("持ち物を追加", text: $viewModel.newItemName)
                    .font(.system(size: 15))
                    .focused($isAddFieldFocused)
                    .onSubmit {
                        viewModel.addItem(to: list)
                    }
                
                if !viewModel.newItemName.isEmpty {
                    Button {
                        viewModel.addItem(to: list)
                    } label: {
                        Text("追加")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(Color.turquoise)
                            )
                    }
                }
            }
            
            // Category picker for new item
            if isAddFieldFocused || !viewModel.newItemName.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(PackingItemCategory.allCases, id: \.self) { cat in
                            Button {
                                viewModel.newItemCategory = cat
                            } label: {
                                HStack(spacing: 4) {
                                    Text(cat.emoji)
                                        .font(.system(size: 12))
                                    Text(cat.displayName)
                                        .font(.system(size: 11, weight: .medium))
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(viewModel.newItemCategory == cat ? cat.color.opacity(0.2) : Color(.systemGray6))
                                )
                                .overlay(
                                    Capsule()
                                        .strokeBorder(viewModel.newItemCategory == cat ? cat.color : Color.clear, lineWidth: 1.5)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .padding(.horizontal, 16)
    }
    
    // MARK: - Category Section
    
    private func categorySection(_ category: PackingItemCategory, items: [PackingItem]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text(category.emoji)
                    .font(.system(size: 14))
                Text(category.displayName)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                
                let checked = items.filter { $0.isChecked }.count
                Text("\(checked)/\(items.count)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            
            VStack(spacing: 4) {
                ForEach(items) { item in
                    packingItemRow(item)
                }
            }
            .padding(.horizontal, 16)
        }
    }
    
    private func packingItemRow(_ item: PackingItem) -> some View {
        HStack(spacing: 12) {
            // Checkbox
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    viewModel.toggleItem(item)
                }
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(item.isChecked ? Color.progressGreen : Color(.systemGray4), lineWidth: 2)
                        .frame(width: 24, height: 24)
                    
                    if item.isChecked {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.progressGreen)
                            .frame(width: 18, height: 18)
                        
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
            .buttonStyle(.plain)
            
            Text(item.name)
                .font(.system(size: 15))
                .strikethrough(item.isChecked, color: .secondary)
                .foregroundColor(item.isChecked ? .secondary : .primary)
            
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .opacity(item.isChecked ? 0.7 : 1)
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                withAnimation {
                    viewModel.deleteItem(item, from: list)
                }
            } label: {
                Label("削除", systemImage: "trash")
            }
        }
        .contextMenu {
            Button(role: .destructive) {
                viewModel.deleteItem(item, from: list)
            } label: {
                Label("削除", systemImage: "trash")
            }
        }
    }
    
    // MARK: - Empty Items
    
    private var emptyItemsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray")
                .font(.system(size: 40))
                .foregroundColor(.secondary.opacity(0.4))
            
            Text("アイテムがありません")
                .font(.system(size: 15))
                .foregroundColor(.secondary)
            
            Text("上のフィールドから持ち物を追加しましょう")
                .font(.system(size: 13))
                .foregroundColor(.secondary.opacity(0.7))
        }
        .padding(.vertical, 40)
    }
    
    // MARK: - Helpers
    
    private func formatFullDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M月d日 (EEEE)"
        return f.string(from: date)
    }
}
