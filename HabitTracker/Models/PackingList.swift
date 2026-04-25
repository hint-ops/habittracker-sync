import Foundation
import SwiftData
import SwiftUI

// MARK: - Packing List Model

@Model
final class PackingList {
    var id: UUID
    var title: String
    var emoji: String
    var templateTypeRawValue: String
    var createdAt: Date
    var eventDate: Date?
    var isArchived: Bool
    
    @Relationship(deleteRule: .cascade, inverse: \PackingItem.packingList)
    var items: [PackingItem] = []
    
    @Transient
    var templateType: PackingListTemplate {
        get { PackingListTemplate(rawValue: templateTypeRawValue) ?? .custom }
        set { templateTypeRawValue = newValue.rawValue }
    }
    
    init(
        id: UUID = UUID(),
        title: String,
        emoji: String = "🎒",
        templateTypeRawValue: String = PackingListTemplate.custom.rawValue,
        eventDate: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.emoji = emoji
        self.templateTypeRawValue = templateTypeRawValue
        self.eventDate = eventDate
        self.createdAt = Date()
        self.isArchived = false
    }
    
    var totalCount: Int { items.count }
    var checkedCount: Int { items.filter { $0.isChecked }.count }
    var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(checkedCount) / Double(totalCount)
    }
    var isComplete: Bool { totalCount > 0 && checkedCount == totalCount }
}

@Model
final class PackingItem {
    var id: UUID
    var name: String
    var isChecked: Bool
    var categoryRawValue: String
    var sortOrder: Int
    var packingList: PackingList?
    
    @Transient
    var category: PackingItemCategory {
        get { PackingItemCategory(rawValue: categoryRawValue) ?? .other }
        set { categoryRawValue = newValue.rawValue }
    }
    
    init(
        id: UUID = UUID(),
        name: String,
        isChecked: Bool = false,
        categoryRawValue: String = PackingItemCategory.other.rawValue,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.isChecked = isChecked
        self.categoryRawValue = categoryRawValue
        self.sortOrder = sortOrder
    }
}

// MARK: - Packing Item Category

enum PackingItemCategory: String, Codable, CaseIterable {
    case essentials = "essentials"
    case clothing = "clothing"
    case electronics = "electronics"
    case toiletries = "toiletries"
    case documents = "documents"
    case food = "food"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .essentials: return "必需品"
        case .clothing: return "衣類"
        case .electronics: return "電子機器"
        case .toiletries: return "日用品"
        case .documents: return "書類"
        case .food: return "食べ物"
        case .other: return "その他"
        }
    }
    
    var emoji: String {
        switch self {
        case .essentials: return "⭐"
        case .clothing: return "👕"
        case .electronics: return "🔌"
        case .toiletries: return "🧴"
        case .documents: return "📄"
        case .food: return "🍙"
        case .other: return "📦"
        }
    }
    
    var color: Color {
        switch self {
        case .essentials: return .orange
        case .clothing: return .purple
        case .electronics: return .blue
        case .toiletries: return .mint
        case .documents: return .brown
        case .food: return .green
        case .other: return .gray
        }
    }
}

// MARK: - Packing List Templates

enum PackingListTemplate: String, Codable, CaseIterable, Identifiable {
    case travel = "travel"
    case business = "business"
    case gym = "gym"
    case camping = "camping"
    case dayTrip = "dayTrip"
    case school = "school"
    case hospital = "hospital"
    case custom = "custom"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .travel: return "旅行"
        case .business: return "出張"
        case .gym: return "ジム"
        case .camping: return "キャンプ"
        case .dayTrip: return "お出かけ"
        case .school: return "学校"
        case .hospital: return "病院"
        case .custom: return "カスタム"
        }
    }
    
    var emoji: String {
        switch self {
        case .travel: return "✈️"
        case .business: return "💼"
        case .gym: return "💪"
        case .camping: return "⛺"
        case .dayTrip: return "🚗"
        case .school: return "📚"
        case .hospital: return "🏥"
        case .custom: return "📝"
        }
    }
    
    var color: Color {
        switch self {
        case .travel: return .blue
        case .business: return .indigo
        case .gym: return .orange
        case .camping: return .green
        case .dayTrip: return .pink
        case .school: return .purple
        case .hospital: return .red
        case .custom: return .gray
        }
    }
    
    var defaultItems: [(name: String, category: PackingItemCategory)] {
        switch self {
        case .travel:
            return [
                ("パスポート / 身分証明書", .documents),
                ("航空券 / チケット", .documents),
                ("財布 / 現金 / カード", .essentials),
                ("スマホ / 充電器", .electronics),
                ("モバイルバッテリー", .electronics),
                ("変換プラグ", .electronics),
                ("着替え（下着含む）", .clothing),
                ("パジャマ", .clothing),
                ("歯ブラシ / 歯磨き粉", .toiletries),
                ("シャンプー / ボディソープ", .toiletries),
                ("日焼け止め", .toiletries),
                ("常備薬", .essentials),
                ("タオル", .toiletries),
                ("お菓子 / 飲み物", .food),
                ("ガイドブック / 地図", .other),
                ("折りたたみ傘", .essentials),
            ]
        case .business:
            return [
                ("名刺", .documents),
                ("ノートPC / タブレット", .electronics),
                ("PC充電器", .electronics),
                ("スマホ / 充電器", .electronics),
                ("プレゼン資料", .documents),
                ("ノート / 筆記用具", .documents),
                ("スーツ / ビジネス服", .clothing),
                ("革靴", .clothing),
                ("財布 / 現金", .essentials),
                ("モバイルバッテリー", .electronics),
                ("交通ICカード", .essentials),
                ("名札 / IDカード", .documents),
            ]
        case .gym:
            return [
                ("運動着", .clothing),
                ("シューズ", .clothing),
                ("タオル", .toiletries),
                ("水筒", .food),
                ("プロテイン", .food),
                ("イヤホン", .electronics),
                ("着替え", .clothing),
                ("会員カード", .documents),
                ("ロッカー用小銭", .essentials),
                ("汗拭きシート", .toiletries),
            ]
        case .camping:
            return [
                ("テント", .essentials),
                ("寝袋", .essentials),
                ("マット", .essentials),
                ("ランタン / 懐中電灯", .electronics),
                ("火起こし道具", .essentials),
                ("調理器具", .food),
                ("食材", .food),
                ("クーラーボックス", .food),
                ("虫よけスプレー", .toiletries),
                ("日焼け止め", .toiletries),
                ("着替え", .clothing),
                ("レインコート", .clothing),
                ("ゴミ袋", .other),
                ("救急セット", .essentials),
                ("モバイルバッテリー", .electronics),
            ]
        case .dayTrip:
            return [
                ("財布", .essentials),
                ("スマホ / 充電器", .electronics),
                ("交通ICカード", .essentials),
                ("モバイルバッテリー", .electronics),
                ("折りたたみ傘", .essentials),
                ("エコバッグ", .essentials),
                ("ハンカチ / ティッシュ", .toiletries),
                ("日焼け止め", .toiletries),
                ("飲み物 / おやつ", .food),
                ("カメラ", .electronics),
            ]
        case .school:
            return [
                ("教科書 / ノート", .documents),
                ("筆記用具", .documents),
                ("パソコン / タブレット", .electronics),
                ("充電器", .electronics),
                ("お弁当", .food),
                ("水筒", .food),
                ("ハンカチ / ティッシュ", .toiletries),
                ("学生証", .documents),
                ("定期券 / ICカード", .essentials),
                ("体操着（体育の日）", .clothing),
            ]
        case .hospital:
            return [
                ("保険証", .documents),
                ("診察券", .documents),
                ("お薬手帳", .documents),
                ("紹介状", .documents),
                ("現金", .essentials),
                ("スマホ / 充電器", .electronics),
                ("マスク", .essentials),
                ("本 / 暇つぶし", .other),
                ("飲み物", .food),
                ("メモ帳 / ペン", .documents),
            ]
        case .custom:
            return []
        }
    }
}
