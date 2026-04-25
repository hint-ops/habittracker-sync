import Foundation
import SwiftUI
import SwiftData

@MainActor
class TodosViewModel: ObservableObject {
    @Published var todos: [Todo] = []
    @Published var newTodoTitle: String = ""
    @Published var newTodoMemo: String = ""
    @Published var selectedPriority: TodoPriority = .medium
    @Published var selectedCategory: TodoCategory = .other
    @Published var dueDate: Date = Date()
    @Published var hasDueDate: Bool = false
    @Published var showAddSheet: Bool = false
    @Published var dueDateMode: TodoDueDateMode = .none
    @Published var reminderMinutesBefore: Int = 30
    
    // Edit mode properties
    @Published var editingTodo: Todo? = nil
    @Published var showEditSheet: Bool = false
    @Published var editTitle: String = ""
    @Published var editMemo: String = ""
    @Published var editPriority: TodoPriority = .medium
    @Published var editCategory: TodoCategory = .other
    @Published var editHasDueDate: Bool = false
    @Published var editDueDate: Date = Date()
    @Published var editDueDateMode: TodoDueDateMode = .none
    @Published var editReminderMinutesBefore: Int = 30
    
    // Category filter
    @Published var selectedCategoryFilter: TodoCategory? = nil
    
    // Wannado mode
    @Published var showWannadoMode: Bool = false
    
    var modelContext: ModelContext?
    
    func setup(context: ModelContext) {
        guard modelContext == nil else { return }
        modelContext = context
        loadTodos()
    }
    
    func loadTodos() {
        guard let modelContext else { return }
        let descriptor = FetchDescriptor<Todo>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        todos = (try? modelContext.fetch(descriptor)) ?? []
    }
    
    func saveTodos() {
        try? modelContext?.save()
        loadTodos()
        WidgetDataService.shared.refresh(todos: todos)
        updateAppBadge()
        NotificationSettings.shared.applyEveningTodoSummary(
            todoCount: activeTodos.count, overdueCount: overdueTodos.count,
            highPriCount: activeTodos.filter { $0.priority == .high }.count
        )
    }

    /// アイコンバッジを「期限切れTODO数」で更新.
    private func updateAppBadge() {
        let count = todos.filter { $0.isOverdue }.count
        UNUserNotificationCenter.current().setBadgeCount(count) { _ in }
    }
    
    func addTodo() {
        guard let modelContext, !newTodoTitle.isEmpty else { return }
        let effectiveMode = hasDueDate ? dueDateMode : .none
        let newTodo = Todo(
            title: newTodoTitle,
            memo: newTodoMemo,
            priorityRawValue: selectedPriority.rawValue,
            categoryRawValue: selectedCategory.rawValue,
            dueDate: hasDueDate ? dueDate : nil,
            dueDateMode: effectiveMode,
            reminderMinutesBefore: reminderMinutesBefore
        )
        modelContext.insert(newTodo)
        saveTodos()

        NotificationService.shared.scheduleTodo(
            todoId: newTodo.id, title: newTodoTitle,
            dueDate: newTodo.dueDate, mode: effectiveMode,
            minutesBefore: reminderMinutesBefore,
            priority: selectedPriority
        )

        // Reset fields
        newTodoTitle = ""
        newTodoMemo = ""
        selectedPriority = .medium
        selectedCategory = .other
        hasDueDate = false
        dueDateMode = .none
        reminderMinutesBefore = 30
        showAddSheet = false
        
        // Haptic feedback
        let impactMed = UIImpactFeedbackGenerator(style: .medium)
        impactMed.impactOccurred()
    }
    
    // MARK: - Calendar Sync
    func addToCalendar(_ todo: Todo) -> Bool {
        guard let dueDate = todo.dueDate else { return false }
        return CalendarService.shared.addTodoToCalendar(
            title: todo.title,
            dueDate: dueDate,
            notes: todo.memo.isEmpty ? nil : todo.memo
        )
    }
    
    func toggleTodoCompletion(_ todo: Todo) {
        todo.isCompleted.toggle()
        if todo.isCompleted {
            let today = Calendar.current.startOfDay(for: Date())
            let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
            let lastDay = todo.lastCompletedDate.map { Calendar.current.startOfDay(for: $0) }
            if lastDay == yesterday {
                todo.completionStreak += 1
            } else if lastDay == today {
                // 同日再完了: ストリークはそのまま
            } else {
                todo.completionStreak = 1
            }
            todo.lastCompletedDate = Date()
            todo.completedAt = Date()
        } else {
            todo.completedAt = nil
            // 取り消し時はストリーク維持（ペナルティなし）
        }
        saveTodos()
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
    }
    
    func deleteTodo(at offsets: IndexSet) {
        guard let modelContext else { return }
        for index in offsets {
            let target = todos[index]
            NotificationService.shared.cancelTodoNotification(todoId: target.id)
            modelContext.delete(target)
        }
        saveTodos()
    }
    
    // MARK: - Smart Sorted Lists
    var activeTodos: [Todo] {
        todos.filter { !$0.isCompleted }.sorted { lhs, rhs in
            // 1. Overdue first
            if lhs.isOverdue != rhs.isOverdue { return lhs.isOverdue }
            // 2. Due today next
            if lhs.isDueToday != rhs.isDueToday { return lhs.isDueToday }
            // 3. Higher priority first
            let pOrder: [String: Int] = ["high": 0, "medium": 1, "low": 2]
            let lp = pOrder[lhs.priorityRawValue] ?? 1
            let rp = pOrder[rhs.priorityRawValue] ?? 1
            if lp != rp { return lp < rp }
            // 4. Earlier due date first
            return (lhs.dueDate ?? Date.distantFuture) < (rhs.dueDate ?? Date.distantFuture)
        }
    }
    
    var completedTodos: [Todo] {
        todos.filter { $0.isCompleted }.sorted { ($0.completedAt ?? Date()) > ($1.completedAt ?? Date()) }
    }
    
    var overdueTodos: [Todo] {
        todos.filter { $0.isOverdue }
    }
    
    var dueTodayTodos: [Todo] {
        todos.filter { $0.isDueToday && !$0.isCompleted }
    }
    
    func todosByCategory(_ category: TodoCategory) -> [Todo] {
        todos.filter { $0.category == category && !$0.isCompleted }
    }
    
    // MARK: - Bulk Operations
    func deleteAllCompleted() {
        guard let modelContext else { return }
        let completed = completedTodos
        for todo in completed {
            modelContext.delete(todo)
        }
        saveTodos()
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
    }
    
    func completeAllOverdue() {
        for todo in overdueTodos {
            todo.isCompleted = true
            todo.completedAt = Date()
        }
        saveTodos()
    }
    
    func deleteSingle(_ todo: Todo) {
        NotificationService.shared.cancelTodoNotification(todoId: todo.id)
        modelContext?.delete(todo)
        saveTodos()
    }
    
    // MARK: - Edit Functions
    func startEditing(_ todo: Todo) {
        editingTodo = todo
        editTitle = todo.title
        editMemo = todo.memo
        editPriority = todo.priority
        editCategory = todo.category
        editHasDueDate = todo.dueDate != nil
        editDueDate = todo.dueDate ?? Date()
        editDueDateMode = todo.dueDateMode == .none && todo.dueDate != nil ? .dateTime : todo.dueDateMode
        editReminderMinutesBefore = todo.reminderMinutesBefore ?? 30
        showEditSheet = true
    }
    
    func saveEdit() {
        guard let todo = editingTodo,
              let index = todos.firstIndex(where: { $0.id == todo.id }) else { return }
        let target = todos[index]
        target.title = editTitle
        target.memo = editMemo
        target.priority = editPriority
        target.category = editCategory
        target.dueDate = editHasDueDate ? editDueDate : nil
        target.dueDateMode = editHasDueDate ? editDueDateMode : .none
        target.reminderMinutesBefore = editReminderMinutesBefore
        saveTodos()
        NotificationService.shared.scheduleTodo(
            todoId: target.id, title: target.title,
            dueDate: target.dueDate, mode: target.dueDateMode,
            minutesBefore: editReminderMinutesBefore,
            priority: target.priority
        )
        editingTodo = nil
        showEditSheet = false
        editTitle = ""
        editMemo = ""
        editHasDueDate = false
        editDueDateMode = .none
    }

    func saveEditWithPhoto(photoData: Data?) {
        guard let todo = editingTodo,
              let index = todos.firstIndex(where: { $0.id == todo.id }) else { return }
        let target = todos[index]
        target.title = editTitle
        target.memo = editMemo
        target.priority = editPriority
        target.category = editCategory
        target.dueDate = editHasDueDate ? editDueDate : nil
        target.dueDateMode = editHasDueDate ? editDueDateMode : .none
        target.reminderMinutesBefore = editReminderMinutesBefore
        target.photoData = photoData
        saveTodos()
        NotificationService.shared.scheduleTodo(
            todoId: target.id, title: target.title,
            dueDate: target.dueDate, mode: target.dueDateMode,
            minutesBefore: editReminderMinutesBefore,
            priority: target.priority
        )
        editingTodo = nil
        showEditSheet = false
        editTitle = ""
        editMemo = ""
        editHasDueDate = false
        editDueDateMode = .none
    }

    func cancelEdit() {
        editingTodo = nil
        showEditSheet = false
        editTitle = ""
        editMemo = ""
        editHasDueDate = false
        editDueDateMode = .none
    }
    
    // MARK: - Filtered Todos
    var filteredActiveTodos: [Todo] {
        let filtered = selectedCategoryFilter == nil 
            ? activeTodos 
            : activeTodos.filter { $0.category == selectedCategoryFilter }
        return filtered
    }
    
    // MARK: - Wannado
    var activeWannados: [Todo] {
        todos.filter { $0.isWannado && !$0.isCompleted }
            .sorted { $0.createdAt > $1.createdAt }
    }
    
    var completedWannados: [Todo] {
        todos.filter { $0.isWannado && $0.isCompleted }
            .sorted { ($0.completedAt ?? Date()) > ($1.completedAt ?? Date()) }
    }
    
    func addWannado() {
        guard let modelContext, !newTodoTitle.isEmpty else { return }
        let newTodo = Todo(
            title: newTodoTitle,
            memo: "",
            priorityRawValue: TodoPriority.low.rawValue,
            categoryRawValue: TodoCategory.other.rawValue,
            dueDate: nil,
            dueDateMode: .none,
            reminderMinutesBefore: nil
        )
        newTodo.isWannado = true
        modelContext.insert(newTodo)
        saveTodos()
        newTodoTitle = ""
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
    }
    
    func addTodo(_ todo: Todo) {
        guard let modelContext else { return }
        modelContext.insert(todo)
        saveTodos()
        NotificationService.shared.scheduleTodo(
            todoId: todo.id, title: todo.title,
            dueDate: todo.dueDate, mode: todo.dueDateMode,
            minutesBefore: todo.reminderMinutesBefore ?? 30,
            priority: todo.priority
        )
        let impactMed = UIImpactFeedbackGenerator(style: .medium)
        impactMed.impactOccurred()
    }
    
    func addTodoWithPhoto(photoData: Data?) {
        guard let modelContext, !newTodoTitle.isEmpty else { return }
        let effectiveMode = hasDueDate ? dueDateMode : .none
        let newTodo = Todo(
            title: newTodoTitle,
            memo: newTodoMemo,
            priorityRawValue: selectedPriority.rawValue,
            categoryRawValue: selectedCategory.rawValue,
            dueDate: hasDueDate ? dueDate : nil,
            photoData: photoData,
            dueDateMode: effectiveMode,
            reminderMinutesBefore: reminderMinutesBefore
        )
        modelContext.insert(newTodo)
        saveTodos()

        NotificationService.shared.scheduleTodo(
            todoId: newTodo.id, title: newTodoTitle,
            dueDate: newTodo.dueDate, mode: effectiveMode,
            minutesBefore: reminderMinutesBefore,
            priority: selectedPriority
        )

        newTodoTitle = ""
        newTodoMemo = ""
        selectedPriority = .medium
        selectedCategory = .other
        hasDueDate = false
        dueDateMode = .none
        reminderMinutesBefore = 30
        showAddSheet = false

        let impactMed = UIImpactFeedbackGenerator(style: .medium)
        impactMed.impactOccurred()
    }
}
