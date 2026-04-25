import Foundation
import SwiftData
import SwiftUI

// MARK: - Growth Phase

enum RelationshipGrowthPhase: String, Codable, CaseIterable, Identifiable {
    case greeting = "greeting"         // 挨拶・軽い接触
    case casualChat = "casual_chat"    // 雑談・共通点探し
    case deepTalk = "deep_talk"        // 深い話題・相談
    case invite = "invite"             // 誘い（目標達成）
    case maintenance = "maintenance"   // 関係維持（達成後）

    var id: String { rawValue }

    var label: String {
        switch self {
        case .greeting: return "挨拶フェーズ"
        case .casualChat: return "雑談フェーズ"
        case .deepTalk: return "深層フェーズ"
        case .invite: return "招待フェーズ"
        case .maintenance: return "維持フェーズ"
        }
    }

    var icon: String {
        switch self {
        case .greeting: return "hand.wave.fill"
        case .casualChat: return "bubble.left.and.bubble.right.fill"
        case .deepTalk: return "brain.head.profile"
        case .invite: return "wineglass.fill"
        case .maintenance: return "infinite"
        }
    }

    var color: Color {
        switch self {
        case .greeting: return .cyan
        case .casualChat: return .green
        case .deepTalk: return .orange
        case .invite: return .pink
        case .maintenance: return .purple
        }
    }

    var description: String {
        switch self {
        case .greeting:
            return "短い挨拶やSNSリアクション。頻度高く、負荷低く。"
        case .casualChat:
            return "日常の雑談、趣味の共有。共通点を探す段階。"
        case .deepTalk:
            return "価値観の共有、相談を受ける。信頼が深まる。"
        case .invite:
            return "お酒や食事に誘う。目標達成のフェーズ！"
        case .maintenance:
            return "関係性を維持・発展させていく長期的なフェーズ。"
        }
    }

    /// このフェーズに入るのに必要な最低親密度
    var requiredIntimacy: Int {
        switch self {
        case .greeting: return 1
        case .casualChat: return 4
        case .deepTalk: return 6
        case .invite: return 8
        case .maintenance: return 10
        }
    }

    /// このフェーズでの推奨接触間隔（日数）の基準値
    var baseIntervalDays: Int {
        switch self {
        case .greeting: return 2
        case .casualChat: return 4
        case .deepTalk: return 7
        case .invite: return 14
        case .maintenance: return 30
        }
    }

    /// 次のフェーズ
    var next: RelationshipGrowthPhase? {
        switch self {
        case .greeting: return .casualChat
        case .casualChat: return .deepTalk
        case .deepTalk: return .invite
        case .invite: return .maintenance
        case .maintenance: return nil
        }
    }
}

// MARK: - Category

enum RelationshipCategory: String, Codable, CaseIterable, Identifiable {
    case family = "家族"
    case friend = "友人"
    case work = "職場"
    case romantic = "恋愛"
    case mentor = "師弟"
    case community = "コミュニティ"
    case other = "その他"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .family: return "house.fill"
        case .friend: return "person.2.fill"
        case .work: return "briefcase.fill"
        case .romantic: return "heart.fill"
        case .mentor: return "lightbulb.fill"
        case .community: return "person.3.fill"
        case .other: return "person.fill"
        }
    }

    var color: Color {
        switch self {
        case .family: return .orange
        case .friend: return .green
        case .work: return .blue
        case .romantic: return .pink
        case .mentor: return .yellow
        case .community: return .purple
        case .other: return .gray
        }
    }
}

// MARK: - Status

enum RelationshipStatus: String, Codable, CaseIterable {
    case active = "active"
    case faded = "faded"
    case ended = "ended"
    case reconnecting = "reconnecting"

    var label: String {
        switch self {
        case .active: return "進行中"
        case .faded: return "距離あり"
        case .ended: return "縁切り"
        case .reconnecting: return "再構築"
        }
    }

    var color: Color {
        switch self {
        case .active: return .green
        case .faded: return .orange
        case .ended: return .gray
        case .reconnecting: return .blue
        }
    }
}

// MARK: - Energy Flow

enum EnergyFlow: String, Codable, CaseIterable {
    case positive = "positive"
    case neutral = "neutral"
    case negative = "negative"

    var emoji: String {
        switch self {
        case .positive: return "⚡️"
        case .neutral: return "☁️"
        case .negative: return "🪫"
        }
    }

    var label: String {
        switch self {
        case .positive: return "充電"
        case .neutral: return "中性"
        case .negative: return "消耗"
        }
    }

    var color: Color {
        switch self {
        case .positive: return .green
        case .neutral: return .yellow
        case .negative: return .red
        }
    }
}

// MARK: - Episode Log

struct RelationshipEpisode: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var date: Date
    var title: String
    var content: String
    var mood: Int // 1-5
    var energyFlowRaw: String
    var lesson: String
    var tags: [String]

    var energyFlow: EnergyFlow {
        EnergyFlow(rawValue: energyFlowRaw) ?? .neutral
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

// MARK: - SwiftData Model

@Model
final class RelationshipNode {
    var id: UUID
    var name: String
    var categoryRaw: String
    var statusRaw: String
    var intimacy: Int // 1-10
    var trust: Int // 1-10
    var energyFlowRaw: String
    var firstMetDate: Date?
    var endedDate: Date?
    var notes: String
    var episodesJSON: String
    var createdAt: Date
    var updatedAt: Date
    var isPinned: Bool
    var avatarEmoji: String

    // MARK: - Growth Plan (指数関数的関係性発展)
    var growthGoal: String?         // 例: "お酒に連れていく"
    var growthTargetIntimacy: Int = 8
    var growthRate: Double = 0.12 // 1接触あたりの親密度上昇率
    var nextContactDate: Date? = nil
    var contactCount: Int = 0      // 累積接触回数
    var lastContactDate: Date? = nil

    init(
        id: UUID = UUID(),
        name: String,
        category: RelationshipCategory,
        status: RelationshipStatus = .active,
        intimacy: Int = 5,
        trust: Int = 5,
        energyFlow: EnergyFlow = .neutral,
        firstMetDate: Date? = nil,
        endedDate: Date? = nil,
        notes: String = "",
        avatarEmoji: String = "👤",
        growthGoal: String? = nil,
        growthTargetIntimacy: Int = 8,
        growthRate: Double = 0.12,
        nextContactDate: Date? = nil,
        contactCount: Int = 0,
        lastContactDate: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.categoryRaw = category.rawValue
        self.statusRaw = status.rawValue
        self.intimacy = max(1, min(10, intimacy))
        self.trust = max(1, min(10, trust))
        self.energyFlowRaw = energyFlow.rawValue
        self.firstMetDate = firstMetDate
        self.endedDate = endedDate
        self.notes = notes
        self.episodesJSON = "[]"
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isPinned = false
        self.avatarEmoji = avatarEmoji
        self.growthGoal = growthGoal
        self.growthTargetIntimacy = max(1, min(10, growthTargetIntimacy))
        self.growthRate = growthRate
        self.nextContactDate = nextContactDate
        self.contactCount = contactCount
        self.lastContactDate = lastContactDate
    }

    // MARK: Computed

    var category: RelationshipCategory {
        RelationshipCategory(rawValue: categoryRaw) ?? .other
    }

    var status: RelationshipStatus {
        get { RelationshipStatus(rawValue: statusRaw) ?? .active }
        set { statusRaw = newValue.rawValue }
    }

    var energyFlow: EnergyFlow {
        get { EnergyFlow(rawValue: energyFlowRaw) ?? .neutral }
        set { energyFlowRaw = newValue.rawValue }
    }

    var episodes: [RelationshipEpisode] {
        get {
            (try? JSONDecoder().decode([RelationshipEpisode].self, from: Data(episodesJSON.utf8))) ?? []
        }
        set {
            episodesJSON = (try? String(data: JSONEncoder().encode(newValue), encoding: .utf8)) ?? "[]"
        }
    }

    func addEpisode(_ episode: RelationshipEpisode) {
        var list = episodes
        list.append(episode)
        list.sort { $0.date > $1.date }
        episodes = list
        updatedAt = Date()
    }

    var daysSinceMet: Int? {
        guard let first = firstMetDate else { return nil }
        return Calendar.current.dateComponents([.day], from: first, to: Date()).day
    }

    var compositeScore: Double {
        Double(intimacy + trust) / 2.0
    }

    var trendEmoji: String {
        let recent = episodes.prefix(3)
        guard recent.count >= 2 else { return "➡️" }
        let avgRecent = recent.prefix(2).map { $0.mood }.reduce(0, +) / 2
        let avgOld = episodes.dropFirst(2).prefix(2).map { $0.mood }.reduce(0, +) / max(1, min(2, episodes.dropFirst(2).count))
        if avgRecent > avgOld { return "📈" }
        if avgRecent < avgOld { return "📉" }
        return "➡️"
    }

    // MARK: - Growth Plan Logic (指数関数的関係性発展)

    /// 現在の成長フェーズ
    var currentGrowthPhase: RelationshipGrowthPhase {
        if intimacy >= 10 { return .maintenance }
        if intimacy >= 8 { return .invite }
        if intimacy >= 6 { return .deepTalk }
        if intimacy >= 4 { return .casualChat }
        return .greeting
    }

    /// 目標への達成率 (0.0 - 1.0)
    var goalProgress: Double {
        let target = Double(growthTargetIntimacy)
        guard target > 0 else { return 0 }
        return min(1.0, Double(intimacy) / target)
    }

    /// 次回推奨接触間隔（日数）
    /// 指数関数的に間隔を広げる: base * (1 + rate)^contactCount
    var suggestedNextIntervalDays: Int {
        let base = currentGrowthPhase.baseIntervalDays
        let factor = pow(1.0 + growthRate, Double(contactCount))
        return max(1, Int(Double(base) * factor))
    }

    /// 次回接触予定日を計算して更新
    func scheduleNextContact(from date: Date = Date()) {
        let interval = suggestedNextIntervalDays
        nextContactDate = Calendar.current.date(byAdding: .day, value: interval, to: date)
    }

    /// 接触後の成長計算
    /// 親密度を指数関数的に上昇させ、次回接触をスケジュール
    func applyContactGrowth(date: Date = Date(), moodBoost: Int = 0) {
        let oldIntimacy = Double(intimacy)
        let newIntimacy = min(10.0, oldIntimacy * (1.0 + growthRate) + Double(moodBoost) * 0.1)
        intimacy = Int(round(newIntimacy))
        contactCount += 1
        lastContactDate = date
        scheduleNextContact(from: date)
        updatedAt = date
    }

    /// 目標達成までの予想残り接触回数
    var estimatedContactsToGoal: Int {
        guard growthGoal != nil, intimacy < growthTargetIntimacy else { return 0 }
        let current = Double(intimacy)
        let target = Double(growthTargetIntimacy)
        guard current > 0, growthRate > 0 else { return Int.max }
        let needed = log(target / current) / log(1.0 + growthRate)
        return max(0, Int(ceil(needed)))
    }

    /// 目標達成までの予想日数
    var estimatedDaysToGoal: Int {
        let contacts = estimatedContactsToGoal
        guard contacts > 0 else { return 0 }
        var totalDays = 0
        var simulatedCount = contactCount
        for _ in 0..<contacts {
            let base = currentGrowthPhase.baseIntervalDays
            let factor = pow(1.0 + growthRate, Double(simulatedCount))
            totalDays += max(1, Int(Double(base) * factor))
            simulatedCount += 1
        }
        return totalDays
    }

    /// 成長計画の概要テキスト
    var growthSummary: String {
        guard let goal = growthGoal else { return "成長目標未設定" }
        let phase = currentGrowthPhase
        let progress = Int(goalProgress * 100)
        let nextIn = suggestedNextIntervalDays
        return "\(phase.label) | 目標: \(goal) | 進捗: \(progress)% | 次回: \(nextIn)日後"
    }
}
