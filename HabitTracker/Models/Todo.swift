import Foundation
import SwiftData
import SwiftUI

@Model
final class Todo {
    var id: UUID
    var title: String
    var memo: String
    var isCompleted: Bool
    var priorityRawValue: String
    var categoryRawValue: String
    var dueDate: Date?
    var createdAt: Date
    var completedAt: Date?
    
    @Relationship(deleteRule: .cascade, inverse: \Subtask.todo)
    var subtasks: [Subtask] = []
    
    var tags: [String] = []
    var photoData: Data?

    /// 期限の扱い方 (none/dateTime/allDay/dailyRecurring)
    var dueDateModeRawValue: String = TodoDueDateMode.none.rawValue
    /// 期限前の通知オフセット (分). nil の場合は30分前デフォルト.
    var reminderMinutesBefore: Int?
    /// 毎日Todoを完了し続けた連続日数 (dailyRecurring / 習慣的TodoのUX向上用).
    var completionStreak: Int = 0
    /// 最後に完了済みにした日 (ストリーク計算用).
    var lastCompletedDate: Date?
    /// Wannado (やりたいことリスト) フラグ.
    var isWannado: Bool = false
    
    #if canImport(UIKit)
    @Transient
    var photoImage: UIImage? {
        guard let photoData = photoData else { return nil }
        return UIImage(data: photoData)
    }
    #elseif canImport(AppKit)
    @Transient
    var photoImage: NSImage? {
        guard let photoData = photoData else { return nil }
        return NSImage(data: photoData)
    }
    #endif
    
    @Transient
    var priority: TodoPriority {
        get { TodoPriority(rawValue: priorityRawValue) ?? .medium }
        set { priorityRawValue = newValue.rawValue }
    }
    
    @Transient
    var category: TodoCategory {
        get { TodoCategory(rawValue: categoryRawValue) ?? .other }
        set { categoryRawValue = newValue.rawValue }
    }

    @Transient
    var dueDateMode: TodoDueDateMode {
        get {
            if let m = TodoDueDateMode(rawValue: dueDateModeRawValue) { return m }
            // レガシー互換: dueDate があれば dateTime, なければ none.
            return dueDate == nil ? .none : .dateTime
        }
        set { dueDateModeRawValue = newValue.rawValue }
    }
    
    init(id: UUID = UUID(), title: String, memo: String = "",
         priorityRawValue: String = TodoPriority.medium.rawValue,
         categoryRawValue: String = TodoCategory.other.rawValue,
         dueDate: Date? = nil, photoData: Data? = nil,
         dueDateMode: TodoDueDateMode = .none,
         reminderMinutesBefore: Int? = nil) {
        self.id = id
        self.title = title
        self.memo = memo
        self.isCompleted = false
        self.priorityRawValue = priorityRawValue
        self.categoryRawValue = categoryRawValue
        self.dueDate = dueDate
        self.photoData = photoData
        self.createdAt = Date()
        self.completedAt = nil
        self.dueDateModeRawValue = dueDateMode.rawValue
        self.reminderMinutesBefore = reminderMinutesBefore
    }
    
    var isOverdue: Bool {
        guard !isCompleted, let dueDate else { return false }
        switch dueDateMode {
        case .none, .dailyRecurring: return false
        case .dateTime: return dueDate < Date()
        case .allDay:
            let endOfDueDay = Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: dueDate) ?? dueDate
            return endOfDueDay < Date()
        }
    }
    
    var isDueToday: Bool {
        guard let dueDate else { return false }
        switch dueDateMode {
        case .none: return false
        case .dailyRecurring: return true
        case .dateTime, .allDay:
            return Calendar.current.isDateInToday(dueDate)
        }
    }

    /// 表示用の期限テキスト.
    var dueDateDisplay: String? {
        guard let dueDate else { return nil }
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        switch dueDateMode {
        case .none: return nil
        case .dateTime:
            f.dateFormat = "M月d日 HH:mm"
            return f.string(from: dueDate)
        case .allDay:
            f.dateFormat = "M月d日 (終日)"
            return f.string(from: dueDate)
        case .dailyRecurring:
            f.dateFormat = "HH:mm"
            return "毎日 \(f.string(from: dueDate))"
        }
    }
    
    var progress: Double {
        guard !subtasks.isEmpty else { return isCompleted ? 1.0 : 0.0 }
        let completed = subtasks.filter { $0.isCompleted }.count
        return Double(completed) / Double(subtasks.count)
    }
}

// MARK: - Bucket List Models
@Model
final class BucketListItem {
    var id: UUID
    var title: String
    var details: String
    var isCompleted: Bool
    var createdAt: Date
    var targetDate: Date?
    var completedAt: Date?
    var priority: Priority
    var category: Category
    
    enum Priority: Int, Codable, CaseIterable {
        case low = 0
        case medium = 1
        case high = 2
        
        var title: String {
            switch self {
            case .low: return "低"
            case .medium: return "中"
            case .high: return "高"
            }
        }
        
        var color: Color {
            switch self {
            case .low: return .gray
            case .medium: return .orange
            case .high: return .red
            }
        }
    }
    
    enum Category: String, Codable, CaseIterable {
        case travel = "旅行"
        case experience = "体験"
        case learning = "学習"
        case health = "健康"
        case finance = "資産"
        case career = "キャリア"
        case relationship = "人間関係"
        case other = "その他"
        
        var icon: String {
            switch self {
            case .travel: return "airplane"
            case .experience: return "star.fill"
            case .learning: return "book.fill"
            case .health: return "heart.fill"
            case .finance: return "yensign.circle.fill"
            case .career: return "briefcase.fill"
            case .relationship: return "person.2.fill"
            case .other: return "sparkles"
            }
        }
        
        var color: Color {
            switch self {
            case .travel: return .blue
            case .experience: return .purple
            case .learning: return .orange
            case .health: return .red
            case .finance: return .green
            case .career: return .brown
            case .relationship: return .pink
            case .other: return .gray
            }
        }
    }
    
    init(
        id: UUID = UUID(),
        title: String,
        details: String = "",
        isCompleted: Bool = false,
        createdAt: Date = Date(),
        targetDate: Date? = nil,
        completedAt: Date? = nil,
        priority: Priority = .medium,
        category: Category = .experience
    ) {
        self.id = id
        self.title = title
        self.details = details
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.targetDate = targetDate
        self.completedAt = completedAt
        self.priority = priority
        self.category = category
    }
}

@Model
final class Subtask {
    var id: UUID
    var title: String
    var isCompleted: Bool
    var todo: Todo?
    
    init(id: UUID = UUID(), title: String, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
    }
}

/// TODOの期限設定モード.
enum TodoDueDateMode: String, Codable, CaseIterable {
    case none = "none"
    case dateTime = "dateTime"
    case allDay = "allDay"
    case dailyRecurring = "dailyRecurring"

    var displayName: String {
        switch self {
        case .none: return "なし"
        case .dateTime: return "日付と時刻"
        case .allDay: return "終日"
        case .dailyRecurring: return "毎日同じ時刻"
        }
    }

    var icon: String {
        switch self {
        case .none: return "minus.circle"
        case .dateTime: return "clock.fill"
        case .allDay: return "sun.max.fill"
        case .dailyRecurring: return "repeat.circle.fill"
        }
    }

    var shortDescription: String {
        switch self {
        case .none: return "期限なし"
        case .dateTime: return "指定日時に通知"
        case .allDay: return "その日1日有効"
        case .dailyRecurring: return "毎日同じ時刻に通知"
        }
    }
}

enum TodoPriority: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    
    var displayName: String {
        switch self {
        case .low: return "低"
        case .medium: return "中"
        case .high: return "高"
        }
    }
    
    var color: Color {
        switch self {
        case .low: return .gray
        case .medium: return .orange
        case .high: return .red
        }
    }
    
    var icon: String {
        switch self {
        case .low: return "exclamationmark.circle"
        case .medium: return "exclamationmark.circle.fill"
        case .high: return "exclamationmark.triangle.fill"
        }
    }
}

enum TodoCategory: String, Codable, CaseIterable {
    case work = "work"
    case personal = "personal"
    case shopping = "shopping"
    case health = "health"
    case study = "study"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .work: return "仕事"
        case .personal: return "個人"
        case .shopping: return "買い物"
        case .health: return "健康"
        case .study: return "勉強"
        case .other: return "その他"
        }
    }
    
    var emoji: String {
        switch self {
        case .work: return "💼"
        case .personal: return "🏠"
        case .shopping: return "🛍️"
        case .health: return "💪"
        case .study: return "📚"
        case .other: return "📌"
        }
    }
    
    var color: Color {
        switch self {
        case .work: return .blue
        case .personal: return .purple
        case .shopping: return .pink
        case .health: return .green
        case .study: return .orange
        case .other: return .gray
        }
    }
}
