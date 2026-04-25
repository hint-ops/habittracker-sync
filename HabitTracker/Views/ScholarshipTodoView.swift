import SwiftUI
import SwiftData

enum ScholarshipFilter: String, CaseIterable, Identifiable {
    case all = "すべて"
    case active = "未申請"
    case completed = "申請済"
    case eligible = "該当"
    case urgent = "緊急"

    var id: String { rawValue }
}

struct ScholarshipTodoListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \ScholarshipTodo.sortOrder) private var todos: [ScholarshipTodo]

    @State private var showingAddSheet = false
    @State private var itemToEdit: ScholarshipTodo?
    @State private var selectedFilter: ScholarshipFilter = .all
    @State private var showingDefaultDataAlert = false

    var filteredTodos: [ScholarshipTodo] {
        switch selectedFilter {
        case .all:
            return todos
        case .active:
            return todos.filter { !$0.isCompleted }
        case .completed:
            return todos.filter { $0.isCompleted }
        case .eligible:
            return todos.filter { $0.myStatus == .eligible && !$0.isCompleted }
        case .urgent:
            let now = Date()
            return todos.filter {
                !$0.isCompleted &&
                ($0.daysUntilDeadline ?? 999) <= 7 &&
                ($0.daysUntilDeadline ?? 999) >= 0
            }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("フィルター", selection: $selectedFilter) {
                    ForEach(ScholarshipFilter.allCases) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                if todos.isEmpty {
                    emptyStateView
                } else {
                    List {
                        ForEach(filteredTodos) { item in
                            ScholarshipRow(item: item) {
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
                        .onMove(perform: moveItems)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("奨学金 TODO")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("閉じる") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 12) {
                        Button {
                            showingDefaultDataAlert = true
                        } label: {
                            Image(systemName: "arrow.down.doc.fill")
                                .font(.system(size: 18))
                                .foregroundColor(.turquoise)
                        }
                        Button {
                            showingAddSheet = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(.turquoise)
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddEditScholarshipTodoView()
            }
            .sheet(item: $itemToEdit) { item in
                AddEditScholarshipTodoView(item: item)
            }
            .alert("デフォルトデータを読み込みますか？", isPresented: $showingDefaultDataAlert) {
                Button("キャンセル", role: .cancel) {}
                Button("読み込む") {
                    loadDefaultData()
                }
            } message: {
                Text("2026年春学期の奨学金締切情報を一括で追加します。既存データは消去されません。")
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "graduationcap.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.secondary.opacity(0.4))
            Text("奨学金 TODOリスト\nを追加しましょう")
                .multilineTextAlignment(.center)
                .font(.headline)
                .foregroundColor(.secondary)

            Button {
                showingDefaultDataAlert = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.down.doc")
                    Text("デフォルトデータを読み込む")
                }
                .font(.subheadline)
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.turquoise)
                .cornerRadius(20)
            }

            Button {
                showingAddSheet = true
            } label: {
                Text("手動で追加する")
                    .font(.subheadline)
                    .foregroundColor(.turquoise)
            }
            Spacer()
        }
        .padding()
    }

    private func toggleCompletion(for item: ScholarshipTodo) {
        withAnimation {
            item.isCompleted.toggle()
            item.completedAt = item.isCompleted ? Date() : nil
            try? modelContext.save()
        }
    }

    private func deleteItem(_ item: ScholarshipTodo) {
        withAnimation {
            modelContext.delete(item)
            try? modelContext.save()
        }
    }

    private func moveItems(from source: IndexSet, to destination: Int) {
        var reordered = filteredTodos
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, item) in reordered.enumerated() {
            item.sortOrder = index
        }
        try? modelContext.save()
    }

    private func loadDefaultData() {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/MM/dd"
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.timeZone = TimeZone(identifier: "Asia/Tokyo")

        let defaults: [(String, String, String?, String, String, ScholarshipMyStatus, String, ScholarshipPriority)] = [
            ("アドヴァン山形育英会", "月6万×1年=72万", "2026/04/24", "日吉窓口", "全学年・所得制限なし・29歳以下", .eligible, "4/24(木)15:00締切・窓口のみ・独立館1階", .high),
            ("前澤育英財団", "月5万×最短年限", "2026/04/27", "日吉窓口", "原則1年生・6/19〜7/10面接必須", .eligible, "4/27(月)15:00締切・面接日程要確認", .high),
            ("岩國育英財団", "年40万×4年", "2026/05/01", "Web+郵送", "全学部1年生・枠組創造志向・国籍不問", .eligible, "5/1(金)17:00 Web締切・5/8(金)書類必着", .high),
            ("エイブル文化振興財団", "年40〜60万×1年", "2026/05/01", "Web+郵送", "東京都・神奈川・愛知・大阪キャンパス通学・学業優秀・グローバル志向", .eligible, "5/1(金)17:00 Webフォーム締切・5/8(金)書類必着", .high),
            ("慶應指定寄付一斉募集（Ⓑ-2）", "10〜100万+", "2026/05/08", "日吉窓口", "梅田・いちご・木下・不動産・新宿をⒷ-2 1枚で5団体", .eligible, "5/8(金)〜5/12(火)15:00・作文B(800字)1枚で兼用", .high),
            ("埼玉学生誘掖会", "年25万", "2026/05/11", "日吉窓口", "全学部1年生・埼玉県内高校長推薦・埼玉出身者の子弟", .pending, "推薦方法を日吉窓口で要確認・小論文(2000字)", .medium),
            ("堤征二記念奨学財団", "月8万×4年=384万", "2026/05/08", "郵送", "埼玉県内高校卒・1年生・8月懇親会出席", .eligible, "大宮高校卒で該当・願書+作文+調査書", .high),
            ("鷹野学術振興財団", "年60万×1年", "2026/05/15", "郵送", "理工学部1〜3年・製造業就職希望・他奨学金併給不可", .eligible, "理工1年で該当・個人出願・メール問合せのみ", .medium),
            ("キーエンス財団", "月10万×4年=480万", "2026/05/15", "オンライン/郵送", "全学部1年生・作文中心・所得制限なし(相対判定)", .eligible, "最優先候補・公式サイトで2026年度要項確認", .high),
            ("村井順記念奨学財団", "月3.5万×最短年限", "2026/05/18", "郵送", "理工学部1〜3年・他奨学金併給不可", .eligible, "理工1年で該当・財団HPから願書DL", .medium),
            ("伊勢丹奨学会", "月3万×最短年限", "2026/05/07", "日吉窓口", "学部1年生(医薬除く)・評定3.5以上・家計困難", .eligible, "評定3.8で該当・7月上旬面接・年1回懇親会", .medium),
            ("オーケー育英財団", "月5万+一時金37万", "2026/05/31", "オンライン", "首都圏1年生・所得制限あり(800〜1000万目安)", .pending, "1,500万は厳しいがダメ元で・兄弟数次第", .low),
            ("磯野育英奨学会", "月3.5万×最短年限", "2026/04/28", "日吉窓口", "1年生・修学支援新制度未利用・家計困難", .pending, "修学支援新制度利用状況確認が必要", .medium),
            ("松井奨学金(NPOふれあい自然塾)", "月3万(給付2万+貸与1万)", "2026/04/25", "郵送", "神奈川居住/在学・1年生は18歳以下", .pending, "2026/4/2時点で18歳以下？年齢要確認", .medium),
        ]

        let existingCount = todos.count
        for (index, data) in defaults.enumerated() {
            let item = ScholarshipTodo(
                name: data.0,
                amount: data.1,
                deadline: data.2.flatMap { formatter.date(from: $0) },
                applicationMethod: data.3,
                eligibility: data.4,
                myStatus: data.5,
                notes: data.6,
                priority: data.7,
                sortOrder: existingCount + index
            )
            modelContext.insert(item)
        }
        try? modelContext.save()
    }
}

struct ScholarshipRow: View {
    let item: ScholarshipTodo
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(item.isCompleted ? Color(hex: "#4CAF50") : .gray)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(item.name)
                        .font(.system(size: 15, weight: .semibold))
                        .strikethrough(item.isCompleted)
                        .foregroundColor(item.isCompleted ? .secondary : .primary)

                    if item.isOverdue {
                        Text("締切超過")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.red.opacity(0.15))
                            .foregroundColor(.red)
                            .cornerRadius(4)
                    } else if let days = item.daysUntilDeadline, days <= 3, days >= 0, !item.isCompleted {
                        Text("残り\(days)日")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(days <= 1 ? Color.red.opacity(0.15) : Color.orange.opacity(0.15))
                            .foregroundColor(days <= 1 ? .red : .orange)
                            .cornerRadius(4)
                    }
                }

                if !item.amount.isEmpty {
                    Text(item.amount)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                HStack(spacing: 8) {
                    StatusBadge(status: item.myStatus)
                    PriorityBadge(priority: item.priority)

                    if let deadline = item.deadline {
                        Label(formatDate(deadline), systemImage: "calendar")
                            .font(.caption2)
                            .foregroundColor(item.isOverdue ? .red : .secondary)
                    }
                }

                if !item.notes.isEmpty {
                    Text(item.notes)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }
            Spacer()
        }
        .padding(.vertical, 4)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: date)
    }
}

struct StatusBadge: View {
    let status: ScholarshipMyStatus
    var body: some View {
        Text(status.displayName)
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Color(hex: status.color).opacity(0.12))
            .foregroundColor(Color(hex: status.color))
            .cornerRadius(4)
    }
}

struct PriorityBadge: View {
    let priority: ScholarshipPriority
    var body: some View {
        Text(priority.displayName)
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Color(hex: priority.color).opacity(0.12))
            .foregroundColor(Color(hex: priority.color))
            .cornerRadius(4)
    }
}

struct AddEditScholarshipTodoView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let item: ScholarshipTodo?

    @State private var name: String = ""
    @State private var amount: String = ""
    @State private var deadline: Date = Date()
    @State private var hasDeadline: Bool = false
    @State private var applicationMethod: String = ""
    @State private var eligibility: String = ""
    @State private var myStatus: ScholarshipMyStatus = .eligible
    @State private var notes: String = ""
    @State private var priority: ScholarshipPriority = .medium

    init(item: ScholarshipTodo? = nil) {
        self.item = item
        if let item = item {
            _name = State(initialValue: item.name)
            _amount = State(initialValue: item.amount)
            _deadline = State(initialValue: item.deadline ?? Date())
            _hasDeadline = State(initialValue: item.deadline != nil)
            _applicationMethod = State(initialValue: item.applicationMethod)
            _eligibility = State(initialValue: item.eligibility)
            _myStatus = State(initialValue: item.myStatus)
            _notes = State(initialValue: item.notes)
            _priority = State(initialValue: item.priority)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("奨学金名")) {
                    TextField("名前", text: $name)
                }

                Section(header: Text("金額・支給期間")) {
                    TextField("例：月6万×1年=72万", text: $amount)
                }

                Section(header: Text("締切日")) {
                    Toggle("締切日を設定", isOn: $hasDeadline)
                    if hasDeadline {
                        DatePicker("締切", selection: $deadline, displayedComponents: .date)
                    }
                }

                Section(header: Text("申請方法")) {
                    TextField("例：日吉窓口・郵送・Web", text: $applicationMethod)
                }

                Section(header: Text("対象条件・自分の状況")) {
                    TextEditor(text: $eligibility)
                        .frame(minHeight: 60)
                    Picker("自分の該当性", selection: $myStatus) {
                        ForEach(ScholarshipMyStatus.allCases) { status in
                            Text(status.displayName).tag(status)
                        }
                    }
                }

                Section(header: Text("優先度")) {
                    Picker("優先度", selection: $priority) {
                        ForEach(ScholarshipPriority.allCases) { p in
                            Text(p.displayName).tag(p)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section(header: Text("備考・タスク")) {
                    TextEditor(text: $notes)
                        .frame(minHeight: 80)
                }
            }
            .navigationTitle(item == nil ? "奨学金を追加" : "編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveItem()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func saveItem() {
        if let item = item {
            item.name = name
            item.amount = amount
            item.deadline = hasDeadline ? deadline : nil
            item.applicationMethod = applicationMethod
            item.eligibility = eligibility
            item.myStatus = myStatus
            item.notes = notes
            item.priority = priority
        } else {
            let newItem = ScholarshipTodo(
                name: name,
                amount: amount,
                deadline: hasDeadline ? deadline : nil,
                applicationMethod: applicationMethod,
                eligibility: eligibility,
                myStatus: myStatus,
                notes: notes,
                priority: priority,
                sortOrder: (try? modelContext.fetch(FetchDescriptor<ScholarshipTodo>()))?.count ?? 0
            )
            modelContext.insert(newItem)
        }
        try? modelContext.save()
        dismiss()
    }
}
