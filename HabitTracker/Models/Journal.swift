import Foundation
import SwiftData
import SwiftUI

@Model
final class JournalEntry {
    var id: UUID
    var date: Date
    var title: String
    var content: String
    var aiSummary: String
    var categoryRawValue: String
    var moodRawValue: String
    var tags: [String]
    var isFavorite: Bool
    var createdAt: Date
    var updatedAt: Date
    
    @Transient
    var category: JournalCategory {
        get { JournalCategory(rawValue: categoryRawValue) ?? .general }
        set { categoryRawValue = newValue.rawValue }
    }
    
    @Transient
    var mood: JournalMood {
        get { JournalMood(rawValue: moodRawValue) ?? .neutral }
        set { moodRawValue = newValue.rawValue }
    }
    
    init(
        id: UUID = UUID(),
        date: Date = Date(),
        title: String = "",
        content: String,
        aiSummary: String = "",
        categoryRawValue: String = JournalCategory.general.rawValue,
        moodRawValue: String = JournalMood.neutral.rawValue,
        tags: [String] = [],
        isFavorite: Bool = false
    ) {
        self.id = id
        self.date = date
        self.title = title
        self.content = content
        self.aiSummary = aiSummary
        self.categoryRawValue = categoryRawValue
        self.moodRawValue = moodRawValue
        self.tags = tags
        self.isFavorite = isFavorite
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

enum JournalCategory: String, Codable, CaseIterable {
    case general = "general"
    case aiChat = "ai_chat"
    case learning = "learning"
    case reflection = "reflection"
    case idea = "idea"
    case gratitude = "gratitude"
    case goal = "goal"
    
    var displayName: String {
        switch self {
        case .general: return "一般"
        case .aiChat: return "AI相談"
        case .learning: return "学び"
        case .reflection: return "振り返り"
        case .idea: return "アイデア"
        case .gratitude: return "感謝"
        case .goal: return "目標"
        }
    }
    
    var emoji: String {
        switch self {
        case .general: return "📝"
        case .aiChat: return "🤖"
        case .learning: return "💡"
        case .reflection: return "🪞"
        case .idea: return "💭"
        case .gratitude: return "🙏"
        case .goal: return "🎯"
        }
    }
    
    var color: String {
        switch self {
        case .general: return "gray"
        case .aiChat: return "blue"
        case .learning: return "purple"
        case .reflection: return "indigo"
        case .idea: return "yellow"
        case .gratitude: return "pink"
        case .goal: return "orange"
        }
    }

    var tintColor: Color {
        switch self {
        case .general: return .gray
        case .aiChat: return .blue
        case .learning: return .purple
        case .reflection: return .indigo
        case .idea: return .yellow
        case .gratitude: return .pink
        case .goal: return .orange
        }
    }
}

enum JournalMood: String, Codable, CaseIterable {
    case great = "great"
    case good = "good"
    case neutral = "neutral"
    case low = "low"
    case bad = "bad"
    
    var emoji: String {
        switch self {
        case .great: return "🤩"
        case .good: return "😊"
        case .neutral: return "😐"
        case .low: return "😔"
        case .bad: return "😢"
        }
    }
    
    var displayName: String {
        switch self {
        case .great: return "最高"
        case .good: return "良い"
        case .neutral: return "普通"
        case .low: return "微妙"
        case .bad: return "悪い"
        }
    }
}

// MARK: - AI Chat Conversation Parser

/// Represents a single parsed message from a pasted AI conversation
struct ChatMessage: Identifiable {
    let id = UUID()
    let role: ChatRole
    let content: String
    
    enum ChatRole {
        case user, ai
        var isUser: Bool { self == .user }
    }
}

extension String {
    /// Try to parse this string as an AI conversation (alternating user/AI messages).
    /// Returns nil if the text doesn't appear to be structured AI conversation.
    func parseChatMessages() -> [ChatMessage]? {
        // Known user prefixes
        let userPrefixes = [
            "あなた:", "あなた：",
            "ユーザー:", "ユーザー：",
            "私:", "私：",
            "User:", "user:",
            "Human:", "human:",
            "Me:", "Q:", "質問:"
        ]
        // Known AI prefixes
        let aiPrefixes = [
            "Gemini:", "Gemini：",
            "AI:", "AI：",
            "ChatGPT:", "ChatGPT：",
            "Claude:", "Claude：",
            "GPT:", "GPT：",
            "コーチAI:", "コーチAI：",
            "アシスタント:", "アシスタント：",
            "Assistant:", "assistant:",
            "Bot:", "A:", "回答:"
        ]
        
        let lines = self.components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }
        
        // Require at least one user AND one AI prefix to be present
        let foundUser = userPrefixes.contains(where: { p in lines.contains(where: { $0.hasPrefix(p) }) })
        let foundAI   = aiPrefixes.contains(where: { p in lines.contains(where: { $0.hasPrefix(p) }) })
        guard foundUser && foundAI else { return nil }
        
        var messages: [ChatMessage] = []
        var currentRole: ChatMessage.ChatRole? = nil
        var currentLines: [String] = []
        
        func flush() {
            let text = currentLines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
            if let role = currentRole, !text.isEmpty {
                messages.append(ChatMessage(role: role, content: text))
            }
            currentLines = []
        }
        
        for line in lines {
            var matched = false
            for prefix in userPrefixes {
                if line.hasPrefix(prefix) {
                    flush()
                    currentRole = .user
                    let body = String(line.dropFirst(prefix.count)).trimmingCharacters(in: .whitespaces)
                    if !body.isEmpty { currentLines.append(body) }
                    matched = true; break
                }
            }
            if !matched {
                for prefix in aiPrefixes {
                    if line.hasPrefix(prefix) {
                        flush()
                        currentRole = .ai
                        let body = String(line.dropFirst(prefix.count)).trimmingCharacters(in: .whitespaces)
                        if !body.isEmpty { currentLines.append(body) }
                        matched = true; break
                    }
                }
            }
            if !matched, currentRole != nil, !line.isEmpty {
                currentLines.append(line)
            }
        }
        flush()
        
        return messages.count >= 2 ? messages : nil
    }
}
