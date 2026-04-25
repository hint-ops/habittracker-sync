import Foundation
import WidgetKit

/// App Groupを介してWidget ExtensionとデータをシェアするためのService.
/// Widget Extension側にも同じApp Group Identifierを設定する必要がある.
/// 設定方法は `WIDGET_SETUP.md` を参照.
final class WidgetDataService {
    static let shared = WidgetDataService()

    /// App Group Identifier — AltStore sideloadで自動生成されたIDと一致させる
    static let appGroupId = "group.com.rileytestut.AltStore.2B26KJUA65"

    /// Shared UserDefaults keys
    private static let habitSnapshotKey = "widget.habit.snapshot"
    private static let todoSnapshotKey = "widget.todo.snapshot"

    /// Widget-visible snapshot of today's habit progress
    struct Snapshot: Codable {
        let date: Date
        let totalToday: Int
        let completedToday: Int
        let maxStreak: Int
        let items: [Item]

        struct Item: Codable, Identifiable {
            let id: UUID
            let name: String
            let emoji: String
            let completed: Bool
            let streak: Int
        }
    }

    /// Widget-visible snapshot of TODOs
    struct TodoSnapshot: Codable {
        let date: Date
        let totalActive: Int
        let dueTodayCount: Int
        let overdueCount: Int
        let highPriorityCount: Int
        let items: [Item]

        struct Item: Codable, Identifiable {
            let id: UUID
            let title: String
            let priority: String   // low/medium/high
            let dueDisplay: String?
            let isOverdue: Bool
            let isDueToday: Bool
            let categoryEmoji: String
        }
    }

    private var defaults: UserDefaults? {
        UserDefaults(suiteName: Self.appGroupId)
    }

    /// 最新の習慣情報からSnapshotを書き込み、Widgetタイムラインを更新
    func refresh(habits: [Habit]) {
        let todayHabits = habits.filter { $0.isTargetDay(on: Date()) && !$0.isPaused }
        let items = todayHabits.prefix(6).map { h in
            Snapshot.Item(id: h.id, name: h.name, emoji: h.emoji,
                          completed: h.isCompletedToday(), streak: h.streak)
        }
        let completed = todayHabits.filter { $0.isCompletedToday() }.count
        let snapshot = Snapshot(
            date: Date(),
            totalToday: todayHabits.count,
            completedToday: completed,
            maxStreak: habits.map { $0.streak }.max() ?? 0,
            items: Array(items)
        )
        write(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// TODOのスナップショットを書き込みWidgetを更新
    func refresh(todos: [Todo]) {
        let active = todos.filter { !$0.isCompleted }
        // 優先: overdue → dueToday → highPriority → その他
        let sorted = active.sorted { lhs, rhs in
            if lhs.isOverdue != rhs.isOverdue { return lhs.isOverdue }
            if lhs.isDueToday != rhs.isDueToday { return lhs.isDueToday }
            let pOrder: [String: Int] = ["high": 0, "medium": 1, "low": 2]
            let lp = pOrder[lhs.priorityRawValue] ?? 1
            let rp = pOrder[rhs.priorityRawValue] ?? 1
            if lp != rp { return lp < rp }
            return (lhs.dueDate ?? .distantFuture) < (rhs.dueDate ?? .distantFuture)
        }
        let items = sorted.prefix(6).map { t in
            TodoSnapshot.Item(
                id: t.id,
                title: t.title,
                priority: t.priorityRawValue,
                dueDisplay: t.dueDateDisplay,
                isOverdue: t.isOverdue,
                isDueToday: t.isDueToday,
                categoryEmoji: t.category.emoji
            )
        }
        let snapshot = TodoSnapshot(
            date: Date(),
            totalActive: active.count,
            dueTodayCount: active.filter { $0.isDueToday }.count,
            overdueCount: active.filter { $0.isOverdue }.count,
            highPriorityCount: active.filter { $0.priority == .high }.count,
            items: Array(items)
        )
        write(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
    }

    func write(_ snapshot: Snapshot) {
        guard let defaults else { return }
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: Self.habitSnapshotKey)
        }
    }

    func write(_ snapshot: TodoSnapshot) {
        guard let defaults else { return }
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: Self.todoSnapshotKey)
        }
    }

    func read() -> Snapshot? {
        guard let defaults, let data = defaults.data(forKey: Self.habitSnapshotKey) else { return nil }
        return try? JSONDecoder().decode(Snapshot.self, from: data)
    }

    func readTodo() -> TodoSnapshot? {
        guard let defaults, let data = defaults.data(forKey: Self.todoSnapshotKey) else { return nil }
        return try? JSONDecoder().decode(TodoSnapshot.self, from: data)
    }
}
