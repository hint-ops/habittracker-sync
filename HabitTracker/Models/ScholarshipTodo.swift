import Foundation
import SwiftData

@Model
final class ScholarshipTodo {
    var id: UUID
    var name: String
    var amount: String
    var deadline: Date?
    var applicationMethod: String
    var eligibility: String
    var myStatusRawValue: String
    var notes: String
    var isCompleted: Bool
    var priorityRawValue: String
    var createdAt: Date
    var completedAt: Date?
    var sortOrder: Int

    @Transient
    var myStatus: ScholarshipMyStatus {
        get { ScholarshipMyStatus(rawValue: myStatusRawValue) ?? .eligible }
        set { myStatusRawValue = newValue.rawValue }
    }

    @Transient
    var priority: ScholarshipPriority {
        get { ScholarshipPriority(rawValue: priorityRawValue) ?? .medium }
        set { priorityRawValue = newValue.rawValue }
    }

    var isOverdue: Bool {
        guard let deadline = deadline else { return false }
        return !isCompleted && deadline < Date()
    }

    var daysUntilDeadline: Int? {
        guard let deadline = deadline else { return nil }
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        let end = calendar.startOfDay(for: deadline)
        return calendar.dateComponents([.day], from: start, to: end).day
    }

    init(
        id: UUID = UUID(),
        name: String,
        amount: String = "",
        deadline: Date? = nil,
        applicationMethod: String = "",
        eligibility: String = "",
        myStatus: ScholarshipMyStatus = .eligible,
        notes: String = "",
        priority: ScholarshipPriority = .medium,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.amount = amount
        self.deadline = deadline
        self.applicationMethod = applicationMethod
        self.eligibility = eligibility
        self.myStatusRawValue = myStatus.rawValue
        self.notes = notes
        self.isCompleted = false
        self.priorityRawValue = priority.rawValue
        self.createdAt = Date()
        self.completedAt = nil
        self.sortOrder = sortOrder
    }
}

enum ScholarshipMyStatus: String, CaseIterable, Identifiable {
    case eligible = "eligible"
    case ineligible = "ineligible"
    case pending = "pending"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .eligible: return "該当"
        case .ineligible: return "不可"
        case .pending: return "確認中"
        }
    }

    var color: String {
        switch self {
        case .eligible: return "#4CAF50"
        case .ineligible: return "#F44336"
        case .pending: return "#FF9800"
        }
    }
}

enum ScholarshipPriority: String, CaseIterable, Identifiable {
    case high = "high"
    case medium = "medium"
    case low = "low"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .high: return "高"
        case .medium: return "中"
        case .low: return "低"
        }
    }

    var color: String {
        switch self {
        case .high: return "#F44336"
        case .medium: return "#FF9800"
        case .low: return "#2196F3"
        }
    }
}
