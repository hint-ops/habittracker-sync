import Foundation

// MARK: - AI Chat Models
/// AIチャット機能のモデル

struct AIChatMessage: Identifiable, Codable {
    let id: UUID
    var content: String
    var isUser: Bool
    var timestamp: Date
    var type: AIChatMessageType

    init(id: UUID = UUID(), content: String, isUser: Bool, timestamp: Date = Date(), type: AIChatMessageType = .text) {
        self.id = id
        self.content = content
        self.isUser = isUser
        self.timestamp = timestamp
        self.type = type
    }
}

enum AIChatMessageType: String, Codable {
    case text = "text"
    case habitSuggestion = "habit_suggestion"
    case workoutPlan = "workout_plan"
    case motivation = "motivation"
}

struct AIChatSession: Identifiable, Codable {
    let id: UUID
    var messages: [AIChatMessage]
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), messages: [AIChatMessage] = [], createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.messages = messages
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
