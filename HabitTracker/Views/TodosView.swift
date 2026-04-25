import SwiftUI
import Charts

struct TodosView: View {
    @StateObject private var viewModel = TodosViewModel()
    @Environment(\.modelContext) private var modelContext
    @State private var showCompleted = false
    @State private var showDeleteCompletedConfirm = false
    @State private var showCompleteOverdueConfirm = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Mode toggle
                    HStack(spacing: 0) {
                        Button {
                            withAnimation(.spring(response: 0.3)) {
                                viewModel.showWannadoMode = false
                            }
                        } label: {
                            Text("TODO")
                                .font(.system(size: 14, weight: viewModel.showWannadoMode ? .medium : .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .foregroundColor(viewModel.showWannadoMode ? .secondary : .white)
                                .background(viewModel.showWannadoMode ? Color.clear : Color.turquoise)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                        Button {
                            withAnimation(.spring(response: 0.3)) {
                                viewModel.showWannadoMode = true
                            }
                        } label: {
                            Text("Wannado")
                                .font(.system(size: 14, weight: viewModel.showWannadoMode ? .bold : .medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .foregroundColor(viewModel.showWannadoMode ? .white : .secondary)
                                .background(viewModel.showWannadoMode ? Color.turquoise : Color.clear)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                    }
                    .padding(4)
                    .background(Color(.systemGray5))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    
                    if viewModel.showWannadoMode {
                        wannadoView
                    } else {
                        // Filter pills
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                pillButton("すべて", isSelected: viewModel.selectedCategoryFilter == nil) {
                                    viewModel.selectedCategoryFilter = nil
                                }
                                ForEach(TodoCategory.allCases, id: \.self) { cat in
                                    pillButton("\(cat.emoji) \(cat.displayName)", isSelected: viewModel.selectedCategoryFilter == cat) {
                                        viewModel.selectedCategoryFilter = cat
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        .padding(.vertical, 10)
                        
                        if viewModel.todos.isEmpty {
                            emptyState
                        } else {
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: 14) {
                                // Stats bar
                                statsBar
                                
                                // Overdue banner
                                if !viewModel.overdueTodos.isEmpty {
                                    overdueBanner
                                }
                                
                                // Active todos
                                let active = viewModel.filteredActiveTodos
                                if !active.isEmpty {
                                    sectionHeader("進行中", count: active.count, icon: "circle.dashed", color: .turquoise)
                                    ForEach(active) { todo in
                                        TodoCard(todo: todo, viewModel: viewModel)
                                    }
                                }
                                
                                // Completed
                                if !viewModel.completedTodos.isEmpty {
                                    completedSection
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.top, 4)
                            .padding(.bottom, 80)
                        }
                        .frame(maxHeight: .infinity)
                    }
                }
                
                // Floating add button (TODO mode only)
                if !viewModel.showWannadoMode {
                    VStack {
                        Spacer()
                        Button { viewModel.showAddSheet = true } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "plus")
                                    .font(.system(size: 18, weight: .bold))
                                Text("TODO追加")
                                    .font(.system(size: 16, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .fill(LinearGradient(colors: [.turquoise, Color(red: 0.2, green: 0.6, blue: 0.8)], startPoint: .leading, endPoint: .trailing))
                                    .shadow(color: .turquoise.opacity(0.4), radius: 12, y: 6)
                            )
                        }
                        .padding(.bottom, 16)
                    }
                }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .navigationTitle("TODO")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        if !viewModel.completedTodos.isEmpty {
                            Button(role: .destructive) {
                                showDeleteCompletedConfirm = true
                            } label: {
                                Label("完了済みを一斉削除", systemImage: "trash")
                            }
                        }
                        if !viewModel.overdueTodos.isEmpty {
                            Button {
                                showCompleteOverdueConfirm = true
                            } label: {
                                Label("期限切れを一括完了", systemImage: "checkmark.circle")
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddSheet) {
                AddTodoSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showEditSheet) {
                EditTodoSheet(viewModel: viewModel)
            }
            .confirmationDialog("完了済みTODOを全て削除しますか？", isPresented: $showDeleteCompletedConfirm, titleVisibility: .visible) {
                Button("全て削除 (\(viewModel.completedTodos.count)件)", role: .destructive) {
                    withAnimation { viewModel.deleteAllCompleted() }
                }
            } message: { Text("この操作は元に戻せません。") }
            .confirmationDialog("期限切れTODOを全て完了にしますか？", isPresented: $showCompleteOverdueConfirm, titleVisibility: .visible) {
                Button("全て完了 (\(viewModel.overdueTodos.count)件)") {
                    withAnimation { viewModel.completeAllOverdue() }
                }
            }
            .onAppear { viewModel.setup(context: modelContext) }
        }
    }
    
    // MARK: - Pill Button
    private func pillButton(_ title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: isSelected ? .bold : .medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? Color.turquoise : Color(.systemGray5))
                .foregroundColor(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }
    
    // MARK: - Stats Bar
    private var statsBar: some View {
        let total = viewModel.todos.count
        let done = viewModel.completedTodos.count
        let rate = total > 0 ? Double(done) / Double(total) : 0
        let dueToday = viewModel.dueTodayTodos.count
        let overdue = viewModel.overdueTodos.count
        let highPri = viewModel.activeTodos.filter { $0.priority == .high }.count
        let maxStreak = viewModel.todos.map { $0.completionStreak }.max() ?? 0

        return VStack(spacing: 10) {
            HStack(spacing: 14) {
                // Progress ring
                ZStack {
                    Circle()
                        .stroke(Color(.systemGray4), lineWidth: 6)
                    Circle()
                        .trim(from: 0, to: rate)
                        .stroke(
                            LinearGradient(colors: [.turquoise, Color(red: 0.2, green: 0.7, blue: 0.4)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing),
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 0.5), value: rate)
                    VStack(spacing: 0) {
                        Text("\(Int(rate * 100))")
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                        Text("%")
                            .font(.system(size: 8, weight: .bold))
                    }
                }
                .frame(width: 48, height: 48)

                VStack(alignment: .leading, spacing: 4) {
                    Text("\(done)/\(total) 完了")
                        .font(.system(size: 15, weight: .bold))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            if overdue > 0 {
                                statChip("⚠️ \(overdue)件 期限切れ", color: .red)
                            }
                            if dueToday > 0 {
                                statChip("📅 今日 \(dueToday)件", color: .orange)
                            }
                            if highPri > 0 {
                                statChip("🔴 重要 \(highPri)件", color: .pink)
                            }
                            if maxStreak >= 3 {
                                statChip("🔥 \(maxStreak)日連続", color: .turquoise)
                            }
                            statChip("残り \(total - done)件", color: .secondary)
                        }
                    }
                }
                Spacer(minLength: 0)
            }

            // Progress bar (full width)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(.systemGray5)).frame(height: 5)
                    Capsule()
                        .fill(LinearGradient(colors: [.turquoise, Color(red: 0.2, green: 0.7, blue: 0.4)],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(0, geo.size.width * rate), height: 5)
                        .animation(.spring(response: 0.5), value: rate)
                }
            }
            .frame(height: 5)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
    
    private func statChip(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.12))
            .clipShape(Capsule())
    }
    
    // MARK: - Overdue Banner
    private var overdueBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 16))
            Text("期限切れ \(viewModel.overdueTodos.count)件")
                .font(.system(size: 14, weight: .semibold))
            Spacer()
            Button("一括完了") { showCompleteOverdueConfirm = true }
                .font(.system(size: 13, weight: .bold))
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Capsule().fill(Color.white.opacity(0.2)))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color.red.gradient))
    }
    
    // MARK: - Section Header
    private func sectionHeader(_ title: String, count: Int, icon: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(color)
            Text(title)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.primary)
            Spacer()
            Text("\(count)件")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.secondary)
        }
        .padding(.top, 6)
    }
    
    // MARK: - Completed Section
    private var completedSection: some View {
        VStack(spacing: 10) {
            HStack {
                Button { withAnimation(.spring(response: 0.3)) { showCompleted.toggle() } } label: {
                    HStack(spacing: 6) {
                        Image(systemName: showCompleted ? "chevron.down" : "chevron.right")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)
                        Text("完了済み")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.primary)
                        Text("\(viewModel.completedTodos.count)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                }
                Spacer()
                if showCompleted {
                    Button(role: .destructive) { showDeleteCompletedConfirm = true } label: {
                        Label("一斉削除", systemImage: "trash")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.red)
                    }
                }
            }
            .padding(.top, 6)
            
            if showCompleted {
                ForEach(viewModel.completedTodos) { todo in
                    TodoCard(todo: todo, viewModel: viewModel)
                        .opacity(0.65)
                }
            }
        }
    }
    
    // MARK: - Wannado View
    private var wannadoView: some View {
        VStack(spacing: 0) {
            // Quick input
            HStack(spacing: 10) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.turquoise)
                TextField("やりたいことを追加...", text: $viewModel.newTodoTitle)
                    .font(.system(size: 16))
                    .submitLabel(.done)
                    .onSubmit {
                        viewModel.addWannado()
                    }
                if !viewModel.newTodoTitle.isEmpty {
                    Button { viewModel.addWannado() } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.turquoise)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(.secondarySystemGroupedBackground))
            )
            .padding(.horizontal, 16)
            .padding(.top, 12)
            
            if viewModel.activeWannados.isEmpty && viewModel.completedWannados.isEmpty {
                wannadoEmptyState
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 14) {
                        if !viewModel.activeWannados.isEmpty {
                            sectionHeader("やりたいこと", count: viewModel.activeWannados.count, icon: "sparkles", color: .purple)
                            ForEach(viewModel.activeWannados) { todo in
                                WannadoRow(todo: todo, viewModel: viewModel)
                            }
                        }
                        
                        if !viewModel.completedWannados.isEmpty {
                            completedWannadoSection
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 80)
                }
            }
            
            Spacer()
        }
    }
    
    private var wannadoEmptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "sparkles")
                .font(.system(size: 56))
                .foregroundStyle(
                    LinearGradient(colors: [.purple.opacity(0.6), .purple], startPoint: .top, endPoint: .bottom)
                )
            Text("Wannado はまだありません")
                .font(.system(size: 20, weight: .bold))
            Text("上の入力欄から気軽に追加してみよう")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
        }
    }
    
    private var completedWannadoSection: some View {
        VStack(spacing: 10) {
            HStack {
                Button { withAnimation(.spring(response: 0.3)) { showCompleted.toggle() } } label: {
                    HStack(spacing: 6) {
                        Image(systemName: showCompleted ? "chevron.down" : "chevron.right")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)
                        Text("完了済み")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.primary)
                        Text("\(viewModel.completedWannados.count)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                }
                Spacer()
                if showCompleted {
                    Button(role: .destructive) {
                        showDeleteCompletedConfirm = true
                    } label: {
                        Label("一斉削除", systemImage: "trash")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.red)
                    }
                }
            }
            .padding(.top, 6)
            
            if showCompleted {
                ForEach(viewModel.completedWannados) { todo in
                    WannadoRow(todo: todo, viewModel: viewModel)
                        .opacity(0.65)
                }
            }
        }
    }
    
    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "tray")
                .font(.system(size: 56))
                .foregroundStyle(
                    LinearGradient(colors: [.turquoise.opacity(0.6), .turquoise], startPoint: .top, endPoint: .bottom)
                )
            Text("TODOはまだありません")
                .font(.system(size: 20, weight: .bold))
            Text("＋ボタンから追加してみよう")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
        }
    }
}

// MARK: - Wannado Row
struct WannadoRow: View {
    let todo: Todo
    @ObservedObject var viewModel: TodosViewModel
    @State private var checkScale: CGFloat = 1.0
    
    var body: some View {
        HStack(spacing: 14) {
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                    checkScale = 0.8
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                        checkScale = 1.0
                    }
                }
                viewModel.toggleTodoCompletion(todo)
            } label: {
                ZStack {
                    Circle()
                        .stroke(todo.isCompleted ? Color.purple : Color(.systemGray3), lineWidth: 2)
                        .frame(width: 24, height: 24)
                    if todo.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.purple)
                    }
                }
            }
            .scaleEffect(checkScale)
            
            Text(todo.title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(todo.isCompleted ? .secondary : .primary)
                .strikethrough(todo.isCompleted)
            
            Spacer()
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .contextMenu {
            Button(role: .destructive) {
                viewModel.deleteSingle(todo)
            } label: {
                Label("削除", systemImage: "trash")
            }
        }
    }
}

// MARK: - Todo Card
struct TodoCard: View {
    let todo: Todo
    @ObservedObject var viewModel: TodosViewModel
    @State private var expanded = false
    @State private var showPhotoViewer = false
    @State private var checkScale: CGFloat = 1.0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Today-due top chip
            if todo.isDueToday && !todo.isCompleted && !todo.isOverdue {
                HStack(spacing: 4) {
                    Image(systemName: "clock.fill")
                        .font(.system(size: 9, weight: .bold))
                    Text("今日期限")
                        .font(.system(size: 10, weight: .bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 3)
                .background(
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [.orange, .red],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
            }

            // Main row
            HStack(spacing: 14) {
                checkBox
                content
                Spacer(minLength: 0)
                // Streak badge (≥2日)
                if todo.completionStreak >= 2 {
                    VStack(spacing: 1) {
                        Text("🔥")
                            .font(.system(size: 14))
                        Text("\(todo.completionStreak)")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.orange)
                    }
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 14)

            // Expanded content
            if expanded {
                expandedContent
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
                    .transition(.opacity.combined(with: .scale(scale: 0.98, anchor: .top)))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    HStack(spacing: 0) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(priorityAccentColor)
                            .frame(width: 4)
                            .padding(.vertical, todo.isDueToday && !todo.isCompleted && !todo.isOverdue ? 0 : 4)
                        Spacer()
                    }
                )
                .overlay(
                    Group {
                        if todo.isOverdue {
                            RoundedRectangle(cornerRadius: 14)
                                .strokeBorder(overdueGradient, lineWidth: 1.5)
                        }
                    }
                )
        )
        .contentShape(Rectangle())
        .onTapGesture { withAnimation(.spring(response: 0.25)) { expanded.toggle() } }
        .contextMenu {
            Button { viewModel.toggleTodoCompletion(todo) } label: {
                Label(todo.isCompleted ? "未完了に戻す" : "完了にする", systemImage: todo.isCompleted ? "arrow.uturn.backward" : "checkmark.circle")
            }
            Button { viewModel.startEditing(todo) } label: {
                Label("編集", systemImage: "pencil")
            }
            if todo.dueDate != nil && !todo.isCompleted {
                Button {
                    let _ = viewModel.addToCalendar(todo)
                } label: {
                    Label("カレンダーに追加", systemImage: "calendar.badge.plus")
                }
            }
            Divider()
            Button(role: .destructive) { viewModel.deleteSingle(todo) } label: {
                Label("削除", systemImage: "trash")
            }
        }
    }
    
    // MARK: - Checkbox
    private var checkBox: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                viewModel.toggleTodoCompletion(todo)
            }
            if !todo.isCompleted {
                withAnimation(.interpolatingSpring(stiffness: 300, damping: 10)) {
                    checkScale = 1.08
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(.spring()) { checkScale = 1.0 }
                }
            }
        } label: {
            ZStack {
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: todo.isCompleted
                                ? [Color.progressGreen, Color(red: 0.1, green: 0.7, blue: 0.4)]
                                : [priorityColor, priorityColor.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
                    .frame(width: 28, height: 28)

                if todo.isCompleted {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.progressGreen, Color(red: 0.1, green: 0.7, blue: 0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 28, height: 28)
                        .shadow(color: Color.progressGreen.opacity(0.4), radius: 6, x: 0, y: 3)

                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.2), radius: 1, x: 0, y: 1)
                }
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(checkScale)
    }

    private var priorityAccentColor: Color {
        if todo.isOverdue { return .red }
        switch todo.priority {
        case .high: return .red.opacity(0.8)
        case .medium: return .orange.opacity(0.7)
        case .low: return .gray.opacity(0.4)
        }
    }
    
    // MARK: - Content
    private var content: some View {
        VStack(alignment: .leading, spacing: 5) {
            // Title
            Text(todo.title)
                .font(.system(size: 16, weight: .medium))
                .strikethrough(todo.isCompleted)
                .foregroundColor(todo.isCompleted ? .secondary : .primary)
                .lineLimit(2)
            
            // Tags row
            HStack(spacing: 6) {
                // Category
                Text("\(todo.category.emoji) \(todo.category.displayName)")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                
                // Due date
                if let due = todo.dueDate {
                    Text("•")
                        .foregroundColor(.secondary)
                        .font(.caption2)
                    dueBadge(due)
                }
                
                Spacer()
                
                // Priority dot
                HStack(spacing: 3) {
                    Circle().fill(priorityColor).frame(width: 6, height: 6)
                    Text(todo.priority.displayName)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(priorityColor)
                }
            }
            
            // Subtask progress inline
            if !todo.subtasks.isEmpty {
                HStack(spacing: 6) {
                    ProgressView(value: todo.progress)
                        .tint(todo.progress >= 1.0 ? .progressGreen : .turquoise)
                    Text("\(todo.subtasks.filter(\.isCompleted).count)/\(todo.subtasks.count)")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .padding(.top, 2)
            }
        }
    }
    
    // MARK: - Expanded
    @ViewBuilder
    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Photo thumbnail
            if let photoData = todo.photoData {
                TodoPhotoThumbnail(imageData: photoData, maxHeight: 150) {
                    showPhotoViewer = true
                }
                .sheet(isPresented: $showPhotoViewer) {
                    PhotoViewer(imageData: photoData)
                }
            }
            
            if !todo.memo.isEmpty {
                Text(todo.memo)
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color(.systemGray6)))
            }
            
            if !todo.subtasks.isEmpty {
                ForEach(todo.subtasks) { sub in
                    HStack(spacing: 8) {
                        Image(systemName: sub.isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 14))
                            .foregroundColor(sub.isCompleted ? .progressGreen : Color(.systemGray3))
                        Text(sub.title)
                            .font(.system(size: 13))
                            .strikethrough(sub.isCompleted)
                            .foregroundColor(sub.isCompleted ? .secondary : .primary)
                    }
                }
            }
            
            // Action buttons
            HStack(spacing: 12) {
                actionButton("編集", icon: "pencil", color: .blue) {
                    viewModel.startEditing(todo)
                }
                actionButton(todo.isCompleted ? "未完了" : "完了", icon: todo.isCompleted ? "arrow.uturn.backward" : "checkmark", color: todo.isCompleted ? .orange : .progressGreen) {
                    viewModel.toggleTodoCompletion(todo)
                }
                Spacer()
                actionButton("削除", icon: "trash", color: .red) {
                    viewModel.deleteSingle(todo)
                }
            }
            .padding(.top, 4)
        }
    }
    
    private func actionButton(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(color.opacity(0.1))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
    
    private func dueBadge(_ date: Date) -> some View {
        let text = badgeText(date)
        let color: Color = todo.isOverdue ? .red : (todo.isDueToday ? .orange : .secondary)
        return HStack(spacing: 2) {
            Image(systemName: badgeIcon)
                .font(.system(size: 9))
            Text(text)
                .font(.system(size: 11, weight: todo.isOverdue || todo.isDueToday ? .bold : .regular))
        }
        .foregroundColor(color)
    }

    private var badgeIcon: String {
        switch todo.dueDateMode {
        case .dailyRecurring: return "repeat.circle.fill"
        case .allDay: return "sun.max.fill"
        case .dateTime, .none: return todo.isOverdue ? "exclamationmark.triangle.fill" : "calendar"
        }
    }

    private func badgeText(_ date: Date) -> String {
        switch todo.dueDateMode {
        case .dailyRecurring:
            let f = DateFormatter(); f.dateFormat = "HH:mm"
            return "毎日 \(f.string(from: date))"
        case .allDay:
            return formatDue(date) + " 終日"
        case .dateTime, .none:
            let f = DateFormatter(); f.locale = Locale(identifier: "ja_JP")
            f.dateFormat = "HH:mm"
            return formatDue(date) + " " + f.string(from: date)
        }
    }
    
    private var priorityColor: Color {
        switch todo.priority {
        case .high: return .red
        case .medium: return .orange
        case .low: return .gray
        }
    }
    
    private var borderColor: Color {
        todo.isOverdue ? .red.opacity(0.5) : .clear
    }

    private var overdueGradient: LinearGradient {
        LinearGradient(
            colors: [.red.opacity(0.5), .red.opacity(0.2)],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    private func formatDue(_ date: Date) -> String {
        let cal = Calendar.current
        if cal.isDateInToday(date) { return "今日" }
        if cal.isDateInTomorrow(date) { return "明日" }
        if cal.isDateInYesterday(date) { return "昨日" }
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M/d"
        return f.string(from: date)
    }
}

// MARK: - Add Todo Sheet
struct AddTodoSheet: View {
    @ObservedObject var viewModel: TodosViewModel
    @State private var addToCalendar = false
    @State private var photoData: Data?
    
    var body: some View {
        NavigationStack {
            Form {
                Section("内容") {
                    TextField("タイトル", text: $viewModel.newTodoTitle)
                    TextEditor(text: $viewModel.newTodoMemo)
                        .frame(minHeight: 60)
                        .overlay(alignment: .topLeading) {
                            if viewModel.newTodoMemo.isEmpty {
                                Text("メモ（任意）")
                                    .foregroundColor(Color(.placeholderText))
                                    .padding(.top, 8)
                                    .padding(.leading, 5)
                                    .allowsHitTesting(false)
                            }
                        }
                }
                
                // Photo section
                Section {
                    TodoPhotoPicker(selectedImageData: $photoData)
                }
                
                Section("優先度") {
                    Picker("優先度", selection: $viewModel.selectedPriority) {
                        ForEach(TodoPriority.allCases, id: \.self) { p in
                            Text(p.displayName).tag(p)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("カテゴリ") {
                    Picker("カテゴリ", selection: $viewModel.selectedCategory) {
                        ForEach(TodoCategory.allCases, id: \.self) { c in
                            Label(c.displayName, systemImage: "").tag(c)
                        }
                    }
                }
                Section("期限 & リマインダー") {
                    Toggle("期限を設定", isOn: $viewModel.hasDueDate)
                    if viewModel.hasDueDate {
                        Picker("期限タイプ", selection: $viewModel.dueDateMode) {
                            ForEach([TodoDueDateMode.dateTime, .allDay, .dailyRecurring], id: \.self) { mode in
                                Label(mode.displayName, systemImage: mode.icon).tag(mode)
                            }
                        }
                        Text(viewModel.dueDateMode.shortDescription)
                            .font(.caption).foregroundColor(.secondary)
                        switch viewModel.dueDateMode {
                        case .dateTime:
                            DatePicker("日時", selection: $viewModel.dueDate,
                                       displayedComponents: [.date, .hourAndMinute])
                        case .allDay:
                            DatePicker("日付", selection: $viewModel.dueDate,
                                       displayedComponents: [.date])
                        case .dailyRecurring:
                            DatePicker("時刻", selection: $viewModel.dueDate,
                                       displayedComponents: [.hourAndMinute])
                        case .none:
                            EmptyView()
                        }
                        if viewModel.dueDateMode == .dateTime {
                            Picker("リマインダー", selection: $viewModel.reminderMinutesBefore) {
                                Text("時刻ぴったり").tag(0)
                                Text("5分前").tag(5)
                                Text("15分前").tag(15)
                                Text("30分前").tag(30)
                                Text("1時間前").tag(60)
                                Text("3時間前").tag(180)
                                Text("1日前").tag(1440)
                            }
                        }
                        if viewModel.dueDateMode == .dateTime || viewModel.dueDateMode == .allDay {
                            Toggle(isOn: $addToCalendar) {
                                Label("iPhoneカレンダーにも追加", systemImage: "calendar.badge.plus")
                            }
                        }
                    }
                }
            }
            .navigationTitle("新しいTODO")
            .onChange(of: viewModel.hasDueDate) { _, newValue in
                if newValue && viewModel.dueDateMode == .none {
                    viewModel.dueDateMode = .dateTime
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        viewModel.newTodoTitle = ""
                        viewModel.newTodoMemo = ""
                        viewModel.hasDueDate = false
                        photoData = nil
                        viewModel.showAddSheet = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("追加") {
                        let title = viewModel.newTodoTitle
                        let memo = viewModel.newTodoMemo
                        let dueDate = viewModel.dueDate
                        let shouldAddCal = addToCalendar && viewModel.hasDueDate
                        let imageData = photoData
                        viewModel.addTodoWithPhoto(photoData: imageData)
                        if shouldAddCal {
                            let _ = CalendarService.shared.addTodoToCalendar(
                                title: title,
                                dueDate: dueDate,
                                notes: memo.isEmpty ? nil : memo
                            )
                        }
                    }
                    .fontWeight(.bold)
                    .disabled(viewModel.newTodoTitle.isEmpty)
                }
            }
        }
    }
}

// MARK: - Edit Todo Sheet
struct EditTodoSheet: View {
    @ObservedObject var viewModel: TodosViewModel
    @State private var editPhotoData: Data?
    
    var body: some View {
        NavigationStack {
            Form {
                Section("内容") {
                    TextField("タイトル", text: $viewModel.editTitle)
                    TextEditor(text: $viewModel.editMemo)
                        .frame(minHeight: 60)
                        .overlay(alignment: .topLeading) {
                            if viewModel.editMemo.isEmpty {
                                Text("メモ（任意）")
                                    .foregroundColor(Color(.placeholderText))
                                    .padding(.top, 8)
                                    .padding(.leading, 5)
                                    .allowsHitTesting(false)
                            }
                        }
                }
                
                // Photo section
                Section {
                    TodoPhotoPicker(selectedImageData: Binding(
                        get: { editPhotoData ?? viewModel.editingTodo?.photoData },
                        set: { editPhotoData = $0 }
                    ))
                }
                
                Section("優先度") {
                    Picker("優先度", selection: $viewModel.editPriority) {
                        ForEach(TodoPriority.allCases, id: \.self) { p in
                            Text(p.displayName).tag(p)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("カテゴリ") {
                    Picker("カテゴリ", selection: $viewModel.editCategory) {
                        ForEach(TodoCategory.allCases, id: \.self) { c in
                            Label(c.displayName, systemImage: "").tag(c)
                        }
                    }
                }
                Section("期限 & リマインダー") {
                    Toggle("期限を設定", isOn: $viewModel.editHasDueDate)
                    if viewModel.editHasDueDate {
                        Picker("期限タイプ", selection: $viewModel.editDueDateMode) {
                            ForEach([TodoDueDateMode.dateTime, .allDay, .dailyRecurring], id: \.self) { mode in
                                Label(mode.displayName, systemImage: mode.icon).tag(mode)
                            }
                        }
                        Text(viewModel.editDueDateMode.shortDescription)
                            .font(.caption).foregroundColor(.secondary)
                        switch viewModel.editDueDateMode {
                        case .dateTime:
                            DatePicker("日時", selection: $viewModel.editDueDate,
                                       displayedComponents: [.date, .hourAndMinute])
                        case .allDay:
                            DatePicker("日付", selection: $viewModel.editDueDate,
                                       displayedComponents: [.date])
                        case .dailyRecurring:
                            DatePicker("時刻", selection: $viewModel.editDueDate,
                                       displayedComponents: [.hourAndMinute])
                        case .none:
                            EmptyView()
                        }
                        if viewModel.editDueDateMode == .dateTime {
                            Picker("リマインダー", selection: $viewModel.editReminderMinutesBefore) {
                                Text("時刻ぴったり").tag(0)
                                Text("5分前").tag(5)
                                Text("15分前").tag(15)
                                Text("30分前").tag(30)
                                Text("1時間前").tag(60)
                                Text("3時間前").tag(180)
                                Text("1日前").tag(1440)
                            }
                        }
                    }
                }
            }
            .onChange(of: viewModel.editHasDueDate) { _, newValue in
                if newValue && viewModel.editDueDateMode == .none {
                    viewModel.editDueDateMode = .dateTime
                }
            }
            .navigationTitle("TODOを編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { 
                    Button("キャンセル") { 
                        editPhotoData = nil
                        viewModel.cancelEdit() 
                    } 
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { 
                        viewModel.saveEditWithPhoto(photoData: editPhotoData)
                        editPhotoData = nil
                    }
                        .fontWeight(.bold)
                        .disabled(viewModel.editTitle.isEmpty)
                }
            }
            .onAppear {
                editPhotoData = viewModel.editingTodo?.photoData
            }
        }
    }
}

// MARK: - Progress Header (kept for HomeView compatibility)
struct TodoProgressHeader: View {
    @ObservedObject var viewModel: TodosViewModel
    
    var body: some View {
        EmptyView()
    }
}

struct TodoCategoryChartData {
    let category: String
    let count: Int
}
