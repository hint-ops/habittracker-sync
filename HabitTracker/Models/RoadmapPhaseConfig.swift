import Foundation
import SwiftData
import SwiftUI

/// ロードマップ各Phaseの設定とHabit連携を保存
@Model
final class RoadmapPhaseConfig {
    @Attribute(.unique) var phaseID: String
    var phaseName: String
    var weeks: Int
    var startDate: Date
    var colorRawValue: String
    var linkedHabitID: String?  // UUID string of associated Habit
    var isGenerated: Bool
    var excludedDates: [Date] = []
    var customDaysJSON: String = "[]" // overrides if user edits days

    init(phaseID: String, phaseName: String, weeks: Int, startDate: Date, colorRawValue: String) {
        self.phaseID = phaseID
        self.phaseName = phaseName
        self.weeks = weeks
        self.startDate = startDate
        self.colorRawValue = colorRawValue
        self.isGenerated = false
    }

    @Transient
    var color: Color {
        switch colorRawValue {
        case "gray": return .gray
        case "green": return .green
        case "mint": return .mint
        case "blue": return .blue
        case "indigo": return .indigo
        case "pink": return .pink
        default: return .gray
        }
    }

    var endDate: Date {
        Calendar.current.date(byAdding: .weekOfYear, value: weeks, to: startDate) ?? startDate
    }

    /// Compute specific dates for this phase based on static week definitions
    func computeSpecificDates(using staticWeeks: [RoadmapWeek]) -> [Date] {
        var dates: [Date] = []
        let cal = Calendar.current
        for weekOffset in 0..<weeks {
            guard let weekStart = cal.date(byAdding: .weekOfYear, value: weekOffset, to: startDate) else { continue }
            let sourceWeek = staticWeeks[min(weekOffset, staticWeeks.count - 1)]
            for day in sourceWeek.days {
                let weekdayMap: [String: Int] = ["日": 1, "月": 2, "火": 3, "水": 4, "木": 5, "金": 6, "土": 7]
                guard let wd = weekdayMap[day.weekday] else { continue }
                var comps = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: weekStart)
                comps.weekday = wd
                if let d = cal.date(from: comps) {
                    dates.append(cal.startOfDay(for: d))
                }
            }
        }
        // exclude custom excluded dates
        return dates.filter { d in
            !excludedDates.contains { cal.isDate($0, inSameDayAs: d) }
        }
    }

    /// Build phase start dates from a base date and preceding configs
    static func computeStartDates(baseDate: Date, configs: [RoadmapPhaseConfig]) -> [String: Date] {
        var result: [String: Date] = [:]
        var cursor = baseDate
        let sorted = configs.sorted { a, b in
            let order = ["phase0", "phaseA", "phaseB", "phaseC", "phaseD", "phaseE"]
            return (order.firstIndex(of: a.phaseID) ?? 99) < (order.firstIndex(of: b.phaseID) ?? 99)
        }
        for config in sorted {
            result[config.phaseID] = cursor
            cursor = Calendar.current.date(byAdding: .weekOfYear, value: config.weeks, to: cursor) ?? cursor
        }
        return result
    }
}

// MARK: - Default configs

extension RoadmapPhaseConfig {
    static func defaultConfigs(baseDate: Date = Date()) -> [RoadmapPhaseConfig] {
        let defs: [(String, String, Int, String)] = [
            ("phase0", "Phase 0：スタート判定", 0, "gray"),
            ("phaseA", "Phase A：基礎心肺", 4, "green"),
            ("phaseB", "Phase B：距離延長", 6, "mint"),
            ("phaseC", "Phase C：乳酸閾値", 6, "blue"),
            ("phaseD", "Phase D：10km獲得", 6, "indigo"),
            ("phaseE", "Phase E：8800m特化", 6, "pink"),
        ]
        var configs: [RoadmapPhaseConfig] = []
        var cursor = baseDate
        for (id, name, weeks, color) in defs {
            let cfg = RoadmapPhaseConfig(phaseID: id, phaseName: name, weeks: weeks, startDate: cursor, colorRawValue: color)
            configs.append(cfg)
            cursor = Calendar.current.date(byAdding: .weekOfYear, value: weeks, to: cursor) ?? cursor
        }
        return configs
    }
}

// MARK: - HST Tree Node

struct HSTTreeNode: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String?
    let detail: String
    let icon: String
    let color: Color
    let phase: HSTPhase
    var children: [HSTTreeNode]
    var isExpanded: Bool = false
    var isCompleted: Bool = false
    var isActive: Bool = false
}

enum HSTPhase: String, CaseIterable {
    case current = "現在"
    case step1 = "STEP 1"
    case step2 = "STEP 2"
    case step3 = "STEP 3"
    case gap = "ギャップ"
    case program = "Program"
    case md = "MD課程"
    case phd = "PhD課程"
    case pce = "臨床研修"
    case career = "キャリア"
    var color: Color {
        switch self {
        case .current: return .gray
        case .step1: return .teal
        case .step2: return .green
        case .step3: return .blue
        case .gap: return .indigo
        case .program: return .purple
        case .md: return .pink
        case .phd: return .orange
        case .pce: return .red
        case .career: return .yellow
        }
    }
}

extension HSTTreeNode {
    static func buildTree() -> HSTTreeNode {
        return HSTTreeNode(
            title: "HST MD-PhD 進学プラン",
            subtitle: "最終目標：MIT-Harvard HST MD-PhD",
            detail: "慶應 → 東大理一 → HST MD-PhD → 医師科学者",
            icon: "graduationcap.circle.fill", color: .purple, phase: .program,
            children: [
                HSTTreeNode(title: "現在：慶應在籍", subtitle: nil,
                            detail: "次は東大理一合格を目指す",
                            icon: "person.fill", color: .gray, phase: .current,
                            children: [
                    HSTTreeNode(title: "受験準備", subtitle: nil,
                                detail: "編入試験・学士入学試験対策",
                                icon: "book.fill", color: .gray, phase: .current,
                                children: [])
                ]),
                HSTTreeNode(title: "STEP 1：東大理一合格", subtitle: "理系基礎+HST足がかり",
                            detail: "東大理学部第一類合格が必須。HSTは学部後のprofessional school",
                            icon: "checkmark.seal.fill", color: .teal, phase: .step1,
                            children: [
                    HSTTreeNode(title: "Pre-med科目", subtitle: "生物・化学・物理・数学",
                                detail: "微積分・線形代数。HST核心要件は定量スキル",
                                icon: "function", color: .teal, phase: .step1, children: []),
                    HSTTreeNode(title: "東大ラボ参加", subtitle: "人間拡張・医療工学",
                                detail: "利根川進博士系譜への接続を意識",
                                icon: "microscope", color: .teal, phase: .step1, children: [])
                ]),
                HSTTreeNode(title: "STEP 2：東大理一 1〜2年次", subtitle: "基礎固め+MCAT対策",
                            detail: "学部中にpre-med科目確実履修。HST合格者46%が文系背景",
                            icon: "studentdesk", color: .green, phase: .step2,
                            children: [
                    HSTTreeNode(title: "MCAT対策開始", subtitle: "問題集・模試",
                                detail: "TOEFL iBT100+前提。科学的思考を英語で行う力が問われる",
                                icon: "doc.text.fill", color: .green, phase: .step2, children: []),
                    HSTTreeNode(title: "英語力強化", subtitle: "論文・TEDシャドーイング",
                                detail: "英語論文抄録を読む習慣をつける",
                                icon: "globe", color: .green, phase: .step2, children: []),
                    HSTTreeNode(title: "moxピッチ作成", subtitle: "英語エレベーターピッチ",
                                detail: "Personal Statement・Secondary Essaysの素材を蓄積",
                                icon: "lightbulb.fill", color: .green, phase: .step2, children: []),
                    HSTTreeNode(title: "多様性活動", subtitle: "サッカー・バスケ・ピアノ",
                                detail: "身体リテラシーと芸術性を育成。HSTは多様性を重視",
                                icon: "figure.run", color: .green, phase: .step2, children: [])
                ]),
                HSTTreeNode(title: "STEP 3：東大理一 3〜4年次", subtitle: "MCAT+AMCAS申請",
                            detail: "合格率約0.2%（7,000名中15名）。留学生9%",
                            icon: "paperplane.fill", color: .blue, phase: .step3,
                            children: [
                    HSTTreeNode(title: "MCAT本試験", subtitle: "3年次春〜夏",
                                detail: "GPA3.9+とセットで重要。CARSセクションが特に難関",
                                icon: "pencil.and.ruler.fill", color: .blue, phase: .step3, children: []),
                    HSTTreeNode(title: "AMCAS申請", subtitle: "4年次初夏",
                                detail: "1校$175、追加校$42。Need-blind Admission",
                                icon: "doc.badge.arrow.up.fill", color: .blue, phase: .step3, children: []),
                    HSTTreeNode(title: "推薦状3〜4通", subtitle: "研究指導教官・学部教授",
                                detail: "強力な推薦状が合格の鍵",
                                icon: "envelope.fill", color: .blue, phase: .step3, children: []),
                    HSTTreeNode(title: "実績積み上げ", subtitle: "国際学会・論文・プロトタイプ",
                                detail: "人間拡張関連の論文投稿・プロトタイプ作成・国際学会発表",
                                icon: "trophy.fill", color: .blue, phase: .step3, children: []),
                    HSTTreeNode(title: "二次申請+インタビュー", subtitle: "MMI形式",
                                detail: "合格者の約半数がインタビューを受ける",
                                icon: "person.wave.2.fill", color: .blue, phase: .step3, children: [])
                ]),
                HSTTreeNode(title: "STEP 4：ギャップイヤー（任意）", subtitle: "研究継続・臨床経験",
                            detail: "東大or企業研究職・病院ボランティア・MCAT再受験",
                            icon: "arrow.right.circle.fill", color: .indigo, phase: .gap,
                            children: []),
                HSTTreeNode(title: "STEP 5：HST入学 → MD-PhD", subtitle: "7〜8年間",
                            detail: "NIH MSTPで給与+学費全免除。臨床+研究両立",
                            icon: "building.columns.fill", color: .purple, phase: .program,
                            children: [
                    HSTTreeNode(title: "Year 1-2：MD Preclerkship", subtitle: "基礎医学+研究開始",
                                detail: "ITP/Essentials必修。MIT/Harvardラボで研究開始。USMLE Step1",
                                icon: "brain.head.profile", color: .pink, phase: .md,
                                children: []),
                    HSTTreeNode(title: "Year 3-5：PhD課程", subtitle: "MIT/Harvardラボ研究",
                                detail: "BCI・神経義手・エクソスケルトン・認知拡張等。3〜4年でPhD取得",
                                icon: "cpu.fill", color: .orange, phase: .phd,
                                children: []),
                    HSTTreeNode(title: "Year 6-8：PCE・Post-PCE", subtitle: "12ヶ月臨床研修",
                                detail: "内科・外科・神経科・産婦人科・小児科・プライマリケア・精神科・放射線科",
                                icon: "stethoscope", color: .red, phase: .pce,
                                children: [
                        HSTTreeNode(title: "USMLE Step 2 CK", subtitle: "3〜4年次",
                                    detail: "臨床医学の知識。Step1と合わせて米国医師資格の核心",
                                    icon: "checkmark.circle.fill", color: .red, phase: .pce, children: []),
                        HSTTreeNode(title: "MD学位取得", subtitle: "Year 8",
                                    detail: "臨床選修完了後MD学位 → Residencyへ",
                                    icon: "graduationcap.fill", color: .red, phase: .pce, children: [])
                    ])
                ]),
                HSTTreeNode(title: "STEP 6：卒業後キャリア", subtitle: "3つのルート",
                            detail: "米国医師 / 日本医師 / 研究者・開発者",
                            icon: "arrow.branch", color: .yellow, phase: .career,
                            children: [
                    HSTTreeNode(title: "ルートA：米国で医師", subtitle: "Residency+Fellowship",
                                detail: "USMLE Step3 → Residency(3〜7年) → Fellowship(任意) → 米国医師",
                                icon: "cross.case.fill", color: .yellow, phase: .career, children: []),
                    HSTTreeNode(title: "ルートB：日本で医師", subtitle: "国家試験+研修",
                                detail: "日本の医師国家試験受験資格認定 → 臨床研修(2年) → 日本医師免許",
                                icon: "heart.fill", color: .yellow, phase: .career, children: []),
                    HSTTreeNode(title: "ルートC：研究者・開発者", subtitle: "医師科学者",
                                detail: "大学病院・ベンチャー・製薬会社で医療技術開発",
                                icon: "flask.fill", color: .yellow, phase: .career, children: [])
                ])
            ]
        )
    }
}
