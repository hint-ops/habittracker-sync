import Foundation

/// Widget Extension内で使うシンプルなデコード用モデル.
/// メインアプリの `WidgetDataService.Snapshot` と同一形式.
/// App Group Identifier は両方で一致させる必要がある.
enum WidgetShared {
    static let appGroupId = "group.com.rileytestut.AltStore.2B26KJUA65"
    static let habitSnapshotKey = "widget.habit.snapshot"
    static let todoSnapshotKey = "widget.todo.snapshot"

    // MARK: - Habit Snapshot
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

        static let placeholder = Snapshot(
            date: Date(),
            totalToday: 5,
            completedToday: 3,
            maxStreak: 12,
            items: [
                Item(id: UUID(), name: "朝のジョギング", emoji: "🏃", completed: true, streak: 12),
                Item(id: UUID(), name: "読書", emoji: "📚", completed: true, streak: 8),
                Item(id: UUID(), name: "瞑想", emoji: "🧘", completed: true, streak: 5),
                Item(id: UUID(), name: "日記", emoji: "📓", completed: false, streak: 3),
                Item(id: UUID(), name: "水分補給", emoji: "💧", completed: false, streak: 2)
            ]
        )
    }

    // MARK: - Todo Snapshot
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
            let priority: String
            let dueDisplay: String?
            let isOverdue: Bool
            let isDueToday: Bool
            let categoryEmoji: String
        }

        static let placeholder = TodoSnapshot(
            date: Date(),
            totalActive: 4,
            dueTodayCount: 2,
            overdueCount: 1,
            highPriorityCount: 2,
            items: [
                Item(id: UUID(), title: "書類提出", priority: "high", dueDisplay: "今日 17:00",
                     isOverdue: false, isDueToday: true, categoryEmoji: "💼"),
                Item(id: UUID(), title: "夕食の買い物", priority: "medium", dueDisplay: "今日 18:30",
                     isOverdue: false, isDueToday: true, categoryEmoji: "🛍️"),
                Item(id: UUID(), title: "先月の領収書整理", priority: "low", dueDisplay: "昨日",
                     isOverdue: true, isDueToday: false, categoryEmoji: "📌"),
                Item(id: UUID(), title: "運動", priority: "medium", dueDisplay: "毎日 20:00",
                     isOverdue: false, isDueToday: true, categoryEmoji: "💪")
            ]
        )
    }

    static func loadSnapshot() -> Snapshot {
        guard let defaults = UserDefaults(suiteName: appGroupId),
              let data = defaults.data(forKey: habitSnapshotKey),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) else {
            return .placeholder
        }
        return snapshot
    }

    static func loadTodoSnapshot() -> TodoSnapshot {
        guard let defaults = UserDefaults(suiteName: appGroupId),
              let data = defaults.data(forKey: todoSnapshotKey),
              let snapshot = try? JSONDecoder().decode(TodoSnapshot.self, from: data) else {
            return .placeholder
        }
        return snapshot
    }
}
