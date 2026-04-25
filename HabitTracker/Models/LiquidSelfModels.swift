import Foundation
import SwiftData
import SwiftUI

enum LiquidBranch: String, Codable, CaseIterable, Identifiable {
    case vulnerability = "vulnerability"
    case strength      = "strength"
    case consistency   = "consistency"
    case flexibility   = "flexibility"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .vulnerability: return "弱み"
        case .strength:      return "強み"
        case .consistency:   return "一貫性"
        case .flexibility:   return "柔軟性"
        }
    }
    var icon: String {
        switch self {
        case .vulnerability: return "heart.fill"
        case .strength:      return "bolt.fill"
        case .consistency:   return "anchor.fill"
        case .flexibility:   return "water.waves"
        }
    }
    var color: Color {
        switch self {
        case .vulnerability: return .pink
        case .strength:      return .orange
        case .consistency:   return .indigo
        case .flexibility:   return .teal
        }
    }
    var shortDescription: String {
        switch self {
        case .vulnerability: return "親近感・信頼・癒し"
        case .strength:      return "尊敬・安心・期待"
        case .consistency:   return "予測・信用・物語"
        case .flexibility:   return "適応・共生・変化"
        }
    }
}

@Model
final class LiquidSelfCoreValue {
    @Attribute(.unique) var id: UUID
    var name: String
    var detail: String
    var emoji: String
    var priority: Int
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        detail: String = "",
        emoji: String = "✨",
        priority: Int = 3
    ) {
        self.id = id
        self.name = name
        self.detail = detail
        self.emoji = emoji
        self.priority = max(1, min(5, priority))
        self.createdAt = Date()
    }
}

@Model
final class LiquidSelfContext {
    @Attribute(.unique) var id: UUID
    var name: String
    var emoji: String
    var colorRawValue: String
    var sortOrder: Int
    var targetVulnerability: Int
    var targetStrength: Int
    var targetConsistency: Int
    var targetFlexibility: Int
    var intentionNote: String
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        emoji: String = "🌐",
        colorRawValue: String = "blue",
        sortOrder: Int = 0,
        targetVulnerability: Int = 5,
        targetStrength: Int = 5,
        targetConsistency: Int = 5,
        targetFlexibility: Int = 5,
        intentionNote: String = ""
    ) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.colorRawValue = colorRawValue
        self.sortOrder = sortOrder
        self.targetVulnerability = max(1, min(10, targetVulnerability))
        self.targetStrength = max(1, min(10, targetStrength))
        self.targetConsistency = max(1, min(10, targetConsistency))
        self.targetFlexibility = max(1, min(10, targetFlexibility))
        self.intentionNote = intentionNote
        self.createdAt = Date()
        self.updatedAt = Date()
    }

    var color: Color {
        switch colorRawValue {
        case "blue": return .blue
        case "indigo": return .indigo
        case "purple": return .purple
        case "pink": return .pink
        case "red": return .red
        case "orange": return .orange
        case "yellow": return .yellow
        case "green": return .green
        case "teal": return .teal
        case "cyan": return .cyan
        default: return .blue
        }
    }

    func target(for branch: LiquidBranch) -> Int {
        switch branch {
        case .vulnerability: return targetVulnerability
        case .strength:      return targetStrength
        case .consistency:   return targetConsistency
        case .flexibility:   return targetFlexibility
        }
    }

    func setTarget(_ value: Int, for branch: LiquidBranch) {
        let v = max(1, min(10, value))
        switch branch {
        case .vulnerability: targetVulnerability = v
        case .strength:      targetStrength = v
        case .consistency:   targetConsistency = v
        case .flexibility:   targetFlexibility = v
        }
    }

    static func seedDefaults(context: ModelContext) {
        let descriptor = FetchDescriptor<LiquidSelfContext>()
        guard (try? context.fetch(descriptor))?.isEmpty ?? true else { return }
        let defaults: [(String, String, String, Int, Int, Int, Int, String)] = [
            ("職場", "💼", "blue",   3, 8, 7, 6, "能力と信頼性を重視。適度な弱みで親近感も。"),
            ("家族", "🏠", "pink",   7, 5, 8, 5, "本音を出しやすい場。一貫性が安心を生む。"),
            ("友人", "🤝", "green",  6, 6, 5, 7, "対等で柔軟。弱みも強みも出し合う。"),
            ("恋愛", "💕", "red",    8, 7, 6, 6, "深い親密さ。弱みの共有が信頼の土台。"),
            ("コミュニティ", "🌐", "purple", 5, 6, 6, 7, "多様な人との接点。柔軟さが鍵。"),
            ("SNS", "📱", "cyan",   4, 7, 5, 8, "広く浅く。強みと柔軟性で多様な共感を。")
        ]
        for (i, d) in defaults.enumerated() {
            let ctx = LiquidSelfContext(
                name: d.0, emoji: d.1, colorRawValue: d.2,
                sortOrder: i,
                targetVulnerability: d.3, targetStrength: d.4,
                targetConsistency: d.5, targetFlexibility: d.6,
                intentionNote: d.7
            )
            context.insert(ctx)
        }
        try? context.save()
    }

    static func seedCoreValuesIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<LiquidSelfCoreValue>()
        guard (try? context.fetch(descriptor))?.isEmpty ?? true else { return }
        let defaults = [
            ("誠実", "嘘をつかない。約束を守る", "🤝", 5),
            ("成長", "常に学び、変化を恐れない", "🌱", 5),
            ("共感", "人の痛みを感じ、手を差し伸べる", "❤️", 4),
            ("自由", "他者に依存せず、自分の意思で生きる", "🕊️", 4)
        ]
        for (name, detail, emoji, priority) in defaults {
            let v = LiquidSelfCoreValue(name: name, detail: detail, emoji: emoji, priority: priority)
            context.insert(v)
        }
        try? context.save()
    }
}

@Model
final class LiquidSelfEntry {
    var id: UUID
    var date: Date
    var contextID: UUID
    var contextNameSnapshot: String
    var actualVulnerability: Int
    var actualStrength: Int
    var actualConsistency: Int
    var actualFlexibility: Int
    var reflection: String
    var mood: Int // 1-5
    var createdAt: Date

    init(
        id: UUID = UUID(),
        date: Date,
        contextID: UUID,
        contextNameSnapshot: String,
        actualVulnerability: Int = 5,
        actualStrength: Int = 5,
        actualConsistency: Int = 5,
        actualFlexibility: Int = 5,
        reflection: String = "",
        mood: Int = 3
    ) {
        self.id = id
        self.date = date
        self.contextID = contextID
        self.contextNameSnapshot = contextNameSnapshot
        self.actualVulnerability = max(1, min(10, actualVulnerability))
        self.actualStrength = max(1, min(10, actualStrength))
        self.actualConsistency = max(1, min(10, actualConsistency))
        self.actualFlexibility = max(1, min(10, actualFlexibility))
        self.reflection = reflection
        self.mood = max(1, min(5, mood))
        self.createdAt = Date()
    }

    func actual(for branch: LiquidBranch) -> Int {
        switch branch {
        case .vulnerability: return actualVulnerability
        case .strength:      return actualStrength
        case .consistency:   return actualConsistency
        case .flexibility:   return actualFlexibility
        }
    }

    func setActual(_ value: Int, for branch: LiquidBranch) {
        let v = max(1, min(10, value))
        switch branch {
        case .vulnerability: actualVulnerability = v
        case .strength:      actualStrength = v
        case .consistency:   actualConsistency = v
        case .flexibility:   actualFlexibility = v
        }
    }

    var moodEmoji: String {
        switch mood {
        case 1: return "😢"
        case 2: return "😔"
        case 3: return "😐"
        case 4: return "🙂"
        case 5: return "🤩"
        default: return "😐"
        }
    }
}
