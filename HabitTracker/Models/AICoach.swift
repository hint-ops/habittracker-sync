import Foundation

// MARK: - AI Coach Models
/// AIコーチ機能のモデル

struct AICoachProfile: Identifiable, Codable {
    let id: UUID
    var name: String
    var personality: AICoachPersonality
    var expertise: [AICoachExpertise]
    var avatarURL: String?
    var isActive: Bool

    init(id: UUID = UUID(), name: String = "AIコーチ", personality: AICoachPersonality = .supportive, expertise: [AICoachExpertise] = [.general], avatarURL: String? = nil, isActive: Bool = true) {
        self.id = id
        self.name = name
        self.personality = personality
        self.expertise = expertise
        self.avatarURL = avatarURL
        self.isActive = isActive
    }
}

enum AICoachPersonality: String, Codable, CaseIterable {
    case supportive = "supportive"
    case strict = "strict"
    case friendly = "friendly"
    case professional = "professional"

    var displayName: String {
        switch self {
        case .supportive: return "サポート型"
        case .strict: return "厳しい型"
        case .friendly: return "友達型"
        case .professional: return "プロフェッショナル型"
        }
    }
}

enum AICoachExpertise: String, Codable, CaseIterable {
    case general = "general"
    case fitness = "fitness"
    case productivity = "productivity"
    case mindfulness = "mindfulness"
    case study = "study"

    var displayName: String {
        switch self {
        case .general: return "総合"
        case .fitness: return "フィットネス"
        case .productivity: return "生産性"
        case .mindfulness: return "マインドフルネス"
        case .study: return "学習"
        }
    }
}

struct AICoachInsight: Identifiable, Codable {
    let id: UUID
    var title: String
    var content: String
    var category: AICoachExpertise
    var createdAt: Date
    var isRead: Bool

    init(id: UUID = UUID(), title: String, content: String, category: AICoachExpertise = .general, createdAt: Date = Date(), isRead: Bool = false) {
        self.id = id
        self.title = title
        self.content = content
        self.category = category
        self.createdAt = createdAt
        self.isRead = isRead
    }
}
