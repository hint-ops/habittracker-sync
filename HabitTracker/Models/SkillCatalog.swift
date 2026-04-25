import Foundation
import SwiftData

/// 神経スキルの初期カタログ。アプリ初回起動時にシードされる。
/// ツリー構造は (x, y) 座標で表現され、(x) がカテゴリ列、(y) が難易度段を示す。
struct SkillCatalogSeed {
    let id: String
    let name: String
    let subtitle: String
    let detail: String
    let category: SkillCategory
    let iconName: String
    let prerequisites: [String]
    let posX: Double  // 0-6 程度
    let posY: Double  // 0-4 程度（深さ）
}

enum SkillCatalog {
    static let all: [SkillCatalogSeed] = [
        // MARK: - 足首・足底 (column 0)
        .init(id: "foot.arch", name: "足底アーチ制御",
              subtitle: "内側縦アーチを意識的に保つ",
              detail: "母趾球・小趾球・踵の三点で地面を捉え、土踏まずを潰さずにアーチを保つ神経回路。扁平化を防ぎ、着地の衝撃吸収と前方推進力を両立させる基礎スキル。",
              category: .footAnkle, iconName: "shoeprints.fill",
              prerequisites: [], posX: 0, posY: 0),

        .init(id: "foot.ballLoad", name: "母趾球加重",
              subtitle: "親指側に重心を乗せる",
              detail: "着地後の蹴り出しで母趾球（親指の付け根）に体重を集める。ここがしっかり機能すると、膝・股関節の内旋外旋が連動し、真っ直ぐ前に進める。",
              category: .footAnkle, iconName: "figure.walk",
              prerequisites: ["foot.arch"], posX: 0, posY: 1),

        .init(id: "ankle.dorsiflex", name: "足首背屈維持",
              subtitle: "つま先を上に保つ",
              detail: "スイング期（空中）で足首が下に落ちない。背屈を保つことで着地時の衝撃吸収時間が短くなり、反発を得やすい。",
              category: .footAnkle, iconName: "arrow.up.forward",
              prerequisites: ["foot.arch"], posX: 0, posY: 2),

        .init(id: "ankle.elastic", name: "足首弾性反発",
              subtitle: "アキレス腱の弾み",
              detail: "接地→離地までを 0.2秒以内で完了。アキレス腱をバネとして使い、筋力ではなく腱の弾性で前進する省エネ走法の核。",
              category: .footAnkle, iconName: "bolt.fill",
              prerequisites: ["foot.ballLoad", "ankle.dorsiflex"], posX: 0, posY: 3),

        // MARK: - 股関節 (column 1)
        .init(id: "hip.neutral", name: "骨盤中立位",
              subtitle: "前傾・後傾のない位置",
              detail: "立位・走行中に骨盤が前に倒れ過ぎず（反り腰）、後ろに倒れ過ぎず（骨盤後傾）を保つ。腹圧と殿筋のバランスで成り立つ。",
              category: .hip, iconName: "rectangle.center.inset.filled",
              prerequisites: [], posX: 1, posY: 0),

        .init(id: "hip.glute", name: "殿筋主導伸展",
              subtitle: "お尻で地面を押す",
              detail: "股関節伸展を大腿四頭筋ではなく大殿筋で行う。膝の過負荷を減らし、推進力を骨盤から生み出す。",
              category: .hip, iconName: "figure.walk",
              prerequisites: ["hip.neutral"], posX: 1, posY: 1),

        .init(id: "hip.internalRotation", name: "股関節内旋切替",
              subtitle: "内旋→外旋のキレ",
              detail: "着地足の股関節が瞬時に内旋し、離地時に外旋する切り替え。サッカーの切り返し、バスケのクロスオーバー、ランの蹴り出しの基盤。",
              category: .hip, iconName: "arrow.triangle.2.circlepath",
              prerequisites: ["hip.glute"], posX: 1, posY: 2),

        .init(id: "hip.psoasKick", name: "腸腰筋キック",
              subtitle: "膝を前に運ぶ力",
              detail: "腸腰筋（骨盤→大腿骨）で膝を胸に引き上げる。大腿四頭筋に頼らず股関節屈曲を生む動作。スプリント・階段登りで決定的。",
              category: .hip, iconName: "arrow.up.circle.fill",
              prerequisites: ["hip.internalRotation"], posX: 1, posY: 3),

        .init(id: "hip.adductor", name: "内転筋安定",
              subtitle: "太もも内側の締め",
              detail: "内転筋を引き締めて脚のブレを防ぐ。着地時の膝内側崩れ（knee-in）を防止し、怪我リスクを大幅に下げる。",
              category: .hip, iconName: "lines.measurement.horizontal",
              prerequisites: ["hip.neutral"], posX: 1, posY: 4),

        // MARK: - 体幹・脊柱 (column 2)
        .init(id: "core.iap", name: "腹腔内圧 (IAP)",
              subtitle: "お腹を膨らませ続ける",
              detail: "横隔膜・骨盤底・腹横筋・多裂筋で作る風船状の圧。体幹が崩れず、四肢の力を効率的に伝える土台となる。",
              category: .core, iconName: "circle.hexagongrid.fill",
              prerequisites: [], posX: 2, posY: 0),

        .init(id: "core.drawIn", name: "ドローイン維持",
              subtitle: "下腹部の軽い引き込み",
              detail: "腹横筋を薄く固める感覚。IAPと併用することで腰椎を保護しつつ骨盤を安定させる。",
              category: .core, iconName: "circle.dotted",
              prerequisites: ["core.iap"], posX: 2, posY: 1),

        .init(id: "core.thoracicRotation", name: "胸椎回旋独立",
              subtitle: "肋骨エリアだけを捻る",
              detail: "腰椎を回旋させず胸椎（T1-T12）だけで回旋する。腕振りの反作用を下半身に伝達するハブとなる。テニスサーブ・投球・スキーに必須。",
              category: .core, iconName: "arrow.2.squarepath",
              prerequisites: ["core.drawIn"], posX: 2, posY: 2),

        .init(id: "core.antiExtension", name: "抗伸展コントロール",
              subtitle: "反り腰を防ぐ",
              detail: "走行中・加速時に腰椎が反り返らない。腹筋群で常に腰椎をロックする無意識的な制御。",
              category: .core, iconName: "rectangle.compress.vertical",
              prerequisites: ["core.drawIn"], posX: 2, posY: 3),

        .init(id: "core.lateralStab", name: "側方安定",
              subtitle: "片脚立ちで骨盤水平",
              detail: "片脚支持期に骨盤が横に落ちない（中殿筋＋腹斜筋）。トレンデレンブルグ徴候を防止。",
              category: .core, iconName: "equal",
              prerequisites: ["core.iap"], posX: 2, posY: 4),

        // MARK: - 肩甲骨・上肢 (column 3)
        .init(id: "scapula.depress", name: "肩甲骨下制",
              subtitle: "肩を下げて固定",
              detail: "僧帽筋上部をリラックスさせ、肩甲骨を下方向に引き下げる。肩こり防止かつ上肢の可動域を広げる。",
              category: .scapula, iconName: "arrow.down.square",
              prerequisites: [], posX: 3, posY: 0),

        .init(id: "scapula.independent", name: "肩甲骨独立稼働",
              subtitle: "腕と肩甲骨を分離",
              detail: "腕を動かさずに肩甲骨だけ、または肩甲骨を固定したまま腕だけを動かす。肩関節症候群の予防、スイング動作の精密化。",
              category: .scapula, iconName: "arrow.triangle.turn.up.right.diamond",
              prerequisites: ["scapula.depress"], posX: 3, posY: 1),

        .init(id: "scapula.armSwing", name: "腕振り連動",
              subtitle: "肩甲骨主導の腕振り",
              detail: "走行中、肘関節の曲げ伸ばしではなく肩甲骨の前後スライドで腕を振る。これにより胸椎回旋と連動し骨盤の推進を助ける。",
              category: .scapula, iconName: "arrow.left.arrow.right",
              prerequisites: ["scapula.independent", "core.thoracicRotation"], posX: 3, posY: 2),

        .init(id: "scapula.overhead", name: "頭上可動",
              subtitle: "腕を真上に伸ばす",
              detail: "肩関節屈曲180度を肩甲骨上方回旋と組み合わせて達成。インピンジメント（肩の詰まり）を避けた可動範囲。",
              category: .scapula, iconName: "arrow.up.to.line",
              prerequisites: ["scapula.independent"], posX: 3, posY: 3),

        // MARK: - 神経協調 (column 4)
        .init(id: "neuro.bilateral", name: "左右独立制御",
              subtitle: "左右違う動きを同時に",
              detail: "右手は円を描き左手は三角を描く、など左右異なる運動を同時実行する。脳梁を通じた左右半球の協応が鍛えられる。",
              category: .coordination, iconName: "arrow.up.and.down.and.arrow.left.and.right",
              prerequisites: [], posX: 4, posY: 0),

        .init(id: "neuro.cross", name: "クロスモーション",
              subtitle: "右腕と左脚の連動",
              detail: "対角の四肢が同時に動く自然なリズム。歩行・走行の基本パターンで、軸回旋と連動する。",
              category: .coordination, iconName: "arrow.up.right.arrow.down.left",
              prerequisites: ["neuro.bilateral"], posX: 4, posY: 1),

        .init(id: "neuro.rhythm", name: "リズム合致",
              subtitle: "一定ピッチを保つ",
              detail: "内部メトロノーム感覚。BPM170-180で足接地タイミングを一定に保ち、呼吸・腕振りも同期させる。",
              category: .coordination, iconName: "metronome.fill",
              prerequisites: ["neuro.cross"], posX: 4, posY: 2),

        .init(id: "neuro.reactive", name: "反応的バランス",
              subtitle: "外乱への瞬時対応",
              detail: "段差・押し・滑りなど予期しない外力に対し 200ms 以内で姿勢を回復する反射回路。スポーツの怪我を大きく減らす。",
              category: .coordination, iconName: "bolt.heart.fill",
              prerequisites: ["neuro.cross"], posX: 4, posY: 3),

        // MARK: - バランス (column 5)
        .init(id: "balance.singleLeg", name: "片脚立位維持",
              subtitle: "30秒揺れずに立つ",
              detail: "静止立位で片脚30秒以上、骨盤水平を保ったまま維持。足底・股関節・体幹の総合指標。",
              category: .balance, iconName: "figure.stand",
              prerequisites: [], posX: 5, posY: 0),

        .init(id: "balance.dynamic", name: "動的バランス",
              subtitle: "動きながら崩れない",
              detail: "ランジ、片脚スクワット、階段下りなど運動中も軸がブレない。競技場面の再現。",
              category: .balance, iconName: "figure.walk.motion",
              prerequisites: ["balance.singleLeg", "core.lateralStab"], posX: 5, posY: 1),

        .init(id: "balance.closedEyes", name: "閉眼バランス",
              subtitle: "視覚に頼らず立つ",
              detail: "視覚情報を遮断した状態での平衡維持。前庭・体性感覚の精度を高める究極の基礎。",
              category: .balance, iconName: "eye.slash.fill",
              prerequisites: ["balance.singleLeg"], posX: 5, posY: 2),

        .init(id: "balance.landing", name: "着地吸収",
              subtitle: "ジャンプ着地を静かに",
              detail: "ジャンプ着地でドンッと音を立てず、膝・股関節・足首の3関節で衝撃を分散する。膝靱帯損傷予防の核。",
              category: .balance, iconName: "arrow.down.to.line",
              prerequisites: ["balance.dynamic", "ankle.elastic"], posX: 5, posY: 3),

        // MARK: - 呼吸 (column 6)
        .init(id: "breath.diaphragm", name: "横隔膜呼吸",
              subtitle: "腹を膨らませて吸う",
              detail: "胸ではなく腹（横隔膜主導）で呼吸。酸素摂取効率が上がり、肩甲骨周辺の緊張がほぐれる。",
              category: .breathing, iconName: "lungs.fill",
              prerequisites: [], posX: 6, posY: 0),

        .init(id: "breath.nasal", name: "鼻呼吸維持",
              subtitle: "口を閉じたまま走る",
              detail: "運動中も鼻だけで呼吸。CO2耐性が上がり、副交感神経優位で持久力向上。",
              category: .breathing, iconName: "nose.fill",
              prerequisites: ["breath.diaphragm"], posX: 6, posY: 1),

        .init(id: "breath.rhythm", name: "呼吸リズム同期",
              subtitle: "歩数と呼吸を合わせる",
              detail: "3歩吸って2歩吐く（3:2 rhythm）など、接地と呼吸を同期させる。横隔膜の収縮と脚の着地タイミングが揃い効率UP。",
              category: .breathing, iconName: "waveform.path",
              prerequisites: ["breath.nasal", "neuro.rhythm"], posX: 6, posY: 2),

        .init(id: "breath.hypoxic", name: "低酸素耐性",
              subtitle: "息を止めて動く",
              detail: "呼吸を意図的に制限した状態で運動。赤血球・ミトコンドリアの適応を促進し、酸素運搬能力を向上させる。",
              category: .breathing, iconName: "timer",
              prerequisites: ["breath.rhythm"], posX: 6, posY: 3),
    ]

    /// Seed catalog into SwiftData if not already present
    @MainActor
    static func seedIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<NeuralSkill>()
        let existing = (try? context.fetch(descriptor)) ?? []
        let existingIDs = Set(existing.map { $0.id })

        for seed in all where !existingIDs.contains(seed.id) {
            let skill = NeuralSkill(
                id: seed.id,
                name: seed.name,
                subtitle: seed.subtitle,
                detail: seed.detail,
                category: seed.category,
                iconName: seed.iconName,
                prerequisites: seed.prerequisites,
                posX: seed.posX,
                posY: seed.posY
            )
            context.insert(skill)
        }
        try? context.save()
    }
}
