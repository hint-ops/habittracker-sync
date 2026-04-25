import Foundation
import SwiftData
import SwiftUI

// MARK: - Phase

enum LifeTreePhase: String, Codable, CaseIterable, Identifiable {
    case awareness = "自己認識"
    case deconstruction = "分解・受容"
    case reconstruction = "再構築"
    case representation = "再提示・統合"
    case global = "世界接続"
    case destination = "目的地"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .awareness: return .indigo
        case .deconstruction: return .teal
        case .reconstruction: return .green
        case .representation: return .orange
        case .global: return .blue
        case .destination: return .purple
        }
    }

    var icon: String {
        switch self {
        case .awareness: return "eye.fill"
        case .deconstruction: return "scissors"
        case .reconstruction: return "wand.and.stars"
        case .representation: return "figure.walk.motion"
        case .global: return "globe"
        case .destination: return "flag.checkered"
        }
    }

    var shortLabel: String {
        switch self {
        case .awareness: return "Phase 0"
        case .deconstruction: return "Phase 1"
        case .reconstruction: return "Phase 2"
        case .representation: return "Phase 3"
        case .global: return "Phase 4"
        case .destination: return "Phase 5"
        }
    }
}

// MARK: - Status

enum LifeTreeStatus: String, Codable, CaseIterable {
    case locked = "locked"
    case unlocked = "unlocked"
    case active = "active"
    case completed = "completed"

    var label: String {
        switch self {
        case .locked: return "未解放"
        case .unlocked: return "待機中"
        case .active: return "進行中"
        case .completed: return "達成"
        }
    }

    var color: Color {
        switch self {
        case .locked: return .gray
        case .unlocked: return .secondary
        case .active: return .yellow
        case .completed: return .green
        }
    }
}

// MARK: - Practice Entry

struct LifeTreeEntry: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var date: Date
    var note: String
    var insight: String
    var mood: Int // 1-5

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
final class LifeTreeNodeModel {
    @Attribute(.unique) var nodeID: String
    var title: String
    var subtitle: String
    var detail: String
    var phaseRaw: String
    var depth: Int
    var prerequisiteIDsJSON: String
    var statusRaw: String
    var colorRaw: String
    var iconName: String
    var posX: Double
    var posY: Double
    var xp: Int
    var entriesJSON: String
    var userNotes: String
    var pinned: Bool
    var lastActiveAt: Date?

    init(
        nodeID: String,
        title: String,
        subtitle: String = "",
        detail: String = "",
        phase: LifeTreePhase,
        depth: Int = 0,
        prerequisites: [String] = [],
        status: LifeTreeStatus = .locked,
        colorRaw: String = "indigo",
        iconName: String = "circle.fill",
        posX: Double = 0,
        posY: Double = 0,
        xp: Int = 0
    ) {
        self.nodeID = nodeID
        self.title = title
        self.subtitle = subtitle
        self.detail = detail
        self.phaseRaw = phase.rawValue
        self.depth = depth
        self.prerequisiteIDsJSON = (try? String(data: JSONEncoder().encode(prerequisites), encoding: .utf8)) ?? "[]"
        self.statusRaw = status.rawValue
        self.colorRaw = colorRaw
        self.iconName = iconName
        self.posX = posX
        self.posY = posY
        self.xp = xp
        self.entriesJSON = "[]"
        self.userNotes = ""
        self.pinned = false
        self.lastActiveAt = nil
    }

    // MARK: Computed

    var phase: LifeTreePhase {
        LifeTreePhase(rawValue: phaseRaw) ?? .awareness
    }

    var status: LifeTreeStatus {
        get { LifeTreeStatus(rawValue: statusRaw) ?? .locked }
        set { statusRaw = newValue.rawValue }
    }

    var color: Color {
        switch colorRaw {
        case "indigo": return .indigo
        case "teal": return .teal
        case "green": return .green
        case "orange": return .orange
        case "blue": return .blue
        case "purple": return .purple
        case "pink": return .pink
        case "red": return .red
        case "yellow": return .yellow
        default: return phase.color
        }
    }

    var prerequisiteIDs: [String] {
        (try? JSONDecoder().decode([String].self, from: Data(prerequisiteIDsJSON.utf8))) ?? []
    }

    var entries: [LifeTreeEntry] {
        get {
            (try? JSONDecoder().decode([LifeTreeEntry].self, from: Data(entriesJSON.utf8))) ?? []
        }
        set {
            entriesJSON = (try? String(data: JSONEncoder().encode(newValue), encoding: .utf8)) ?? "[]"
        }
    }

    var progressToComplete: Double {
        let target = 100
        return min(1.0, Double(xp) / Double(target))
    }

    func addEntry(_ entry: LifeTreeEntry) {
        var list = entries
        list.append(entry)
        list.sort { $0.date > $1.date }
        entries = list
        xp += max(1, entry.mood * 5)
        lastActiveAt = entry.date
    }

    var streakDays: Int {
        let list = entries.sorted { $0.date > $1.date }
        guard !list.isEmpty else { return 0 }
        let cal = Calendar.current
        var streak = 0
        var cursor = cal.startOfDay(for: Date())
        let uniqueDays = Set(list.map { cal.startOfDay(for: $0.date) })
        while uniqueDays.contains(cursor) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return streak
    }
}

// MARK: - Default Catalog

extension LifeTreeNodeModel {
    /// Phase 0 — 自己の広がり
    static let phase0Nodes: [(String, String, String, String, Int, [String])] = [
        ("sa.observer", "観察者としての自分", "メタ認知の基盤", "自分の思考・感情・行動を「外から」見る。メタ認知の基盤", 0, []),
        ("sa.naming", "感情・欲求の命名", "「なぜ」ではなく「何が」", "漠然としたものに言葉を与える。「なぜ」ではなく「何が」", 1, ["sa.observer"]),
        ("sa.pattern", "パターン認識", "繰り返される型を見抜く", "繰り返される反応・選択・人間関係の型を見抜く", 2, ["sa.naming"]),
        ("sa.edge", "自分の縁に触れる", "恐怖・羞恥・嫉妬・悲しみ", "恐怖・羞恥・嫉妬・悲しみの端に自ら赴く。そこに拡張領域あり", 3, ["sa.pattern"]),
        ("sa.expansion", "自己の広がり", "固定された自我が溶解", "縁を越えるたびに「自分」の領域が増える。固定された自我が溶解", 4, ["sa.edge"]),
    ]

    /// Phase 1 — 分解・受容
    static let phase1Nodes: [(String, String, String, String, Int, [String])] = [
        ("sd.bias", "自分の偏見に気づく", "先入観・カテゴライズ", "人・物事・自分に対する先入観・カテゴライズを観察する。偏見が恐怖と距離を生む", 0, ["sa.expansion"]),
        ("sd.detach", "既存ラベルの剥がし", "職業・役割・過去から", "職業・役割・過去の成功・失敗からの自己定義を外す", 1, ["sd.bias"]),
        ("sd.empty", "空白の自分に座る", "何者でもない状態", "何者でもない状態の無気力・不安を受容。埋めようとしない", 2, ["sd.detach"]),
        ("sd.pain", "痛みの処理", "喪失・後悔・未消化", "喪失・後悔・未消化の感情を触れずに溜めない。消化または手放し", 3, ["sd.empty"]),
        ("sd.select", "保持するものの選択", "コア・バリュー・好み", "すべて捨てるわけではない。コア・バリュー・本当の好みを選別", 4, ["sd.pain"]),
        ("sd.acceptance", "受容完了", "過去・現在・未来", "過去の自分・現在の不完全さ・未来の不確実性をすべて受け入れる", 5, ["sd.select"]),
    ]

    /// Phase 2 — 再構築
    static let phase2Nodes: [(String, String, String, String, Int, [String])] = [
        ("sr.core", "コアの再定義", "動かせないもの", "分解後に残る「動かせないもの」を言語化。新しい土台", 0, ["sd.acceptance"]),
        ("sr.assemble", "選択的組み立て", "スキル・価値観・習慣", "世界から必要なスキル・価値観・習慣を意図的に採用", 1, ["sr.core"]),
        ("sr.hybrid", "ハイブリッド自己", "矛盾を許容", "新しい要素と古い要素の混在を設計的に行う。矛盾を許容", 2, ["sr.assemble"]),
        ("sr.legacy", "レガシーの継承", "過去を遺産として", "過去の経験・人間関係・教訓を「遺産」として統合。否定しない", 3, ["sr.hybrid"]),
        ("sr.newSkeleton", "新しい骨格", "外圧に対して自立", "再構築された自己が、外圧に対して自立して立ち続ける構造", 4, ["sr.legacy"]),
    ]

    /// Phase 3 — 再提示・統合
    static let phase3Nodes: [(String, String, String, String, Int, [String])] = [
        ("rep.rebirth", "生まれ変わり", "宣言ではなく行動", "新しい自己としての「最初の一歩」。宣言ではなく行動", 0, ["sr.newSkeleton"]),
        ("rep.redo", "やりなおし", "新しい骨格で再挑戦", "過去に失敗したこと・諦めたことを新しい骨格で再挑戦", 1, ["rep.rebirth"]),
        ("rep.continuation", "継続の保持", "物語の連続性", "レガシーがあるから「全く別人」ではない。物語の連続性を維持", 2, ["rep.redo"]),
        ("rep.authentic", "真正性の確保", "本当に自分のもの", "「見せかけの新しい自分」ではなく、本当に自分のものとして統合", 3, ["rep.continuation"]),
        ("rep.integration", "自己統合", "旧・新・理想の共存", "旧自己・新自己・理想の自己が、対話しながら共存する状態", 4, ["rep.authentic"]),
    ]

    /// Phase 4 — 世界接続
    static let phase4Nodes: [(String, String, String, String, Int, [String])] = [
        ("gi.worldStd", "世界標準の獲得", "グローバルスキル", "グローバルで通用するスキル・言語・価値観・フレームを身につける", 0, ["rep.integration"]),
        ("gi.ethnic", "Ethnic Identity", "文化的ルーツ", "世界標準と並行して、自分の文化的ルーツ・言語・美学を維持", 1, ["gi.worldStd"]),
        ("gi.unbias", "偏見の手放し", "人を個として", "人をカテゴリ・役割・先入観で見ず、個として受ける。偏見が恐怖を生む", 2, ["gi.ethnic"]),
        ("gi.dual", "二重レンズ", "両方の眼で見る", "同じ現象を「世界基準」と「自分のエスニック眼」の両方で見る", 3, ["gi.unbias"]),
        ("gi.japan", "日本を利用する", "戦略的活用", "日本の強み（技術・文化・人的ネットワーク）を戦略的に活用", 4, ["gi.dual"]),
        ("gi.world", "世界を利用する", "等距離で活用", "日本以外のリソース・市場・コミュニティを等距離で活用", 5, ["gi.japan"]),
        ("gi.glocal", "グローカル存在", "どこでも自分", "どこにいても「自分の場所」を作れる。場所に依存しない自己", 6, ["gi.world"]),
    ]

    /// Phase 5 — mox Destination
    static let phase5Nodes: [(String, String, String, String, Int, [String])] = [
        ("mox.define", "mox の定義", "目的地を選択", "医学部編入という具体的な目的地を選択。国内編入 / 海外 / 一般再受験", 0, ["gi.glocal"]),
        ("mox.camouflage", "カモフラージュ戦略", "周囲に伏せる", "「研究室配属のため」という表層理由でGPA・英語・生命科学の準備を隠す", 1, ["mox.define"]),
        ("mox.academic", "学術基盤構築", "トップGPA・TOEFL", "大学レベルの物理・化学・数学でトップGPA。TOEFL iBT 100点超え", 2, ["mox.camouflage"]),
        ("mox.network", "推薦ネットワーク獲得", "教授・サークル", "教授に「医療工学で活かしたい」と打ち明け、推薦書を獲得", 3, ["mox.academic"]),
        ("mox.apply", "出願・決戦", "ストーリーを提示", "志望理由書・面接で「理工学×医学」ストーリーを提示。試験を受験する", 4, ["mox.network"]),
        ("mox.arrive", "mox 到達", "次の Phase 0 へ", "医学部編入合格。新しい骨格が現実になる。到達は次の入り口", 5, ["mox.apply"]),
    ]

    static func seedCatalogIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<LifeTreeNodeModel>()
        let existing = (try? context.fetch(descriptor)) ?? []
        guard existing.isEmpty else { return }

        let allNodes: [(LifeTreePhase, [(String, String, String, String, Int, [String])])] = [
            (.awareness, phase0Nodes),
            (.deconstruction, phase1Nodes),
            (.reconstruction, phase2Nodes),
            (.representation, phase3Nodes),
            (.global, phase4Nodes),
            (.destination, phase5Nodes),
        ]

        for (phase, nodes) in allNodes {
            for (id, title, subtitle, detail, depth, prereqs) in nodes {
                let node = LifeTreeNodeModel(
                    nodeID: id,
                    title: title,
                    subtitle: subtitle,
                    detail: detail,
                    phase: phase,
                    depth: depth,
                    prerequisites: prereqs,
                    status: id.hasSuffix("observer") || id.hasSuffix("define") ? .unlocked : .locked,
                    colorRaw: phase == .awareness ? "indigo" :
                             phase == .deconstruction ? "teal" :
                             phase == .reconstruction ? "green" :
                             phase == .representation ? "orange" :
                             phase == .global ? "blue" : "purple",
                    iconName: phase.icon,
                    posX: Double(depth),
                    posY: Double(LifeTreePhase.allCases.firstIndex(of: phase) ?? 0)
                )
                context.insert(node)
            }
        }
        try? context.save()
    }
}
