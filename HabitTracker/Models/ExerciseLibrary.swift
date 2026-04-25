import Foundation
import SwiftUI

// MARK: - Exercise Library (初心者〜上級者まで対応)

/// 詳細なエクササイズ情報。初心者が正しいフォーム・回数・コツを学べるようにする。
struct ExerciseInfo: Identifiable, Hashable {
    let id: String
    let name: String
    let nameEn: String
    let category: ExerciseCategory
    let primaryMuscles: [String]
    let secondaryMuscles: [String]
    let difficulty: WorkoutDifficulty
    let equipment: Equipment
    /// 所要時間の目安 (1セット分、秒)
    let defaultDurationSeconds: Int?
    /// デフォルトのセット/レップ
    let defaultSets: Int
    let defaultReps: Int
    /// デフォルトのレスト秒
    let defaultRestSeconds: Int
    /// 初心者向け簡潔な動作説明 (日本語)
    let instructions: [String]
    /// よくある間違い
    let commonMistakes: [String]
    /// プロのコツ / 初心者へのアドバイス
    let tips: [String]
    /// 呼吸法
    let breathing: String
    /// 推奨YouTube検索クエリ (フォーム解説動画)
    let youtubeSearchQuery: String
    /// SF Symbol (動作を象徴するアイコン)
    let icon: String

    enum Equipment: String, CaseIterable, Codable {
        case none, dumbbell, barbell, machine, band, kettlebell, bodyweight

        var displayName: String {
            switch self {
            case .none: return "器具不要"
            case .dumbbell: return "ダンベル"
            case .barbell: return "バーベル"
            case .machine: return "マシン"
            case .band: return "バンド"
            case .kettlebell: return "ケトルベル"
            case .bodyweight: return "自重"
            }
        }

        var icon: String {
            switch self {
            case .none, .bodyweight: return "figure.walk"
            case .dumbbell: return "dumbbell.fill"
            case .barbell: return "figure.strengthtraining.traditional"
            case .machine: return "gearshape.fill"
            case .band: return "rectangle.connected.to.line.below"
            case .kettlebell: return "circle.circle.fill"
            }
        }
    }
}

// MARK: - Library (50+ exercises)
enum ExerciseLibrary {
    static let all: [ExerciseInfo] = [
        // ========== CHEST ==========
        ExerciseInfo(
            id: "pushup", name: "プッシュアップ (腕立て伏せ)", nameEn: "Push Up",
            category: .chest, primaryMuscles: ["大胸筋"], secondaryMuscles: ["三角筋前部", "上腕三頭筋", "体幹"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 60,
            instructions: [
                "床にうつ伏せになり、手は肩幅よりやや広めに置く",
                "つま先と手で体を支え、全身を一直線に保つ",
                "肘を曲げて胸を床に近づける (2秒かけて下ろす)",
                "地面を押して元の姿勢に戻す"
            ],
            commonMistakes: ["腰が落ちる", "肘が外に開きすぎる", "可動域が狭すぎる"],
            tips: ["キツい人は膝つきプッシュアップから", "お腹に力を入れて板のような姿勢を保つ"],
            breathing: "下ろすときに吸う、上げるときに吐く",
            youtubeSearchQuery: "プッシュアップ 正しいフォーム 初心者",
            icon: "figure.strengthtraining.traditional"
        ),
        ExerciseInfo(
            id: "bench_press", name: "ベンチプレス", nameEn: "Bench Press",
            category: .chest, primaryMuscles: ["大胸筋"], secondaryMuscles: ["三角筋前部", "上腕三頭筋"],
            difficulty: .intermediate, equipment: .barbell,
            defaultDurationSeconds: nil, defaultSets: 4, defaultReps: 8, defaultRestSeconds: 120,
            instructions: [
                "ベンチに仰向けになり、バーを肩幅よりやや広く握る",
                "足をしっかり床につけ、肩甲骨を寄せる",
                "バーを胸の中央に下ろす (2秒)",
                "胸を押し上げるように持ち上げる"
            ],
            commonMistakes: ["お尻が浮く", "バーを首に下ろす", "肘を完全ロック"],
            tips: ["必ず補助者または安全バーを用意", "肩甲骨を寄せて下げる意識"],
            breathing: "下ろすときに吸い、上げるときに吐く",
            youtubeSearchQuery: "ベンチプレス フォーム 初心者",
            icon: "dumbbell.fill"
        ),
        ExerciseInfo(
            id: "incline_db_press", name: "インクラインダンベルプレス", nameEn: "Incline Dumbbell Press",
            category: .chest, primaryMuscles: ["大胸筋上部"], secondaryMuscles: ["三角筋前部"],
            difficulty: .intermediate, equipment: .dumbbell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 90,
            instructions: [
                "30〜45°傾けたベンチに座る",
                "ダンベルを両手に持ち、胸の横に構える",
                "胸の上に垂直に押し上げる",
                "ゆっくり元の位置に戻す"
            ],
            commonMistakes: ["角度が急すぎると肩に効いてしまう", "肘が開きすぎる"],
            tips: ["小指側を意識して持ち上げると大胸筋上部に効く"],
            breathing: "下ろすときに吸い、上げるときに吐く",
            youtubeSearchQuery: "インクラインダンベルプレス フォーム",
            icon: "dumbbell.fill"
        ),
        ExerciseInfo(
            id: "chest_fly", name: "ダンベルフライ", nameEn: "Dumbbell Fly",
            category: .chest, primaryMuscles: ["大胸筋"], secondaryMuscles: [],
            difficulty: .intermediate, equipment: .dumbbell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 60,
            instructions: [
                "ベンチに仰向けになり、ダンベルを胸の上に持つ",
                "肘を軽く曲げたまま横に開いていく",
                "胸がストレッチされるまで下ろす",
                "弧を描くように戻す"
            ],
            commonMistakes: ["肘を伸ばしすぎる", "下ろしすぎて肩を痛める"],
            tips: ["大胸筋のストレッチを感じることが最重要"],
            breathing: "開くときに吸い、閉じるときに吐く",
            youtubeSearchQuery: "ダンベルフライ 正しいやり方",
            icon: "figure.arms.open"
        ),
        ExerciseInfo(
            id: "wide_pushup", name: "ワイドプッシュアップ", nameEn: "Wide Push Up",
            category: .chest, primaryMuscles: ["大胸筋"], secondaryMuscles: ["三角筋前部", "上腕三頭筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 60,
            instructions: [
                "手を肩幅の1.5倍程度に広く置く",
                "つま先と手で体を支え、全身を一直線に保つ",
                "肘を外側に開きながら胸を下ろす",
                "押して元の姿勢に戻す"
            ],
            commonMistakes: ["腰が落ちる", "肩をすくめる"],
            tips: ["大胸筋に効かせたい時に有効", "キツい人は膝つきで"],
            breathing: "下ろすときに吸う、上げるときに吐く",
            youtubeSearchQuery: "ワイドプッシュアップ やり方",
            icon: "figure.strengthtraining.traditional"
        ),
        ExerciseInfo(
            id: "diamond_pushup", name: "ダイヤモンドプッシュアップ", nameEn: "Diamond Push Up",
            category: .chest, primaryMuscles: ["上腕三頭筋"], secondaryMuscles: ["大胸筋", "三角筋前部"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 8, defaultRestSeconds: 60,
            instructions: [
                "両手の人差し指と親指を合わせてダイヤ型を作る",
                "手を胸の下に置き、体を一直線に保つ",
                "肘を体に沿わせて体を下ろす",
                "押して元に戻す"
            ],
            commonMistakes: ["手の位置が高すぎる", "肘が外に開く"],
            tips: ["上腕三頭筋を重点的に鍛える", "初心者は膝つきから"],
            breathing: "下ろすときに吸う、上げるときに吐く",
            youtubeSearchQuery: "ダイヤモンドプッシュアップ 上腕三頭筋",
            icon: "figure.strengthtraining.traditional"
        ),

        // ========== BACK ==========
        ExerciseInfo(
            id: "pullup", name: "プルアップ (懸垂)", nameEn: "Pull Up",
            category: .back, primaryMuscles: ["広背筋", "大円筋"], secondaryMuscles: ["上腕二頭筋", "僧帽筋"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 8, defaultRestSeconds: 120,
            instructions: [
                "バーを肩幅よりやや広く、順手で握る",
                "体をぶら下げた状態から開始",
                "肘を引き下げて顎をバーの上へ",
                "ゆっくり元の位置に戻す"
            ],
            commonMistakes: ["反動を使う", "肩をすくめる", "可動域が狭い"],
            tips: ["できない人はバンド補助や斜め懸垂から"],
            breathing: "上がるときに吐く、下がるときに吸う",
            youtubeSearchQuery: "懸垂 できない 初心者 やり方",
            icon: "figure.pull"
        ),
        ExerciseInfo(
            id: "db_row", name: "ダンベルローイング", nameEn: "Dumbbell Row",
            category: .back, primaryMuscles: ["広背筋", "僧帽筋"], secondaryMuscles: ["上腕二頭筋", "三角筋後部"],
            difficulty: .beginner, equipment: .dumbbell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 60,
            instructions: [
                "ベンチに片膝と片手をつき、反対側の手にダンベルを持つ",
                "背中はまっすぐ、目線は少し前",
                "肘を引き上げて脇腹までダンベルを引く",
                "ゆっくり元に戻す"
            ],
            commonMistakes: ["体を捻ってしまう", "腕で引いてしまう"],
            tips: ["肩甲骨を寄せる意識で引く"],
            breathing: "引くときに吐く、戻すときに吸う",
            youtubeSearchQuery: "ダンベルローイング 初心者",
            icon: "dumbbell.fill"
        ),
        ExerciseInfo(
            id: "deadlift", name: "デッドリフト", nameEn: "Deadlift",
            category: .back, primaryMuscles: ["脊柱起立筋", "ハムストリングス", "大殿筋"], secondaryMuscles: ["僧帽筋", "広背筋"],
            difficulty: .advanced, equipment: .barbell,
            defaultDurationSeconds: nil, defaultSets: 4, defaultReps: 6, defaultRestSeconds: 180,
            instructions: [
                "バーの真上に立ち、足幅は腰幅",
                "お尻を後ろに引きつつ膝を曲げてバーを握る",
                "背中を真っ直ぐ保ち、床を蹴るように立ち上がる",
                "バーを太もものラインに沿って下ろす"
            ],
            commonMistakes: ["背中が丸まる", "膝が内に入る", "バーが体から離れる"],
            tips: ["必ず軽い重量でフォーム習得から", "腰を痛めやすいので慎重に"],
            breathing: "持ち上げる前に息を吸って止める、立ち上がってから吐く",
            youtubeSearchQuery: "デッドリフト 初心者 フォーム",
            icon: "figure.strengthtraining.traditional"
        ),
        ExerciseInfo(
            id: "lat_pulldown", name: "ラットプルダウン", nameEn: "Lat Pulldown",
            category: .back, primaryMuscles: ["広背筋"], secondaryMuscles: ["上腕二頭筋", "僧帽筋"],
            difficulty: .beginner, equipment: .machine,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 60,
            instructions: [
                "マシンに座り、バーを肩幅より広く握る",
                "胸を張り、軽く後ろに反らせる",
                "バーを鎖骨の少し下まで引き下ろす",
                "ゆっくり元に戻す"
            ],
            commonMistakes: ["反動を使う", "顎の下まで引かない"],
            tips: ["肘を下に引き下げるイメージで"],
            breathing: "引くときに吐く、戻すときに吸う",
            youtubeSearchQuery: "ラットプルダウン やり方",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "superman", name: "スーパーマン", nameEn: "Superman",
            category: .back, primaryMuscles: ["脊柱起立筋", "僧帽筋"], secondaryMuscles: ["大殿筋", "ハムストリングス"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 45,
            instructions: [
                "うつ伏せになり、両手を頭の上に伸ばす",
                "同時に腕と脚を持ち上げる",
                "2秒間キープする",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["反動を使う", "上げきれていない"],
            tips: ["腰の強化に最適", "背中を反らせる感覚を覚える"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "スーパーマン エクササイズ 背中",
            icon: "figure.archery"
        ),
        ExerciseInfo(
            id: "reverse_snow_angel", name: "リバーススノーエンジェル", nameEn: "Reverse Snow Angel",
            category: .back, primaryMuscles: ["僧帽筋", "三角筋後部"], secondaryMuscles: ["脊柱起立筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 45,
            instructions: [
                "うつ伏せに体を置き、両手を体の横に置く",
                "親指を上に向け、腕を体に沿わせて持ち上げる",
                "頭の上まで持ち上げて弧を描く",
                "元の位置に戻す"
            ],
            commonMistakes: ["肩をすくめる", "反動を使う"],
            tips: ["肩甲骨を寄せる意識", "軽い動きでOK"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "リバーススノーエンジェル 肩甲骨",
            icon: "figure.arms.open"
        ),

        // ========== LEGS ==========
        ExerciseInfo(
            id: "squat", name: "スクワット", nameEn: "Squat",
            category: .legs, primaryMuscles: ["大腿四頭筋", "大殿筋"], secondaryMuscles: ["ハムストリングス", "体幹"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 60,
            instructions: [
                "足は肩幅、つま先はやや外向き",
                "胸を張り、お尻を後ろに引きつつ膝を曲げる",
                "太ももが床と平行になるまで (できる範囲で)",
                "踵で床を押し、元の姿勢に戻る"
            ],
            commonMistakes: ["膝がつま先より前に出すぎる", "かかとが浮く", "背中が丸まる"],
            tips: ["椅子に座るようなイメージ", "膝とつま先を同じ向きに"],
            breathing: "下ろすときに吸う、上がるときに吐く",
            youtubeSearchQuery: "スクワット 正しいフォーム 初心者",
            icon: "figure.strengthtraining.functional"
        ),
        ExerciseInfo(
            id: "barbell_squat", name: "バーベルスクワット", nameEn: "Barbell Squat",
            category: .legs, primaryMuscles: ["大腿四頭筋", "大殿筋"], secondaryMuscles: ["ハムストリングス", "脊柱起立筋"],
            difficulty: .intermediate, equipment: .barbell,
            defaultDurationSeconds: nil, defaultSets: 4, defaultReps: 8, defaultRestSeconds: 120,
            instructions: [
                "バーを僧帽筋上部に乗せ、肩幅で握る",
                "ラックから外し、足幅肩幅・つま先やや外向き",
                "お尻を後ろに引きつつ深くしゃがむ",
                "踵で押して立ち上がる"
            ],
            commonMistakes: ["腰が丸まる", "膝が内に入る"],
            tips: ["最初は軽い重量でフォーム習得", "安全バーを使う"],
            breathing: "しゃがむ前に息を吸って止める、立ち上がってから吐く",
            youtubeSearchQuery: "バーベルスクワット フォーム",
            icon: "figure.strengthtraining.traditional"
        ),
        ExerciseInfo(
            id: "lunge", name: "ランジ", nameEn: "Lunge",
            category: .legs, primaryMuscles: ["大腿四頭筋", "大殿筋"], secondaryMuscles: ["ハムストリングス"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 60,
            instructions: [
                "直立姿勢から片足を前に大きく踏み出す",
                "前膝は90度、後ろの膝は床すれすれ",
                "前足で押し戻り、反対の足も同様に"
            ],
            commonMistakes: ["前膝がつま先より前に出る", "体が前のめり"],
            tips: ["上体はまっすぐ", "歩幅は広めに取る"],
            breathing: "下ろすときに吸う、戻るときに吐く",
            youtubeSearchQuery: "ランジ 正しいフォーム",
            icon: "figure.step.training"
        ),
        ExerciseInfo(
            id: "hip_raise", name: "ヒップレイズ (グルートブリッジ)", nameEn: "Hip Raise",
            category: .legs, primaryMuscles: ["大殿筋"], secondaryMuscles: ["ハムストリングス", "体幹"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 45,
            instructions: [
                "仰向けになり、膝を曲げて足裏を床につける",
                "お尻を締めて持ち上げる",
                "肩・腰・膝が一直線になる位置で止める",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["腰で上げてしまう", "上げきれていない"],
            tips: ["一番上でお尻をキュッと締める"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "ヒップリフト 効かせ方",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "calf_raise", name: "カーフレイズ", nameEn: "Calf Raise",
            category: .legs, primaryMuscles: ["腓腹筋", "ヒラメ筋"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 20, defaultRestSeconds: 30,
            instructions: [
                "肩幅に足を開いて立つ",
                "かかとをゆっくり上げる",
                "一番上で1秒止める",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["反動で上げる", "可動域が狭い"],
            tips: ["段差を使うと可動域が広がる"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "カーフレイズ 効かせる",
            icon: "figure.walk"
        ),
        ExerciseInfo(
            id: "single_leg_deadlift", name: "シングルレッグデッドリフト", nameEn: "Single Leg Deadlift",
            category: .legs, primaryMuscles: ["大殿筋", "ハムストリングス"], secondaryMuscles: ["脊柱起立筋", "体幹"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 60,
            instructions: [
                "片足で立ち、もう片方の足を後ろに伸ばす",
                "ヒップヒンジで体を前に倒し、後ろの脚を持ち上げる",
                "背中をまっすぐ保ち、体がT字になるまで",
                "元の姿勢に戻す"
            ],
            commonMistakes: ["背中が丸まる", "体がねじれる"],
            tips: ["バランスが難しい人は椅子や壁を軽く掴む", "フォーム優先で軽く"],
            breathing: "下がるときに吸う、戻るときに吐く",
            youtubeSearchQuery: "シングルレッグデッドリフト 自重",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "wall_sit", name: "ウォールシット", nameEn: "Wall Sit",
            category: .legs, primaryMuscles: ["大腿四頭筋"], secondaryMuscles: ["大殿筋", "体幹"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: 45, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 45,
            instructions: [
                "壁に背中を預けて、膝が90度になるようにしゃがむ",
                "膝と足の付け根を平行に保つ",
                "背中全体を壁につけたままキープ"
            ],
            commonMistakes: ["膝がつま先より前に出る", "お尻が壁から離れる"],
            tips: ["簡単なので長時間キープを目指す", "スマホを見ながらもOK"],
            breathing: "浅く自然に呼吸",
            youtubeSearchQuery: "ウォールシット フォーム",
            icon: "figure.strengthtraining.functional"
        ),
        ExerciseInfo(
            id: "jump_squat", name: "ジャンプスクワット", nameEn: "Jump Squat",
            category: .legs, primaryMuscles: ["大腿四頭筋", "大殿筋"], secondaryMuscles: ["腓腹筋"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 60,
            instructions: [
                "通常のスクワットの姿勢で開始",
                "しゃがんだ後、爆発的にジャンプ",
                "着地は静かに、膝を緩めて衝撃を吸収",
                "即座に次のレップへ"
            ],
            commonMistakes: ["着地が重い", "膝が内に入る"],
            tips: ["パワートレーニングにも最適", "膝に不安がある人は慎重に"],
            breathing: "ジャンプ前に吸う、着地時に吐く",
            youtubeSearchQuery: "ジャンプスクワット HIIT",
            icon: "figure.mixed.cardio"
        ),

        // ========== SHOULDERS ==========
        ExerciseInfo(
            id: "shoulder_press", name: "ショルダープレス", nameEn: "Shoulder Press",
            category: .shoulders, primaryMuscles: ["三角筋"], secondaryMuscles: ["上腕三頭筋", "僧帽筋上部"],
            difficulty: .intermediate, equipment: .dumbbell,
            defaultDurationSeconds: nil, defaultSets: 4, defaultReps: 10, defaultRestSeconds: 90,
            instructions: [
                "椅子またはベンチに座り、背筋を伸ばす",
                "ダンベルを肩の横で構える",
                "頭上に押し上げる (肘をロックしない)",
                "ゆっくり元に戻す"
            ],
            commonMistakes: ["反動を使う", "腰を反らせる"],
            tips: ["体幹に力を入れて安定させる"],
            breathing: "上げるときに吐く",
            youtubeSearchQuery: "ショルダープレス フォーム",
            icon: "dumbbell.fill"
        ),
        ExerciseInfo(
            id: "side_raise", name: "サイドレイズ", nameEn: "Lateral Raise",
            category: .shoulders, primaryMuscles: ["三角筋中部"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .dumbbell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 45,
            instructions: [
                "ダンベルを両手に持ち体の横に構える",
                "肘を少し曲げたまま横に持ち上げる",
                "肩の高さまで上げる",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["反動で上げる", "肩がすくむ", "重すぎる重量"],
            tips: ["小指側から上げるイメージ", "軽重量で丁寧に"],
            breathing: "上げるときに吐く",
            youtubeSearchQuery: "サイドレイズ 効かせ方 初心者",
            icon: "figure.arms.open"
        ),
        ExerciseInfo(
            id: "front_raise", name: "フロントレイズ", nameEn: "Front Raise",
            category: .shoulders, primaryMuscles: ["三角筋前部"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .dumbbell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 45,
            instructions: [
                "ダンベルを体の前で握る",
                "肘を軽く曲げたまま前方に持ち上げる",
                "肩の高さで止める",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["反動を使う"],
            tips: ["片手ずつ交互でもOK"],
            breathing: "上げるときに吐く",
            youtubeSearchQuery: "フロントレイズ やり方",
            icon: "dumbbell.fill"
        ),
        ExerciseInfo(
            id: "pike_pushup", name: "パイクプッシュアップ", nameEn: "Pike Push Up",
            category: .shoulders, primaryMuscles: ["三角筋"], secondaryMuscles: ["上腕三頭筋"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 60,
            instructions: [
                "お尻を高く上げた三角ポーズを作る",
                "手と足の距離は近め",
                "肘を曲げて頭を床に近づける",
                "押して元に戻す"
            ],
            commonMistakes: ["お尻が低い", "頭が手の前に出る"],
            tips: ["肩を鍛える自重トレ", "倒立へのステップ"],
            breathing: "下ろすときに吸う、上げるときに吐く",
            youtubeSearchQuery: "パイクプッシュアップ やり方",
            icon: "figure.strengthtraining.traditional"
        ),

        // ========== ARMS ==========
        ExerciseInfo(
            id: "db_curl", name: "ダンベルカール", nameEn: "Dumbbell Curl",
            category: .arms, primaryMuscles: ["上腕二頭筋"], secondaryMuscles: ["前腕"],
            difficulty: .beginner, equipment: .dumbbell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 45,
            instructions: [
                "ダンベルを両手に持ち、手のひらを前に向ける",
                "肘を体に固定したまま、ダンベルを肩まで持ち上げる",
                "一番上で1秒キープ",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["肘が動く", "反動を使う"],
            tips: ["肘は体の横に固定"],
            breathing: "上げるときに吐く",
            youtubeSearchQuery: "ダンベルカール 正しいやり方",
            icon: "dumbbell.fill"
        ),
        ExerciseInfo(
            id: "tricep_pushdown", name: "トライセプスプッシュダウン", nameEn: "Tricep Pushdown",
            category: .arms, primaryMuscles: ["上腕三頭筋"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .machine,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 45,
            instructions: [
                "ケーブルマシンの前に立ち、バーを握る",
                "肘を体の横に固定",
                "腕を伸ばしてバーを下に押し下げる",
                "ゆっくり戻す"
            ],
            commonMistakes: ["肘が体から離れる", "上体が前傾する"],
            tips: ["肘を固定することが最重要"],
            breathing: "下ろすときに吐く",
            youtubeSearchQuery: "トライセプスプッシュダウン フォーム",
            icon: "figure.strengthtraining.traditional"
        ),
        ExerciseInfo(
            id: "dip", name: "ディップス", nameEn: "Dips",
            category: .arms, primaryMuscles: ["上腕三頭筋", "大胸筋下部"], secondaryMuscles: ["三角筋前部"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 90,
            instructions: [
                "平行棒または椅子2つに手をつき体を支える",
                "肘を曲げて体を下ろす",
                "腕を伸ばして押し上げる"
            ],
            commonMistakes: ["肩が前に出る", "可動域が浅い"],
            tips: ["胸を張り、肩甲骨を寄せる"],
            breathing: "下ろすときに吸う、上げるときに吐く",
            youtubeSearchQuery: "ディップス 初心者 やり方",
            icon: "figure.strengthtraining.traditional"
        ),
        ExerciseInfo(
            id: "close_grip_pushup", name: "クローズグリッププッシュアップ", nameEn: "Close Grip Push Up",
            category: .arms, primaryMuscles: ["上腕三頭筋"], secondaryMuscles: ["大胸筋", "三角筋前部"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 45,
            instructions: [
                "手を肩幅より狭く、胸の下に置く",
                "肘を体の側面に沿わせて曲げる",
                "胸を下ろして体を近づける",
                "押して元に戻す"
            ],
            commonMistakes: ["肘が外に開く", "手が高すぎる"],
            tips: ["上腕三頭筋を重点的に鍛える", "窄握りで効果的"],
            breathing: "下ろすときに吸う、上げるときに吐く",
            youtubeSearchQuery: "クローズグリッププッシュアップ 上腕三頭筋",
            icon: "figure.strengthtraining.traditional"
        ),

        // ========== CORE ==========
        ExerciseInfo(
            id: "plank", name: "プランク", nameEn: "Plank",
            category: .core, primaryMuscles: ["腹直筋", "腹横筋"], secondaryMuscles: ["大殿筋", "三角筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: 30, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 45,
            instructions: [
                "肘とつま先で体を支える姿勢",
                "頭から踵まで一直線を保つ",
                "お腹に力を入れて30秒〜1分キープ"
            ],
            commonMistakes: ["腰が落ちる", "お尻が上がる", "呼吸を止める"],
            tips: ["鏡でフォームを確認", "30秒できたら10秒ずつ増やす"],
            breathing: "浅く自然に呼吸し続ける",
            youtubeSearchQuery: "プランク 正しいやり方 初心者",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "crunch", name: "クランチ", nameEn: "Crunch",
            category: .core, primaryMuscles: ["腹直筋"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 20, defaultRestSeconds: 30,
            instructions: [
                "仰向けになり、膝を90°に曲げる",
                "手は頭の後ろまたは胸の前",
                "肩甲骨を床から浮かせるように上体を丸める",
                "ゆっくり戻す"
            ],
            commonMistakes: ["首を引っ張る", "反動を使う"],
            tips: ["おへそを覗き込むイメージ"],
            breathing: "起き上がるときに吐く",
            youtubeSearchQuery: "クランチ 正しいやり方",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "mountain_climber", name: "マウンテンクライマー", nameEn: "Mountain Climber",
            category: .core, primaryMuscles: ["腹直筋", "腹斜筋"], secondaryMuscles: ["三角筋", "大腿四頭筋"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: 30, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 45,
            instructions: [
                "プランクの姿勢から開始",
                "片膝を胸に引き寄せる",
                "交互に素早く入れ替える"
            ],
            commonMistakes: ["お尻が上がる", "動きが遅い"],
            tips: ["30秒全力 → 30秒休み のインターバルが効果的"],
            breathing: "リズミカルに自然呼吸",
            youtubeSearchQuery: "マウンテンクライマー やり方",
            icon: "figure.run"
        ),
        ExerciseInfo(
            id: "russian_twist", name: "ロシアンツイスト", nameEn: "Russian Twist",
            category: .core, primaryMuscles: ["腹斜筋"], secondaryMuscles: ["腹直筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 20, defaultRestSeconds: 30,
            instructions: [
                "床に座り、膝を曲げて足を浮かせる",
                "上体を45°後ろに倒す",
                "両手を左右に振り、体を捻る"
            ],
            commonMistakes: ["腕だけで動く", "背中が丸まる"],
            tips: ["重り (ダンベル・水筒) を持つと強度UP"],
            breathing: "リズミカルに自然呼吸",
            youtubeSearchQuery: "ロシアンツイスト 効かせ方",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "leg_raise", name: "レッグレイズ", nameEn: "Leg Raise",
            category: .core, primaryMuscles: ["腹直筋下部"], secondaryMuscles: ["腸腰筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 45,
            instructions: [
                "仰向けになり、手は体の横",
                "膝を伸ばしたまま脚を垂直に上げる",
                "ゆっくり下ろすが、床には着けない"
            ],
            commonMistakes: ["反動を使う", "腰が反る"],
            tips: ["腰が反る人は膝を少し曲げてOK"],
            breathing: "上げるときに吐く",
            youtubeSearchQuery: "レッグレイズ 下腹",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "side_plank", name: "サイドプランク", nameEn: "Side Plank",
            category: .core, primaryMuscles: ["腹斜筋"], secondaryMuscles: ["腹横筋", "三角筋"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: 30, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 45,
            instructions: [
                "横向きになり、片肘と片足の側面で体を支える",
                "体を一直線に保ち、腰が落ちないようにする",
                "30秒〜1分キープ",
                "反対側も同様に"
            ],
            commonMistakes: ["腰が落ちる", "体が前後に傾く"],
            tips: ["初心者は膝をついて支える", "体側を鍛える"],
            breathing: "浅く自然に呼吸",
            youtubeSearchQuery: "サイドプランク 正しいやり方",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "dead_bug", name: "デッドバグ", nameEn: "Dead Bug",
            category: .core, primaryMuscles: ["腹直筋", "腹横筋"], secondaryMuscles: ["体幹"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 30,
            instructions: [
                "仰向けに寝て、腕と脚を垂直に上げる",
                "反対側の腕と脚を同時にゆっくり下ろす",
                "背中を床につけたまま",
                "元に戻して反対側へ"
            ],
            commonMistakes: ["腰が反る", "下ろしすぎる"],
            tips: ["腰の安定化に最適", "背中を常につける"],
            breathing: "下ろすときに吸う、戻すときに吐く",
            youtubeSearchQuery: "デッドバグ エクササイズ 腰痛",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "bicycle_crunch", name: "バイシクルクランチ", nameEn: "Bicycle Crunch",
            category: .core, primaryMuscles: ["腹斜筋"], secondaryMuscles: ["腹直筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 20, defaultRestSeconds: 30,
            instructions: [
                "仰向けで手を頭の後ろに置く",
                "右膝を左肘に近づけ、同時に左膝を伸ばす",
                "逆も同様に交互に行う",
                "肩甲骨を床から離し続ける"
            ],
            commonMistakes: ["首を引っ張る", "動きが遅い"],
            tips: ["腹斜筋に効く", "スピードより質を重視"],
            breathing: "捻るときに吐く",
            youtubeSearchQuery: "バイシクルクランチ 効かせ方",
            icon: "figure.core.training"
        ),

        // ========== CARDIO ==========
        ExerciseInfo(
            id: "jumping_jack", name: "ジャンピングジャック", nameEn: "Jumping Jack",
            category: .cardio, primaryMuscles: ["全身"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: 60, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 30,
            instructions: [
                "直立姿勢から、ジャンプしながら脚を広げ、同時に両手を頭上へ",
                "ジャンプして元の姿勢に戻る"
            ],
            commonMistakes: ["膝を伸ばしきる"],
            tips: ["ウォームアップにも最適"],
            breathing: "リズムに合わせて自然に",
            youtubeSearchQuery: "ジャンピングジャック",
            icon: "figure.mixed.cardio"
        ),
        ExerciseInfo(
            id: "burpee", name: "バーピー", nameEn: "Burpee",
            category: .cardio, primaryMuscles: ["全身"], secondaryMuscles: [],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: 30, defaultSets: 4, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "直立からスクワット姿勢で両手を床に",
                "足を後ろに飛ばしてプランク",
                "プッシュアップ1回 (オプション)",
                "足を戻してジャンプ"
            ],
            commonMistakes: ["プッシュアップで腰が落ちる"],
            tips: ["初心者はプッシュアップなしで", "最強の全身カーディオ"],
            breathing: "無理せずリズミカルに",
            youtubeSearchQuery: "バーピー 初心者",
            icon: "figure.mixed.cardio"
        ),
        ExerciseInfo(
            id: "high_knee", name: "ハイニーズ", nameEn: "High Knees",
            category: .cardio, primaryMuscles: ["大腿四頭筋", "腸腰筋"], secondaryMuscles: ["体幹"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: 30, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 30,
            instructions: [
                "その場で足踏み、膝を腰の高さまで上げる",
                "速いテンポで左右交互"
            ],
            commonMistakes: ["膝の高さが不十分"],
            tips: ["腕も大きく振るとカロリー消費UP"],
            breathing: "リズムに合わせて",
            youtubeSearchQuery: "ハイニーズ HIIT",
            icon: "figure.run"
        ),
        ExerciseInfo(
            id: "running", name: "ランニング", nameEn: "Running",
            category: .cardio, primaryMuscles: ["脚全体"], secondaryMuscles: ["体幹"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 1800, defaultSets: 1, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "ウォームアップで5分歩く",
                "軽いペースで20〜30分走る",
                "クールダウンで5分歩く"
            ],
            commonMistakes: ["ペースが速すぎる", "着地が重い"],
            tips: ["会話できるペースが目安", "初心者はウォーキング2分・ランニング1分交互から"],
            breathing: "鼻で吸って口で吐く",
            youtubeSearchQuery: "ランニング 初心者 フォーム",
            icon: "figure.run"
        ),

        // ========== FULL BODY ==========
        ExerciseInfo(
            id: "kb_swing", name: "ケトルベルスイング", nameEn: "Kettlebell Swing",
            category: .fullBody, primaryMuscles: ["大殿筋", "ハムストリングス", "脊柱起立筋"], secondaryMuscles: ["体幹", "三角筋"],
            difficulty: .intermediate, equipment: .kettlebell,
            defaultDurationSeconds: nil, defaultSets: 4, defaultReps: 15, defaultRestSeconds: 60,
            instructions: [
                "足幅肩幅、ケトルベルを両手で持つ",
                "ヒップヒンジでケトルベルを股の間に振り下ろす",
                "お尻の力で前に爆発的に振り上げる (肩の高さまで)",
                "自然に振り戻す"
            ],
            commonMistakes: ["腕で持ち上げる", "膝で上げる"],
            tips: ["お尻のパワーで振り上げる", "初心者は8kgから"],
            breathing: "下ろすときに吸う、上げるときに短く吐く",
            youtubeSearchQuery: "ケトルベルスイング 初心者",
            icon: "dumbbell.fill"
        ),
        ExerciseInfo(
            id: "thruster", name: "スラスター", nameEn: "Thruster",
            category: .fullBody, primaryMuscles: ["脚", "肩"], secondaryMuscles: ["体幹", "腕"],
            difficulty: .intermediate, equipment: .dumbbell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 60,
            instructions: [
                "ダンベルを肩の上に構える",
                "フロントスクワット → 立ち上がる勢いで頭上にプレス",
                "下ろして繰り返す"
            ],
            commonMistakes: ["連動がバラバラ"],
            tips: ["脚の力を使ってプレスに繋げる"],
            breathing: "しゃがむときに吸う、立ち上がってプレス時に吐く",
            youtubeSearchQuery: "スラスター ダンベル",
            icon: "figure.mixed.cardio"
        ),
        ExerciseInfo(
            id: "inchworm", name: "インチワーム", nameEn: "Inchworm",
            category: .fullBody, primaryMuscles: ["体幹", "肩", "ハムストリングス"], secondaryMuscles: ["胸", "脚"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 8, defaultRestSeconds: 45,
            instructions: [
                "立ったまま手を床につく",
                "手を前に歩いてプランクポーズ",
                "手を戻って立ち上がる",
                "動作を繰り返す"
            ],
            commonMistakes: ["膝を曲げる", "腰が落ちる"],
            tips: ["ウォームアップに最適", "肩と体幹を活性化"],
            breathing: "歩くときは自然に",
            youtubeSearchQuery: "インチワーム エクササイズ",
            icon: "figure.walk"
        ),
        ExerciseInfo(
            id: "bear_crawl", name: "ベアクロール", nameEn: "Bear Crawl",
            category: .fullBody, primaryMuscles: ["体幹", "肩", "脚"], secondaryMuscles: ["全身"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: 30, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 45,
            instructions: [
                "四つ這いで膝を床から5cm浮かす",
                "反対の腕と脚を同時に前に出す",
                "背中をまっすぐ保ちながら移動",
                "前後左右に移動できる"
            ],
            commonMistakes: ["膝が床につく", "腰が高すぎる"],
            tips: ["体幹の安定化に最適", "クロールは小刻みに"],
            breathing: "リズミカルに自然呼吸",
            youtubeSearchQuery: "ベアクロール エクササイズ",
            icon: "figure.run"
        ),
        ExerciseInfo(
            id: "step_up", name: "ステップアップ", nameEn: "Step Up",
            category: .fullBody, primaryMuscles: ["大腿四頭筋", "大殿筋"], secondaryMuscles: ["体幹", "腓腹筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 45,
            instructions: [
                "段差や椅子の前に立つ（高さ20〜30cm）",
                "片足を上げて体重を移す",
                "立ち上がって体を真っ直ぐに",
                "反対の足を下ろして元に戻す"
            ],
            commonMistakes: ["前かがみになる", "段差が高すぎる"],
            tips: ["椅子や階段でOK", "膝に負担がない範囲で"],
            breathing: "上がるときに吐く、下がるときに吸う",
            youtubeSearchQuery: "ステップアップ エクササイズ",
            icon: "figure.step.training"
        ),

        // ========== NEW ADDITIONS ==========
        // ========== BODYWEIGHT CHEST ==========
        ExerciseInfo(
            id: "decline_pushup", name: "デクラインプッシュアップ", nameEn: "Decline Push Up",
            category: .chest, primaryMuscles: ["大胸筋上部"], secondaryMuscles: ["三角筋前部", "上腕三頭筋"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 60,
            instructions: [
                "足を椅子やベンチに乗せ、手を床につく",
                "体を一直線に保つ",
                "肘を曲げて胸を床に近づける",
                "押して元の姿勢に戻す"
            ],
            commonMistakes: ["腰が落ちる", "肩をすくめる"],
            tips: ["足が高いほど大胸筋上部に効く", "通常のプッシュアップより難度高め"],
            breathing: "下ろすときに吸う、上げるときに吐く",
            youtubeSearchQuery: "デクラインプッシュアップ やり方",
            icon: "figure.strengthtraining.traditional"
        ),
        ExerciseInfo(
            id: "incline_pushup", name: "インクラインプッシュアップ", nameEn: "Incline Push Up",
            category: .chest, primaryMuscles: ["大胸筋下部"], secondaryMuscles: ["三角筋前部", "上腕三頭筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 60,
            instructions: [
                "テーブルや椅子に手をつく（高めにする）",
                "体を一直線に保つ",
                "胸を台に近づける",
                "押して元に戻す"
            ],
            commonMistakes: ["腰が落ちる", "肘が外に開く"],
            tips: ["プッシュアップが難しい初心者に最適", "台が高いほど楽になる"],
            breathing: "下ろすときに吸う、上げるときに吐く",
            youtubeSearchQuery: "インクラインプッシュアップ 初心者",
            icon: "figure.strengthtraining.traditional"
        ),
        ExerciseInfo(
            id: "knee_pushup", name: "膝つきプッシュアップ", nameEn: "Knee Push Up",
            category: .chest, primaryMuscles: ["大胸筋"], secondaryMuscles: ["三角筋前部", "上腕三頭筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 45,
            instructions: [
                "膝をついた状態で手を肩幅に置く",
                "膝から頭まで一直線に保つ",
                "胸を床に近づける",
                "押して元に戻す"
            ],
            commonMistakes: ["お尻が上がる", "腰が落ちる"],
            tips: ["通常のプッシュアップへの入門", "フォームを完璧に習得してから進む"],
            breathing: "下ろすときに吸う、上げるときに吐く",
            youtubeSearchQuery: "膝つきプッシュアップ 初心者",
            icon: "figure.strengthtraining.traditional"
        ),
        ExerciseInfo(
            id: "spiderman_pushup", name: "スパイダーマンプッシュアップ", nameEn: "Spiderman Push Up",
            category: .chest, primaryMuscles: ["大胸筋", "腹斜筋"], secondaryMuscles: ["三角筋前部", "上腕三頭筋", "体幹"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 60,
            instructions: [
                "通常のプッシュアップの姿勢から開始",
                "体を下ろしながら片膝を同側の肘に引き寄せる",
                "元の姿勢に戻し、反対側も同様に",
                "交互に繰り返す"
            ],
            commonMistakes: ["腰が落ちる", "膝の動きが遅い"],
            tips: ["体幹と胸を同時に鍛える", "コア強化にも効果的"],
            breathing: "下ろすときに吸う、上げるときに吐く",
            youtubeSearchQuery: "スパイダーマンプッシュアップ やり方",
            icon: "figure.strengthtraining.traditional"
        ),
        ExerciseInfo(
            id: "typewriter_pushup", name: "タイプライタープッシュアップ", nameEn: "Typewriter Push Up",
            category: .chest, primaryMuscles: ["大胸筋"], secondaryMuscles: ["上腕三頭筋", "三角筋前部"],
            difficulty: .advanced, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 6, defaultRestSeconds: 90,
            instructions: [
                "ワイドプッシュアップの姿勢から開始",
                "体を下ろしたまま左右に移動する",
                "タイプライターのキャリッジのように横に動く",
                "片側に移動後、反対側へ"
            ],
            commonMistakes: ["腰が落ちる", "動きが雑"],
            tips: ["上級者向けの大胸筋トレ", "片腕プッシュアップへの準備"],
            breathing: "横移動中は自然に呼吸",
            youtubeSearchQuery: "タイプライタープッシュアップ 上級",
            icon: "figure.strengthtraining.traditional"
        ),
        ExerciseInfo(
            id: "clap_pushup", name: "クラッププッシュアップ", nameEn: "Clap Push Up",
            category: .chest, primaryMuscles: ["大胸筋"], secondaryMuscles: ["三角筋前部", "上腕三頭筋"],
            difficulty: .advanced, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 8, defaultRestSeconds: 90,
            instructions: [
                "通常のプッシュアップの姿勢から開始",
                "爆発的に床を押し上げる",
                "空中で手を叩く",
                "着地して次のレップへ"
            ],
            commonMistakes: ["着地が硬い", "高さが不十分"],
            tips: ["爆発的筋力（パワー）を鍛える", "着地は指先から柔らかく"],
            breathing: "押し上げるときに吐く",
            youtubeSearchQuery: "クラッププッシュアップ プライオ",
            icon: "figure.strengthtraining.traditional"
        ),

        // ========== BODYWEIGHT BACK ==========
        ExerciseInfo(
            id: "table_row", name: "テーブルロー", nameEn: "Table Row",
            category: .back, primaryMuscles: ["広背筋", "僧帽筋"], secondaryMuscles: ["上腕二頭筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 60,
            instructions: [
                "テーブルの下に仰向けに入る",
                "テーブルの縁を握る",
                "体を一直線に保ち、胸をテーブルに引き寄せる",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["腰が落ちる", "腕だけで引く"],
            tips: ["懸垂ができない人に最適", "テーブルの代わりにバーでもOK"],
            breathing: "引くときに吐く、下げるときに吸う",
            youtubeSearchQuery: "テーブルロー 自重 背中",
            icon: "figure.pull"
        ),
        ExerciseInfo(
            id: "back_extension", name: "バックエクステンション", nameEn: "Back Extension",
            category: .back, primaryMuscles: ["脊柱起立筋"], secondaryMuscles: ["大殿筋", "ハムストリングス"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 45,
            instructions: [
                "うつ伏せになり、手を頭の後ろに組む",
                "上体をゆっくり持ち上げる",
                "最上部で1秒キープ",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["反動を使う", "首を引っ張る"],
            tips: ["腰の強化と安定化に効果的", "スーパーマンより動作が小さい"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "バックエクステンション 自重 腰",
            icon: "figure.archery"
        ),
        ExerciseInfo(
            id: "prone_yt_raise", name: "YTレイズ", nameEn: "Y-T Raise",
            category: .back, primaryMuscles: ["僧帽筋下部", "三角筋後部"], secondaryMuscles: ["菱形筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 45,
            instructions: [
                "うつ伏せになり、両腕をY字に上げる",
                "次に腕をT字（横）に広げて上げる",
                "各ポジションで2秒キープ",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["肩をすくめる", "反動を使う"],
            tips: ["肩の後部と背中上部を鍛える", "姿勢改善に最適"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "YTレイズ 肩甲骨 体操",
            icon: "figure.arms.open"
        ),
        ExerciseInfo(
            id: "negative_pullup", name: "ネガティブプルアップ", nameEn: "Negative Pull Up",
            category: .back, primaryMuscles: ["広背筋", "大円筋"], secondaryMuscles: ["上腕二頭筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 5, defaultRestSeconds: 90,
            instructions: [
                "台を使って懸垂の最上位（顎がバーより上）からスタート",
                "5秒かけてゆっくり体を下ろす",
                "完全に伸ばした状態まで",
                "台を使って繰り返す"
            ],
            commonMistakes: ["下ろすのが速い", "体が揺れる"],
            tips: ["懸垂を練習するための最良の方法", "ゆっくり下ろすほど効果的"],
            breathing: "下ろしながら吸う",
            youtubeSearchQuery: "ネガティブプルアップ 懸垂 練習",
            icon: "figure.pull"
        ),
        ExerciseInfo(
            id: "arch_body_hold", name: "アーチボディホールド", nameEn: "Arch Body Hold",
            category: .back, primaryMuscles: ["脊柱起立筋", "大殿筋"], secondaryMuscles: ["ハムストリングス"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: 30, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 45,
            instructions: [
                "うつ伏せになり、両手を頭上に伸ばす",
                "腕・胸・脚を同時に床から持ち上げる",
                "バナナのような弓形をキープ",
                "30秒維持する"
            ],
            commonMistakes: ["頭を下げる", "腕と脚の高さが不均一"],
            tips: ["体操の基本姿勢", "背面の総合トレーニング"],
            breathing: "浅く自然に呼吸",
            youtubeSearchQuery: "アーチボディホールド 体操",
            icon: "figure.archery"
        ),

        // ========== BODYWEIGHT SHOULDERS ==========
        ExerciseInfo(
            id: "handstand_wall", name: "壁倒立", nameEn: "Wall Handstand",
            category: .shoulders, primaryMuscles: ["三角筋"], secondaryMuscles: ["上腕三頭筋", "体幹", "僧帽筋"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: 30, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "壁から30cm離れて手をつく",
                "足を壁に這わせて倒立姿勢へ",
                "体を一直線に保つ",
                "30秒キープ"
            ],
            commonMistakes: ["腰が反る", "肘が曲がる"],
            tips: ["肩の総合的な強化", "コアの安定性が重要"],
            breathing: "浅く自然に呼吸",
            youtubeSearchQuery: "壁倒立 やり方 初心者",
            icon: "figure.gymnastics"
        ),
        ExerciseInfo(
            id: "lateral_raise_bodyweight", name: "自重サイドレイズ（水筒）", nameEn: "Improvised Lateral Raise",
            category: .shoulders, primaryMuscles: ["三角筋中部"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 45,
            instructions: [
                "水入りのペットボトルを両手に持つ",
                "肘を少し曲げたまま横に持ち上げる",
                "肩の高さまで上げる",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["反動で上げる", "肩がすくむ"],
            tips: ["ダンベルなしでサイドレイズ", "1〜2Lのペットボトルが目安"],
            breathing: "上げるときに吐く",
            youtubeSearchQuery: "サイドレイズ ペットボトル 自宅",
            icon: "figure.arms.open"
        ),
        ExerciseInfo(
            id: "shoulder_tap_plank", name: "肩タッププランク", nameEn: "Shoulder Tap Plank",
            category: .shoulders, primaryMuscles: ["三角筋", "体幹"], secondaryMuscles: ["腹直筋", "大胸筋"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 16, defaultRestSeconds: 45,
            instructions: [
                "ハイプランク（プッシュアップ姿勢）から開始",
                "片手で反対側の肩をタッチ",
                "体が左右に揺れないように体幹に力を入れる",
                "左右交互に繰り返す"
            ],
            commonMistakes: ["腰が揺れる", "腰が落ちる"],
            tips: ["体幹と肩を同時に鍛える", "足を広げると安定しやすい"],
            breathing: "タッチするときに吐く",
            youtubeSearchQuery: "肩タッププランク 体幹",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "wall_angel", name: "ウォールエンジェル", nameEn: "Wall Angel",
            category: .shoulders, primaryMuscles: ["僧帽筋", "菱形筋", "三角筋後部"], secondaryMuscles: ["肩甲骨周辺"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 30,
            instructions: [
                "壁に背中・頭・腕をつけて立つ",
                "肘を90度に曲げてW字にする",
                "腕を頭上にゆっくり上げる",
                "壁から腕が離れないように戻す"
            ],
            commonMistakes: ["腕が壁から離れる", "腰が反る"],
            tips: ["姿勢改善の最強種目", "できない人は筋力・柔軟性不足のサイン"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "ウォールエンジェル 姿勢改善",
            icon: "figure.arms.open"
        ),
        ExerciseInfo(
            id: "prone_w_raise", name: "Wレイズ", nameEn: "Prone W Raise",
            category: .shoulders, primaryMuscles: ["三角筋後部", "僧帽筋中部"], secondaryMuscles: ["菱形筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 30,
            instructions: [
                "うつ伏せになり、腕をW字に構える",
                "肩甲骨を寄せながら腕を持ち上げる",
                "肘を高く保つ",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["首を上げすぎる", "腕が下がる"],
            tips: ["肩の後部を孤立して鍛える", "姿勢改善に効果的"],
            breathing: "上げるときに吐く",
            youtubeSearchQuery: "Wレイズ 三角筋後部 自重",
            icon: "figure.arms.open"
        ),

        // LEGS
        ExerciseInfo(
            id: "bulgarian_split_squat", name: "ブルガリアンスプリットスクワット", nameEn: "Bulgarian Split Squat",
            category: .legs, primaryMuscles: ["大腿四頭筋", "大殿筋"], secondaryMuscles: ["ハムストリングス", "体幹"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 60,
            instructions: [
                "ベンチの前に立ち、後ろの足をベンチの上に置く",
                "前足で体を支え、体幹をまっすぐ保つ",
                "前膝を90度に曲げて体を下ろす",
                "前足で押して元に戻す"
            ],
            commonMistakes: ["前膝がつま先より前に出すぎる", "体が前傾する"],
            tips: ["バランスが難しいので軽く始める", "片足ずつ交互に行う"],
            breathing: "下ろすときに吸う、戻るときに吐く",
            youtubeSearchQuery: "ブルガリアンスプリットスクワット やり方",
            icon: "figure.strengthtraining.functional"
        ),
        ExerciseInfo(
            id: "box_jump", name: "ボックスジャンプ", nameEn: "Box Jump",
            category: .legs, primaryMuscles: ["大腿四頭筋", "大殿筋"], secondaryMuscles: ["腓腹筋"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 8, defaultRestSeconds: 90,
            instructions: [
                "段差やボックスの前に立つ（高さ30〜50cm）",
                "膝を曲げて腕を振り下ろす",
                "爆発的にジャンプしてボックスの上に着地",
                "膝を緩めて衝撃を吸収し、完全に立つ"
            ],
            commonMistakes: ["着地が重い", "膝を伸ばしきる"],
            tips: ["パワートレーニング", "着地は静かに"],
            breathing: "ジャンプ前に吸う、着地時に吐く",
            youtubeSearchQuery: "ボックスジャンプ パワー",
            icon: "figure.mixed.cardio"
        ),
        ExerciseInfo(
            id: "hip_thrust", name: "ヒップスラスト", nameEn: "Hip Thrust",
            category: .legs, primaryMuscles: ["大殿筋"], secondaryMuscles: ["ハムストリングス"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 4, defaultReps: 15, defaultRestSeconds: 60,
            instructions: [
                "ベンチに背中を預け、膝を90度に曲げる",
                "お尻を締めて持ち上げ、肩〜膝が一直線に",
                "一番上で2秒キープ",
                "お尻を下ろすが床にはつけない"
            ],
            commonMistakes: ["腰で上げる", "上げきれていない"],
            tips: ["お尻に効く", "重りを載せると強度UP"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "ヒップスラスト お尻",
            icon: "figure.core.training"
        ),
        // SHOULDERS
        ExerciseInfo(
            id: "arnold_press", name: "アーノルドプレス", nameEn: "Arnold Press",
            category: .shoulders, primaryMuscles: ["三角筋"], secondaryMuscles: ["上腕三頭筋"],
            difficulty: .intermediate, equipment: .dumbbell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 60,
            instructions: [
                "椅子に座り、ダンベルを胸の前で握る（手のひらが自分を向く）",
                "肘を開きながら頭上にプレス",
                "手のひらが前に向くように回す",
                "逆の順路で元に戻す"
            ],
            commonMistakes: ["反動を使う", "腰を反らせる"],
            tips: ["三角筋全般に効く", "軽い重量で丁寧に"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "アーノルドプレス やり方",
            icon: "dumbbell.fill"
        ),
        ExerciseInfo(
            id: "face_pull", name: "フェイスプル", nameEn: "Face Pull",
            category: .shoulders, primaryMuscles: ["三角筋後部", "肩甲骨周辺"], secondaryMuscles: ["上腕二頭筋"],
            difficulty: .beginner, equipment: .band,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 45,
            instructions: [
                "ケーブルまたはバンドを顔の高さにセット",
                "両手を引いて顔の横まで引き寄せる",
                "肘を高く保ち、肩甲骨を寄せる",
                "ゆっくり戻す"
            ],
            commonMistakes: ["肘が下がる", "体が後ろに引ける"],
            tips: ["肩の健康に最適", "姿勢改善効果"],
            breathing: "引くときに吐く、戻すときに吸う",
            youtubeSearchQuery: "フェイスプル 肩甲骨",
            icon: "figure.arms.open"
        ),
        ExerciseInfo(
            id: "upright_row", name: "アップライトロー", nameEn: "Upright Row",
            category: .shoulders, primaryMuscles: ["三角筋", "僧帽筋"], secondaryMuscles: ["上腕二頭筋"],
            difficulty: .intermediate, equipment: .dumbbell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 60,
            instructions: [
                "ダンベルを体の前で握る",
                "肘を高く上げて、バーを鎖骨まで引き上げる",
                "肘が肩より高くなる位置で止める",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["反動を使う", "肩が痛む場合はやめる"],
            tips: ["肩に違和感がある人は避ける", "軽めの重量で"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "アップライトロー 肩",
            icon: "dumbbell.fill"
        ),
        // ========== BODYWEIGHT ARMS ==========
        ExerciseInfo(
            id: "chin_up_bodyweight", name: "チンアップ（自重）", nameEn: "Bodyweight Chin Up",
            category: .arms, primaryMuscles: ["上腕二頭筋"], secondaryMuscles: ["広背筋", "大円筋"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 8, defaultRestSeconds: 90,
            instructions: [
                "バーを逆手（手のひらが自分を向く）で肩幅で握る",
                "体をぶら下げた状態から開始",
                "顎をバーの上まで引き上げる",
                "ゆっくり元の位置に戻す"
            ],
            commonMistakes: ["反動を使う", "可動域が狭い"],
            tips: ["上腕二頭筋に強く効く", "プルアップよりやりやすい"],
            breathing: "上がるときに吐く、下がるときに吸う",
            youtubeSearchQuery: "チンアップ 上腕二頭筋 自重",
            icon: "figure.pull"
        ),
        ExerciseInfo(
            id: "tricep_dip_chair", name: "椅子ディップス", nameEn: "Chair Dips",
            category: .arms, primaryMuscles: ["上腕三頭筋"], secondaryMuscles: ["三角筋前部", "大胸筋下部"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 60,
            instructions: [
                "椅子の端に手をつき、脚は前に伸ばす",
                "肘を曲げて体をゆっくり下げる",
                "下腕が90度になるまで下ろす",
                "腕を伸ばして体を持ち上げる"
            ],
            commonMistakes: ["肩が前に出る", "下ろしすぎる"],
            tips: ["椅子1つでできる上腕三頭筋トレ", "膝を曲げると難度が下がる"],
            breathing: "下ろすときに吸う、上げるときに吐く",
            youtubeSearchQuery: "椅子ディップス 上腕三頭筋 自宅",
            icon: "figure.strengthtraining.traditional"
        ),
        ExerciseInfo(
            id: "bodyweight_curl_towel", name: "タオルカール", nameEn: "Towel Curl",
            category: .arms, primaryMuscles: ["上腕二頭筋"], secondaryMuscles: ["前腕"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 45,
            instructions: [
                "テーブルの下からタオルをかける",
                "タオルの両端を握り、肘を90度に曲げる",
                "上方向に引っ張りながら、テーブルで負荷を作る",
                "上腕二頭筋に力を入れてカール動作"
            ],
            commonMistakes: ["肘が動く", "負荷が弱すぎる"],
            tips: ["器具なしでカールの動きを練習", "テーブルを押し返す力で負荷調整"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "自重 上腕二頭筋 タオル",
            icon: "figure.strengthtraining.traditional"
        ),
        ExerciseInfo(
            id: "plank_to_downdog", name: "プランクtoダウンドッグ", nameEn: "Plank to Down Dog",
            category: .arms, primaryMuscles: ["上腕三頭筋", "三角筋"], secondaryMuscles: ["体幹", "ハムストリングス"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 45,
            instructions: [
                "プランク姿勢から開始",
                "お尻を高く上げてダウンドッグへ移行",
                "肘を少し曲げて肩に効かせる",
                "プランクに戻って繰り返す"
            ],
            commonMistakes: ["動きが速い", "肘が完全に伸びる"],
            tips: ["肩と腕をダイナミックに鍛える", "ヨガ的な動きでストレッチも兼ねる"],
            breathing: "お尻を上げるときに吸う、下げるときに吐く",
            youtubeSearchQuery: "プランク ダウンドッグ 自重",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "push_up_hold", name: "プッシュアップホールド", nameEn: "Push Up Hold",
            category: .arms, primaryMuscles: ["上腕三頭筋", "大胸筋"], secondaryMuscles: ["三角筋前部", "体幹"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: 30, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "プッシュアップを途中（肘90度）で止める",
                "その位置で30秒キープ",
                "体を一直線に保つ",
                "腕に意識を集中する"
            ],
            commonMistakes: ["腰が落ちる", "呼吸を止める"],
            tips: ["等尺性収縮で腕を強化", "初心者は膝をついてOK"],
            breathing: "浅く自然に呼吸し続ける",
            youtubeSearchQuery: "プッシュアップホールド アイソメトリック",
            icon: "figure.strengthtraining.traditional"
        ),

        // ARMS
        ExerciseInfo(
            id: "hammer_curl", name: "ハンマーカール", nameEn: "Hammer Curl",
            category: .arms, primaryMuscles: ["上腕二頭筋", "上腕筋"], secondaryMuscles: ["前腕"],
            difficulty: .beginner, equipment: .dumbbell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 45,
            instructions: [
                "ダンベルを体の横で握る（手のひらが内側を向く）",
                "肘を固定したまま肩まで持ち上げる",
                "親指側を上にするイメージ",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["肘が動く", "反動を使う"],
            tips: ["上腕筋（ブライアカル）に効く", "握力も強化"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "ハンマーカール やり方",
            icon: "dumbbell.fill"
        ),
        ExerciseInfo(
            id: "concentration_curl", name: "コンセントレーションカール", nameEn: "Concentration Curl",
            category: .arms, primaryMuscles: ["上腕二頭筋"], secondaryMuscles: ["前腕"],
            difficulty: .beginner, equipment: .dumbbell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 45,
            instructions: [
                "ベンチに座り、肘を内腿に預ける",
                "ダンベルを持ち、上腕を固定",
                "肘を支点にしてカール",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["体を動かす", "肘が動く"],
            tips: ["上腕二頭筋に集中", "ピーク収縮を意識"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "コンセントレーションカール",
            icon: "dumbbell.fill"
        ),
        ExerciseInfo(
            id: "skull_crusher", name: "スカルクラッシャー", nameEn: "Skull Crusher",
            category: .arms, primaryMuscles: ["上腕三頭筋"], secondaryMuscles: ["前腕"],
            difficulty: .intermediate, equipment: .dumbbell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 60,
            instructions: [
                "ベンチに仰向けになり、ダンベルを頭上に持つ",
                "肘を固定して、ダンベルを顔の横へ下ろす",
                "肘の角度90度で止める",
                "伸ばして元に戻す"
            ],
            commonMistakes: ["肘が動く", "下ろしすぎる"],
            tips: ["上腕三頭筋に集中", "軽めの重量で"],
            breathing: "下ろすときに吸う、伸ばすときに吐く",
            youtubeSearchQuery: "スカルクラッシャー 上腕三頭筋",
            icon: "dumbbell.fill"
        ),
        // ========== BODYWEIGHT LEGS ==========
        ExerciseInfo(
            id: "sumo_squat", name: "スモウスクワット", nameEn: "Sumo Squat",
            category: .legs, primaryMuscles: ["内転筋", "大殿筋", "大腿四頭筋"], secondaryMuscles: ["ハムストリングス"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 45,
            instructions: [
                "足を肩幅より広くし、つま先を大きく外に向ける",
                "胸を張り、お尻を後ろに引きながら深くしゃがむ",
                "太ももが床と平行になるまで",
                "踵で床を押して立ち上がる"
            ],
            commonMistakes: ["膝が内に入る", "前傾姿勢", "かかとが浮く"],
            tips: ["内腿に効果的", "つま先と膝を同じ方向に"],
            breathing: "下ろすときに吸う、上がるときに吐く",
            youtubeSearchQuery: "スモウスクワット 内転筋 自重",
            icon: "figure.strengthtraining.functional"
        ),
        ExerciseInfo(
            id: "pistol_squat_assist", name: "補助ありピストルスクワット", nameEn: "Assisted Pistol Squat",
            category: .legs, primaryMuscles: ["大腿四頭筋", "大殿筋"], secondaryMuscles: ["ハムストリングス", "体幹"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 6, defaultRestSeconds: 90,
            instructions: [
                "椅子や柱を軽く掴んで片足で立つ",
                "もう一方の脚を前に伸ばす",
                "片足だけでゆっくりしゃがむ",
                "踵で押して立ち上がる"
            ],
            commonMistakes: ["膝が内に入る", "体が前傾"],
            tips: ["ピストルスクワットへの移行種目", "バランスを鍛える"],
            breathing: "下ろすときに吸う、上がるときに吐く",
            youtubeSearchQuery: "補助あり ピストルスクワット 初心者",
            icon: "figure.strengthtraining.functional"
        ),
        ExerciseInfo(
            id: "reverse_lunge", name: "リバースランジ", nameEn: "Reverse Lunge",
            category: .legs, primaryMuscles: ["大腿四頭筋", "大殿筋"], secondaryMuscles: ["ハムストリングス", "体幹"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 60,
            instructions: [
                "直立姿勢から、片足を後ろに大きく踏み出す",
                "後ろ膝を床すれすれまで下げる",
                "前膝は90度に保つ",
                "後ろ足を元に戻す"
            ],
            commonMistakes: ["前膝がつま先より前に出る", "体が前傾"],
            tips: ["膝への負担が通常ランジより少ない", "バランスが取りやすい"],
            breathing: "下ろすときに吸う、戻るときに吐く",
            youtubeSearchQuery: "リバースランジ やり方 初心者",
            icon: "figure.step.training"
        ),
        ExerciseInfo(
            id: "lateral_lunge", name: "サイドランジ", nameEn: "Lateral Lunge",
            category: .legs, primaryMuscles: ["大腿四頭筋", "内転筋", "大殿筋"], secondaryMuscles: ["ハムストリングス"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 60,
            instructions: [
                "直立姿勢から片足を横に大きく踏み出す",
                "踏み出した足の膝を曲げて体を下げる",
                "反対の足はまっすぐ伸ばしたまま",
                "元に戻して反対側へ"
            ],
            commonMistakes: ["上体が前に倒れる", "膝が内に入る"],
            tips: ["内腿のストレッチにもなる", "歩幅を大きく取る"],
            breathing: "下ろすときに吸う、戻るときに吐く",
            youtubeSearchQuery: "サイドランジ 内転筋 自重",
            icon: "figure.step.training"
        ),
        ExerciseInfo(
            id: "curtsy_lunge", name: "カーツィーランジ", nameEn: "Curtsy Lunge",
            category: .legs, primaryMuscles: ["大殿筋中部", "大腿四頭筋"], secondaryMuscles: ["内転筋", "体幹"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 45,
            instructions: [
                "直立から右足を左足の後ろ・外側に踏み出す",
                "両膝を曲げてしゃがむ",
                "礼をするような動作",
                "元に戻して左右交互"
            ],
            commonMistakes: ["膝が内側に崩れる", "体が前傾"],
            tips: ["お尻の横を重点的に鍛える", "バランス強化にも"],
            breathing: "下ろすときに吸う、戻るときに吐く",
            youtubeSearchQuery: "カーツィーランジ お尻 自重",
            icon: "figure.step.training"
        ),
        ExerciseInfo(
            id: "donkey_kick", name: "ドンキーキック", nameEn: "Donkey Kick",
            category: .legs, primaryMuscles: ["大殿筋"], secondaryMuscles: ["ハムストリングス", "体幹"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 30,
            instructions: [
                "四つ這いの姿勢から開始",
                "片膝を曲げたまま、踵を天井に向けて蹴り上げる",
                "お尻を絞って最上位でキープ",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["腰が反る", "脚が横に流れる"],
            tips: ["大殿筋を孤立して鍛える", "腰は動かさない"],
            breathing: "蹴り上げるときに吐く",
            youtubeSearchQuery: "ドンキーキック お尻 自重",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "fire_hydrant", name: "ファイヤーハイドラント", nameEn: "Fire Hydrant",
            category: .legs, primaryMuscles: ["大殿筋中部"], secondaryMuscles: ["大殿筋", "体幹"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 30,
            instructions: [
                "四つ這いの姿勢から開始",
                "膝を90度に曲げたまま、側方に開く",
                "腰が傾かないように体幹に力を入れる",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["腰がねじれる", "膝が伸びる"],
            tips: ["お尻の横を効果的に鍛える", "通称：消火栓エクサ"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "ファイヤーハイドラント お尻 外側",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "standing_hip_abduction", name: "立ちヒップアブダクション", nameEn: "Standing Hip Abduction",
            category: .legs, primaryMuscles: ["大殿筋中部"], secondaryMuscles: ["大殿筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 20, defaultRestSeconds: 30,
            instructions: [
                "壁や椅子に片手を添えて立つ",
                "片脚を外側にゆっくり上げる",
                "体はまっすぐ保つ",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["体が傾く", "反動を使う"],
            tips: ["器具なしでお尻の横を鍛える", "高さより丁寧さを重視"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "立ち ヒップアブダクション 自重",
            icon: "figure.walk"
        ),

        // BACK
        ExerciseInfo(
            id: "chin_up", name: "チンアップ", nameEn: "Chin Up",
            category: .back, primaryMuscles: ["広背筋", "上腕二頭筋"], secondaryMuscles: ["大円筋"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 8, defaultRestSeconds: 120,
            instructions: [
                "バーを逆手（手のひらが自分を向く）で肩幅で握る",
                "体をぶら下げた状態から開始",
                "顎をバーの上まで引き上げる",
                "ゆっくり元の位置に戻す"
            ],
            commonMistakes: ["反動を使う", "可動域が狭い"],
            tips: ["上腕二頭筋にも強く効く", "プルアップよりやりやすい"],
            breathing: "上がるときに吐く、下がるときに吸う",
            youtubeSearchQuery: "チンアップ プルアップ 違い",
            icon: "figure.pull"
        ),
        ExerciseInfo(
            id: "pendlay_row", name: "ペンドレイロー", nameEn: "Pendlay Row",
            category: .back, primaryMuscles: ["広背筋", "僧帽筋"], secondaryMuscles: ["上腕二頭筋", "脊柱起立筋"],
            difficulty: .advanced, equipment: .barbell,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 5, defaultRestSeconds: 90,
            instructions: [
                "バーベルを握り、背中を水平に保つ",
                "膝を少し曲げ、体を前に倒す",
                "バーを胸の下に引き寄せる",
                "地面に下ろしてリセット"
            ],
            commonMistakes: ["背中が丸まる", "反動を使う"],
            tips: ["毎回地面に下ろす", "パワー系のローイング"],
            breathing: "引くときに吐く、下ろすときに吸う",
            youtubeSearchQuery: "ペンドレイロー フォーム",
            icon: "figure.strengthtraining.traditional"
        ),
        ExerciseInfo(
            id: "inverted_row", name: "インバーテッドロー", nameEn: "Inverted Row",
            category: .back, primaryMuscles: ["広背筋", "僧帽筋"], secondaryMuscles: ["上腕二頭筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 60,
            instructions: [
                "低いバーの下に入る（ベンチ・テーブルでも可）",
                "バーを握り、体を真っ直ぐに伸ばす",
                "胸をバーに引き寄せる",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["腰が落ちる", "可動域が狭い"],
            tips: ["懸垂の簡易版", "角度で強度調整"],
            breathing: "引くときに吐く、下げるときに吸う",
            youtubeSearchQuery: "インバーテッドロー 懸垂 代用",
            icon: "figure.pull"
        ),
        // ========== BODYWEIGHT CORE ==========
        ExerciseInfo(
            id: "ab_wheel_rollout", name: "ニーロールアウト", nameEn: "Knee Rollout (No Wheel)",
            category: .core, primaryMuscles: ["腹直筋", "腹横筋"], secondaryMuscles: ["体幹", "三角筋"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 60,
            instructions: [
                "四つ這いから手のひらを床につく",
                "腕を前に伸ばしながら上体を床に近づける",
                "腰が反らないように腹圧をかける",
                "腕で引いて元の位置に戻す"
            ],
            commonMistakes: ["腰が反る", "肘が曲がる"],
            tips: ["腹直筋を強力に鍛える", "腰痛がある人は浅く"],
            breathing: "伸ばすときに吸う、戻るときに吐く",
            youtubeSearchQuery: "ニーロールアウト 自重 体幹",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "tuck_crunch", name: "タッククランチ", nameEn: "Tuck Crunch",
            category: .core, primaryMuscles: ["腹直筋"], secondaryMuscles: ["腸腰筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 20, defaultRestSeconds: 30,
            instructions: [
                "仰向けになり、脚を持ち上げ膝を抱える",
                "膝と肘を近づけてクランチ",
                "脚を伸ばしてリセット",
                "繰り返す"
            ],
            commonMistakes: ["首を引っ張る", "反動を使う"],
            tips: ["腹部全体を収縮させる", "ゆっくり丁寧に"],
            breathing: "縮めるときに吐く、伸ばすときに吸う",
            youtubeSearchQuery: "タッククランチ 腹筋 自重",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "flutter_kick", name: "フラッタークック", nameEn: "Flutter Kick",
            category: .core, primaryMuscles: ["腹直筋下部", "腸腰筋"], secondaryMuscles: ["大腿四頭筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: 30, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 30,
            instructions: [
                "仰向けで手を腰の下に置く",
                "脚を床から30cm上げる",
                "交互に脚を小刻みに上下させる",
                "30秒継続"
            ],
            commonMistakes: ["腰が反る", "動きが大きすぎる"],
            tips: ["下腹部を集中的に鍛える", "腰が痛い場合は手を腰の下に"],
            breathing: "リズミカルに自然呼吸",
            youtubeSearchQuery: "フラッタークック 腹筋 下腹",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "scissor_kick", name: "シザーキック", nameEn: "Scissor Kick",
            category: .core, primaryMuscles: ["腹直筋下部", "腸腰筋"], secondaryMuscles: ["内転筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: 30, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 30,
            instructions: [
                "仰向けで脚を上げ、交差させる",
                "交互に交差を繰り返す",
                "腰は床につけたまま",
                "30秒継続"
            ],
            commonMistakes: ["腰が反る", "脚が高すぎる"],
            tips: ["下腹部と内転筋を同時に鍛える", "腰痛がある人は足を高めに"],
            breathing: "リズミカルに自然呼吸",
            youtubeSearchQuery: "シザーキック 腹筋 自重",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "plank_up_down", name: "プランクアップダウン", nameEn: "Plank Up Down",
            category: .core, primaryMuscles: ["腹直筋", "腹横筋", "三角筋"], secondaryMuscles: ["体幹"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 45,
            instructions: [
                "前腕プランクの姿勢から開始",
                "片手ずつ床について腕立て伏せの姿勢へ",
                "逆の順序で前腕プランクへ戻る",
                "手を変えて繰り返す"
            ],
            commonMistakes: ["腰が揺れる", "動きが速い"],
            tips: ["動的な体幹トレーニング", "ゆっくり行うほど難易度が増す"],
            breathing: "上がるときに吐く、下がるときに吸う",
            youtubeSearchQuery: "プランクアップダウン 体幹",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "v_up", name: "Vアップ", nameEn: "V Up",
            category: .core, primaryMuscles: ["腹直筋"], secondaryMuscles: ["腸腰筋", "大腿四頭筋"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 45,
            instructions: [
                "仰向けで腕と脚をまっすぐ伸ばす",
                "同時に上体と脚を持ち上げてV字を作る",
                "手と足が触れるくらい近づける",
                "ゆっくり下ろす"
            ],
            commonMistakes: ["反動を使う", "膝が曲がる"],
            tips: ["腹直筋の最強種目の一つ", "下ろすのをゆっくりに"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "Vアップ 腹筋 自重",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "toe_touch_crunch", name: "つま先タッチクランチ", nameEn: "Toe Touch Crunch",
            category: .core, primaryMuscles: ["腹直筋"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 20, defaultRestSeconds: 30,
            instructions: [
                "仰向けで脚を垂直に上げる",
                "上体を起こして両手でつま先を触る",
                "ゆっくり下ろす",
                "繰り返す"
            ],
            commonMistakes: ["首を引っ張る", "脚が倒れる"],
            tips: ["腹直筋上部に効く", "脚はまっすぐ上を向けたまま"],
            breathing: "上げるときに吐く",
            youtubeSearchQuery: "つま先タッチクランチ 腹筋",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "plank_hip_dip", name: "プランクヒップディップ", nameEn: "Plank Hip Dip",
            category: .core, primaryMuscles: ["腹斜筋"], secondaryMuscles: ["腹直筋", "腹横筋"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 20, defaultRestSeconds: 45,
            instructions: [
                "前腕プランクの姿勢から開始",
                "腰を左にひねって床に近づける",
                "中央に戻り、右も同様に",
                "リズミカルに交互に行う"
            ],
            commonMistakes: ["腰を落としすぎる", "肩が揺れる"],
            tips: ["腹斜筋を動的に鍛える", "ウエストの引き締めに効果的"],
            breathing: "ディップするときに吐く",
            youtubeSearchQuery: "プランクヒップディップ 腹斜筋",
            icon: "figure.core.training"
        ),

        // FULL BODY
        ExerciseInfo(
            id: "farmers_walk", name: "ファーマーズウォーク", nameEn: "Farmer's Walk",
            category: .fullBody, primaryMuscles: ["体幹", "僧帽筋", "前腕"], secondaryMuscles: ["脚"],
            difficulty: .beginner, equipment: .dumbbell,
            defaultDurationSeconds: 60, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "ダンベルを両手で持ち、体の横に下ろす",
                "背筋を伸ばし、肩を下げる",
                "決めた距離または時間歩く",
                "重りを静かに下ろす"
            ],
            commonMistakes: ["肩が上がる", "前かがみになる"],
            tips: ["握力・体幹・肩に効く", "できるだけ重く"],
            breathing: "浅く自然に呼吸",
            youtubeSearchQuery: "ファーマーズウォーク 握力",
            icon: "figure.walk"
        ),
        ExerciseInfo(
            id: "turkish_get_up", name: "ターキッシュゲットアップ", nameEn: "Turkish Get Up",
            category: .fullBody, primaryMuscles: ["体幹", "肩", "脚"], secondaryMuscles: ["全身"],
            difficulty: .advanced, equipment: .kettlebell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 3, defaultRestSeconds: 90,
            instructions: [
                "仰向けで重りを片手で頭上に持つ",
                "肘をついて体を起こす",
                "手をついてヒップレイズ",
                "膝をついて立ち上がる",
                "逆の順路で戻る"
            ],
            commonMistakes: ["重りがブレる", "目線が定まらない"],
            tips: ["全身の連動を鍛える", "軽い重量で練習から"],
            breathing: "動作に合わせて自然に",
            youtubeSearchQuery: "ターキッシュゲットアップ ケトルベル",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "plank_pushup", name: "プランクトゥプッシュアップ", nameEn: "Plank to Push Up",
            category: .core, primaryMuscles: ["腹直筋", "三角筋", "上腕三頭筋"], secondaryMuscles: ["体幹"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 8, defaultRestSeconds: 45,
            instructions: [
                "前腕プランクの姿勢から開始",
                "片手ずつ体を押し上げてハイプランク（プッシュアップの姿勢）に",
                "反対の手順で前腕プランクに戻る",
                "交互に開始手を変える"
            ],
            commonMistakes: ["腰が落ちる", "お尻が上がる"],
            tips: ["動的な体幹トレ", "肩も鍛えられる"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "プランクプッシュアップ 体幹",
            icon: "figure.strengthtraining.traditional"
        ),

        // ========== BODYWEIGHT ==========
        ExerciseInfo(
            id: "glute_bridge_march", name: "グルートブリッジマーチ", nameEn: "Glute Bridge March",
            category: .legs, primaryMuscles: ["大殿筋"], secondaryMuscles: ["ハムストリングス", "体幹"],
            difficulty: .beginner, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 20, defaultRestSeconds: 45,
            instructions: [
                "仰向けでヒップレイズの姿勢を取る",
                "膝を90度に曲げたまま、交互に片足を浮かす",
                "お尻の高さを保ちながらマーチング",
                "コントロールして動作を行う"
            ],
            commonMistakes: ["腰が反る", "お尻が下がる"],
            tips: ["大殿筋の安定化に効く", "ゆっくり丁寧に"],
            breathing: "自然にリズミカルに",
            youtubeSearchQuery: "グルートブリッジマーチ お尻",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "nordic_curl", name: "ノルディックカール", nameEn: "Nordic Curl",
            category: .legs, primaryMuscles: ["ハムストリングス"], secondaryMuscles: ["大殿筋", "体幹"],
            difficulty: .advanced, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 6, defaultRestSeconds: 90,
            instructions: [
                "膝を曲げてうつ伏せになり、足首を固定する",
                "体をまっすぐ保ち、ゆっくり前方に倒す",
                "ハムストリングスでコントロール",
                "手をついて戻り、次は自重で戻る"
            ],
            commonMistakes: ["腰が反る", "倒れ込む"],
            tips: ["最強のハムストリングストレ", "初心者は短いレンジから"],
            breathing: "倒すときに吸う、戻るときに吐く",
            youtubeSearchQuery: "ノルディックカール 初心者",
            icon: "figure.strengthtraining.functional"
        ),
        ExerciseInfo(
            id: "archer_pushup", name: "アーチャープッシュアップ", nameEn: "Archer Push Up",
            category: .chest, primaryMuscles: ["大胸筋"], secondaryMuscles: ["上腕三頭筋", "体幹"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 8, defaultRestSeconds: 60,
            instructions: [
                "片腕を伸ばし、反対の腕で体を支える",
                "伸ばした方の手は指先だけつける",
                "曲げた腕で体を下ろす",
                "押して元に戻し、交互に"
            ],
            commonMistakes: ["腰がねじれる", "可動域が狭い"],
            tips: ["ワンアームプッシュアップへのステップ", "左右のバランスが重要"],
            breathing: "下ろすときに吸う、上げるときに吐く",
            youtubeSearchQuery: "アーチャープッシュアップ やり方",
            icon: "figure.archery"
        ),
        ExerciseInfo(
            id: "pseudo_planche_pushup", name: "疑似プランシェプッシュアップ", nameEn: "Pseudo Planche Push Up",
            category: .chest, primaryMuscles: ["大胸筋", "三角筋前部"], secondaryMuscles: ["上腕三頭筋"],
            difficulty: .advanced, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 8, defaultRestSeconds: 90,
            instructions: [
                "手を腰の近くに置く（通常より20cm下）",
                "体を前に傾け、肩が手の前に来るように",
                "肘を曲げて下ろす",
                "押して元に戻す"
            ],
            commonMistakes: ["腰が落ちる", "手の位置が遠い"],
            tips: ["プランシェへのステップ", "肩に負荷がかかる"],
            breathing: "下ろすときに吸う、上げるときに吐く",
            youtubeSearchQuery: "疑似プランシェプッシュアップ",
            icon: "figure.strengthtraining.traditional"
        ),
        ExerciseInfo(
            id: "hollow_body_hold", name: "ホローボディホールド", nameEn: "Hollow Body Hold",
            category: .core, primaryMuscles: ["腹直筋", "腹斜筋"], secondaryMuscles: ["体幹"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: 30, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 45,
            instructions: [
                "仰向けで、手と脚を同時に上げる",
                "腰を床につけたまま、体がボート型になる",
                "30秒〜1分キープ",
                "首をリラックスさせる"
            ],
            commonMistakes: ["腰が反る", "首を持ち上げすぎる"],
            tips: ["体操の基本", "体幹の基礎力UP"],
            breathing: "浅く自然に",
            youtubeSearchQuery: "ホローボディホールド 体操",
            icon: "figure.core.training"
        ),
        ExerciseInfo(
            id: "l_sit", name: "Lシット", nameEn: "L-Sit",
            category: .core, primaryMuscles: ["腹直筋", "腸腰筋"], secondaryMuscles: ["上腕三頭筋", "三角筋"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: 20, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "椅子または床に座る",
                "両手を横について体を持ち上げる",
                "脚を床と平行に保つ",
                "20秒キープ"
            ],
            commonMistakes: ["肩が下がる", "脚が下がる"],
            tips: ["脚を曲げてOK", "コアの最終形態"],
            breathing: "浅く自然に",
            youtubeSearchQuery: "Lシット やり方 初心者",
            icon: "figure.mind.and.body"
        ),

        // ========== MACHINE ==========
        ExerciseInfo(
            id: "chest_press_machine", name: "チェストプレスマシン", nameEn: "Chest Press Machine",
            category: .chest, primaryMuscles: ["大胸筋"], secondaryMuscles: ["三角筋前部", "上腕三頭筋"],
            difficulty: .beginner, equipment: .machine,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 60,
            instructions: [
                "マシンの座席を調整し、ハンドルが胸の高さに",
                "背中をシートにつけ、足を床につける",
                "ハンドルを前に押し出す",
                "ゆっくり戻す"
            ],
            commonMistakes: ["肘をロックする", "反動を使う"],
            tips: ["ベンチプレスの代替", "初心者に安全"],
            breathing: "押すときに吐く、戻すときに吸う",
            youtubeSearchQuery: "チェストプレスマシン 使い方",
            icon: "gearshape.fill"
        ),
        ExerciseInfo(
            id: "pec_fly_machine", name: "ペックフライマシン", nameEn: "Pec Fly Machine",
            category: .chest, primaryMuscles: ["大胸筋"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .machine,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 60,
            instructions: [
                "座席を調整し、肘が肩の高さに",
                "前腕をパッドに預ける",
                "胸を意識して腕を閉じる",
                "ゆっくり戻す"
            ],
            commonMistakes: ["肩を使う", "反動を使う"],
            tips: ["大胸筋の収縮を意識", "軽めでOK"],
            breathing: "閉じるときに吐く、開くときに吸う",
            youtubeSearchQuery: "ペックフライマシン やり方",
            icon: "gearshape.fill"
        ),
        ExerciseInfo(
            id: "seated_row_machine", name: "シーテッドローマシン", nameEn: "Seated Row Machine",
            category: .back, primaryMuscles: ["広背筋", "僧帽筋"], secondaryMuscles: ["上腕二頭筋"],
            difficulty: .beginner, equipment: .machine,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 60,
            instructions: [
                "胸をパッドにつけ、足を固定",
                "ハンドルを握り、背中をまっすぐに",
                "肘を引いてハンドルを腹部に",
                "ゆっくり戻す"
            ],
            commonMistakes: ["体を引っ張る", "肩が前に出る"],
            tips: ["背中に集中", "肩甲骨を寄せる"],
            breathing: "引くときに吐く、戻すときに吸う",
            youtubeSearchQuery: "シーテッドロー マシン",
            icon: "gearshape.fill"
        ),
        ExerciseInfo(
            id: "leg_press_machine", name: "レッグプレスマシン", nameEn: "Leg Press Machine",
            category: .legs, primaryMuscles: ["大腿四頭筋", "大殿筋"], secondaryMuscles: ["ハムストリングス"],
            difficulty: .beginner, equipment: .machine,
            defaultDurationSeconds: nil, defaultSets: 4, defaultReps: 12, defaultRestSeconds: 90,
            instructions: [
                "背中をシートにつけ、足をプレートに置く",
                "足幅は肩幅、つま先はやや外向き",
                "膝を曲げてプレートを下ろす",
                "足で押して元に戻す"
            ],
            commonMistakes: ["膝が内に入る", "下ろしすぎる"],
            tips: ["スクワットの代替", "安全に重く挙げられる"],
            breathing: "下ろすときに吸う、押すときに吐く",
            youtubeSearchQuery: "レッグプレス マシン フォーム",
            icon: "gearshape.fill"
        ),
        ExerciseInfo(
            id: "hack_squat_machine", name: "ハックスクワットマシン", nameEn: "Hack Squat Machine",
            category: .legs, primaryMuscles: ["大腿四頭筋"], secondaryMuscles: ["大殿筋", "ハムストリングス"],
            difficulty: .intermediate, equipment: .machine,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 90,
            instructions: [
                "マシンのパッドに肩を預ける",
                "足をステップに置き、ラッチを外す",
                "深くしゃがみ、踵で押して戻る",
                "安全ストッパーに注意"
            ],
            commonMistakes: ["膝が前に出すぎる", "ラッチを忘れる"],
            tips: ["フリーウェイトより安全", "深い可動域を目指す"],
            breathing: "しゃがむときに吸う、戻るときに吐く",
            youtubeSearchQuery: "ハックスクワット マシン",
            icon: "gearshape.fill"
        ),
        ExerciseInfo(
            id: "leg_curl_machine", name: "レッグカールマシン", nameEn: "Leg Curl Machine",
            category: .legs, primaryMuscles: ["ハムストリングス"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .machine,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 60,
            instructions: [
                "マシンにうつ伏せになり、足首をローラーに",
                "太ももを固定し、パッドを握る",
                "かかとをお尻に引き寄せる",
                "ゆっくり戻す"
            ],
            commonMistakes: ["腰が浮く", "反動を使う"],
            tips: ["ハムストリングスを孤立して鍛える", "コントロールが重要"],
            breathing: "曲げるときに吐く、戻すときに吸う",
            youtubeSearchQuery: "レッグカール マシン やり方",
            icon: "gearshape.fill"
        ),
        ExerciseInfo(
            id: "leg_extension_machine", name: "レッグエクステンションマシン", nameEn: "Leg Extension Machine",
            category: .legs, primaryMuscles: ["大腿四頭筋"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .machine,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 60,
            instructions: [
                "座席を調整し、膝が軸に沿うように",
                "足首をパッドに預ける",
                "脚をまっすぐ伸ばす",
                "ゆっくり戻す"
            ],
            commonMistakes: ["反動で伸ばす", "完全にロックする"],
            tips: ["膝の健康には注意", "軽めの重量で高回数"],
            breathing: "伸ばすときに吐く、戻すときに吸う",
            youtubeSearchQuery: "レッグエクステンション マシン",
            icon: "gearshape.fill"
        ),
        ExerciseInfo(
            id: "cable_crossover", name: "ケーブルクロスオーバー", nameEn: "Cable Crossover",
            category: .chest, primaryMuscles: ["大胸筋"], secondaryMuscles: ["三角筋前部"],
            difficulty: .intermediate, equipment: .machine,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 60,
            instructions: [
                "ケーブルを肩の高さにセット",
                "片足を前に出し、体を少し前に",
                "胸を意識して腕を前に交差させる",
                "ゆっくり戻す"
            ],
            commonMistakes: ["肩を使う", "反動を使う"],
            tips: ["胸のラインに沿わせる", "軽めで丁寧に"],
            breathing: "前に出すときに吐く、戻すときに吸う",
            youtubeSearchQuery: "ケーブルクロスオーバー 胸",
            icon: "gearshape.fill"
        ),
        ExerciseInfo(
            id: "smith_machine_squat", name: "スミスマシンスクワット", nameEn: "Smith Machine Squat",
            category: .legs, primaryMuscles: ["大腿四頭筋", "大殿筋"], secondaryMuscles: ["ハムストリングス"],
            difficulty: .intermediate, equipment: .machine,
            defaultDurationSeconds: nil, defaultSets: 4, defaultReps: 10, defaultRestSeconds: 90,
            instructions: [
                "バーを肩に置き、安全ストッパーを設定",
                "足を少し前に出す（バーは垂直に動く）",
                "深くしゃがみ、戻る",
                "スミスのガイドに沿って動く"
            ],
            commonMistakes: ["足が近すぎる", "ストッパーを設定しない"],
            tips: ["フリーウェイトより安全", "深さを重視"],
            breathing: "しゃがむときに吸う、戻るときに吐く",
            youtubeSearchQuery: "スミスマシン スクワット",
            icon: "gearshape.fill"
        ),

        // ========== BAND ==========
        ExerciseInfo(
            id: "band_pull_apart", name: "バンドプルアパート", nameEn: "Band Pull Apart",
            category: .shoulders, primaryMuscles: ["三角筋後部", "肩甲骨周辺"], secondaryMuscles: ["僧帽筋"],
            difficulty: .beginner, equipment: .band,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 20, defaultRestSeconds: 30,
            instructions: [
                "バンドを両手で肩幅で握る",
                "腕を前に伸ばしたまま、横に広げる",
                "肩甲骨を寄せる",
                "ゆっくり戻す"
            ],
            commonMistakes: ["肘が曲がる", "肩が上がる"],
            tips: ["姿勢改善に最適", "自宅でも簡単"],
            breathing: "広げるときに吐く、戻すときに吸う",
            youtubeSearchQuery: "バンドプルアパート 肩",
            icon: "rectangle.connected.to.line.below"
        ),
        ExerciseInfo(
            id: "band_dislocates", name: "バンドディスロケート", nameEn: "Band Dislocates",
            category: .flexibility, primaryMuscles: ["肩", "上腕二頭筋"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .band,
            defaultDurationSeconds: nil, defaultSets: 2, defaultReps: 15, defaultRestSeconds: 30,
            instructions: [
                "バンドを両手で広く握る",
                "腕をまっすぐ前に伸ばす",
                "頭上を越えて背後まで回す",
                "元の位置に戻す"
            ],
            commonMistakes: ["腕を曲げる", "無理に広げすぎる"],
            tips: ["肩の可動域拡大", "ウォームアップに"],
            breathing: "リズミカルに自然に",
            youtubeSearchQuery: "バンドディスロケート 肩 可動域",
            icon: "rectangle.connected.to.line.below"
        ),
        ExerciseInfo(
            id: "band_around_the_world", name: "バンドアラウンドザワールド", nameEn: "Band Around the World",
            category: .flexibility, primaryMuscles: ["肩"], secondaryMuscles: ["体幹"],
            difficulty: .beginner, equipment: .band,
            defaultDurationSeconds: nil, defaultSets: 2, defaultReps: 10, defaultRestSeconds: 30,
            instructions: [
                "バンドを両手で頭上に持つ",
                "体の周りを一周させる",
                "もう一周逆回り",
                "スムーズに動かす"
            ],
            commonMistakes: ["バンドを落とす", "無理な可動域"],
            tips: ["肩の周りの筋肉を温める", "肩こり解消"],
            breathing: "リズミカルに",
            youtubeSearchQuery: "バンドアラウンドザワールド",
            icon: "rectangle.connected.to.line.below"
        ),
        ExerciseInfo(
            id: "band_hip_abduction", name: "バンドヒップアブダクション", nameEn: "Band Hip Abduction",
            category: .legs, primaryMuscles: ["大殿筋中量"], secondaryMuscles: ["殿筋"],
            difficulty: .beginner, equipment: .band,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 20, defaultRestSeconds: 45,
            instructions: [
                "バンドを膝の上に巻く",
                "横向きに寝る",
                "上の膝を上げる（外転）",
                "ゆっくり戻す"
            ],
            commonMistakes: ["体がねじれる", "動きが速すぎる"],
            tips: ["お尻の横に効く", "ランニング派に必須"],
            breathing: "上げるときに吐く、下げるときに吸う",
            youtubeSearchQuery: "バンドヒップアブダクション 殿筋",
            icon: "rectangle.connected.to.line.below"
        ),
        ExerciseInfo(
            id: "band_clamshell", name: "バンドクラムシェル", nameEn: "Band Clamshell",
            category: .legs, primaryMuscles: ["大殿筋中量"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .band,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 20, defaultRestSeconds: 30,
            instructions: [
                "バンドを膝の上に巻き、横向きに寝る",
                "膝を90度に曲げる",
                "足はつけたまま、上の膝を開く",
                "ゆっくり戻す"
            ],
            commonMistakes: ["体が後ろに反る", "足が開く"],
            tips: ["殿筋の活性化に最適", "膝痛予防"],
            breathing: "自然にリズミカルに",
            youtubeSearchQuery: "クラムシェル バンド 殿筋",
            icon: "rectangle.connected.to.line.below"
        ),
        ExerciseInfo(
            id: "band_good_morning", name: "バンドグッドモーニング", nameEn: "Band Good Morning",
            category: .back, primaryMuscles: ["ハムストリングス", "脊柱起立筋"], secondaryMuscles: ["大殿筋"],
            difficulty: .beginner, equipment: .band,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 45,
            instructions: [
                "バンドを首の後ろにかける",
                "足幅肩幅で立つ",
                "ヒップヒンジで体を前に倒す",
                "お尻で戻る"
            ],
            commonMistakes: ["背中が丸まる", "膝が曲がりすぎる"],
            tips: ["朝のウォームアップに", "腰を守る"],
            breathing: "下がるときに吸う、戻るときに吐く",
            youtubeSearchQuery: "バンドグッドモーニング 腰",
            icon: "rectangle.connected.to.line.below"
        ),
        ExerciseInfo(
            id: "band_rows", name: "バンドロー", nameEn: "Band Row",
            category: .back, primaryMuscles: ["広背筋", "僧帽筋"], secondaryMuscles: ["上腕二頭筋"],
            difficulty: .beginner, equipment: .band,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 45,
            instructions: [
                "バンドをドアノブや柱に固定",
                "バンドを握り、腕を伸ばす",
                "肘を引いて体に近づける",
                "ゆっくり戻す"
            ],
            commonMistakes: ["体が後ろに引ける", "肩が前に出る"],
            tips: ["自宅で背中トレ", "シーテッドローの代替"],
            breathing: "引くときに吐く、戻すときに吸う",
            youtubeSearchQuery: "バンドロー 自宅 背中",
            icon: "rectangle.connected.to.line.below"
        ),

        // ========== KETTLEBELL ==========
        ExerciseInfo(
            id: "kb_goblet_squat", name: "ケトルベルゴブレットスクワット", nameEn: "Kettlebell Goblet Squat",
            category: .legs, primaryMuscles: ["大腿四頭筋", "大殿筋"], secondaryMuscles: ["体幹"],
            difficulty: .beginner, equipment: .kettlebell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 60,
            instructions: [
                "ケトルベルを胸の前でゴブレットホールド",
                "肘を体に近づける",
                "深くしゃがみ、お尻で押す",
                "胸を張ったまま"
            ],
            commonMistakes: ["前かがみになる", "肘が外に開く"],
            tips: ["初心者に優しい", "スクワットの入門に"],
            breathing: "しゃがむときに吸う、戻るときに吐く",
            youtubeSearchQuery: "ゴブレットスクワット ケトルベル",
            icon: "circle.circle.fill"
        ),
        ExerciseInfo(
            id: "kb_clean", name: "ケトルベルクリーン", nameEn: "Kettlebell Clean",
            category: .fullBody, primaryMuscles: ["殿筋", "ハムストリングス", "肩"], secondaryMuscles: ["体幹"],
            difficulty: .intermediate, equipment: .kettlebell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 8, defaultRestSeconds: 60,
            instructions: [
                "ケトルベルを片手で持つ",
                "ヒップスナップでケトルベルを肩に",
                "肘を近づけてラックポーズ",
                "自然に下ろす"
            ],
            commonMistakes: ["腕で持ち上げる", "ケトルベルが腕に当たる"],
            tips: ["スイングからのステップ", "ローテーションを覚える"],
            breathing: "下がるときに吸う、上げるときに短く吐く",
            youtubeSearchQuery: "ケトルベルクリーン やり方",
            icon: "circle.circle.fill"
        ),
        ExerciseInfo(
            id: "kb_snatch", name: "ケトルベルスナッチ", nameEn: "Kettlebell Snatch",
            category: .fullBody, primaryMuscles: ["殿筋", "ハムストリングス", "肩"], secondaryMuscles: ["全身"],
            difficulty: .advanced, equipment: .kettlebell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 8, defaultRestSeconds: 90,
            instructions: [
                "ケトルベルを片手で持つ",
                "ヒップスナップで頭上に振り上げる",
                "最後にパンチアウト（ローテーション）",
                "自然に下ろす"
            ],
            commonMistakes: ["腕で持ち上げる", "手首が痛い"],
            tips: ["最上級のKBエクササイズ", "クリーンから練習"],
            breathing: "下がるときに吸う、上げるときに短く吐く",
            youtubeSearchQuery: "ケトルベルスナッチ 初心者",
            icon: "circle.circle.fill"
        ),
        ExerciseInfo(
            id: "kb_figure8", name: "ケトルベルフィギュア8", nameEn: "Kettlebell Figure 8",
            category: .fullBody, primaryMuscles: ["体幹", "殿筋", "肩"], secondaryMuscles: ["握力"],
            difficulty: .intermediate, equipment: .kettlebell,
            defaultDurationSeconds: 45, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "脚を肩幅に開き、ケトルベルを片手で持つ",
                "脚の間を8の字に通す",
                "交互に手を変える",
                "体幹を安定させる"
            ],
            commonMistakes: ["腰がねじれる", "ケトルベルを落とす"],
            tips: ["コアの安定化に最適", "楽しい動き"],
            breathing: "リズミカルに自然に",
            youtubeSearchQuery: "ケトルベルフィギュア8",
            icon: "circle.circle.fill"
        ),
        ExerciseInfo(
            id: "kb_windmill", name: "ケトルベルウィンドミル", nameEn: "Kettlebell Windmill",
            category: .fullBody, primaryMuscles: ["体幹", "殿筋", "ハムストリングス"], secondaryMuscles: ["肩"],
            difficulty: .intermediate, equipment: .kettlebell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 6, defaultRestSeconds: 60,
            instructions: [
                "ケトルベルを頭上にラック",
                "足は45度開き、ケトルベル側の脚を外に",
                "ヒップヒンジで体を横に倒す",
                "自由な手でつま先に触れる"
            ],
            commonMistakes: ["腰が反る", "ケトルベルがブレる"],
            tips: ["体幹の柔軟性と強度", "軽い重量から"],
            breathing: "倒すときに吐く、戻るときに吸う",
            youtubeSearchQuery: "ケトルベルウィンドミル",
            icon: "circle.circle.fill"
        ),

        // ========== FLEXIBILITY ==========
        ExerciseInfo(
            id: "cat_cow", name: "キャットアンドカウ", nameEn: "Cat Cow Stretch",
            category: .flexibility, primaryMuscles: ["脊柱起立筋", "腹筋"], secondaryMuscles: ["肩"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 2, defaultReps: 15, defaultRestSeconds: 0,
            instructions: [
                "四つ這いの姿勢から開始",
                "息を吐きながら背中を丸める（キャット）",
                "息を吸いながら背中を反らす（カウ）",
                "スムーズに繰り返す"
            ],
            commonMistakes: ["首が緊張する", "動きが急"],
            tips: ["脊柱の可動性アップ", "朝のルーティンに"],
            breathing: "動作に合わせて深呼吸",
            youtubeSearchQuery: "キャットアンドカウ ストレッチ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "childs_pose", name: "チャイルドポーズ", nameEn: "Child's Pose",
            category: .flexibility, primaryMuscles: ["背中", "腰"], secondaryMuscles: ["肩", "お尻"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 60, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "四つ這いからお尻を踵に向かって下ろす",
                "腕を前に伸ばし、額を床につける",
                "背中をリラックスさせる",
                "深呼吸しながらキープ"
            ],
            commonMistakes: ["お尻が浮く", "息を止める"],
            tips: ["休息ポーズ", "腰の緊張を解く"],
            breathing: "深呼吸をゆっくり",
            youtubeSearchQuery: "チャイルドポーズ やり方",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "thread_the_needle", name: "スレッドザニードル", nameEn: "Thread the Needle",
            category: .flexibility, primaryMuscles: ["肩", "脊柱"], secondaryMuscles: ["首"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 2, defaultReps: 8, defaultRestSeconds: 0,
            instructions: [
                "四つ這いで右手を左側に通す",
                "右肩を床につけ、左手は前に伸ばす",
                "脊柱を捻る",
                "反対側も同様に"
            ],
            commonMistakes: ["腰が浮く", "肩が痛い場合は無理しない"],
            tips: ["脊柱のねじり", "肩の可動域拡大"],
            breathing: "捻るときに吐く",
            youtubeSearchQuery: "スレッドザニードル ヨガ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "pigeon_pose", name: "ピジョンポーズ", nameEn: "Pigeon Pose",
            category: .flexibility, primaryMuscles: ["殿筋", "股関節外旋筋"], secondaryMuscles: ["腰"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: 60, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "四つ這いから右膝を右手首の方へ",
                "右足を左側に置く",
                "左足を後ろに伸ばす",
                "体を前に倒してキープ"
            ],
            commonMistakes: ["無理に倒す", "膝が痛い場合はやめる"],
            tips: ["お尻のストレッチ", "ランナーに必須"],
            breathing: "リラックスして深呼吸",
            youtubeSearchQuery: "ピジョンポーズ お尻 ストレッチ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "hip_flexor_stretch", name: "腸腰筋ストレッチ", nameEn: "Hip Flexor Stretch",
            category: .flexibility, primaryMuscles: ["腸腰筋", "大腿四頭筋"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "片足を前に出しランジの姿勢",
                "後ろの膝を床につける",
                "体を前に押し出す",
                "後ろの足の付け根を伸ばす"
            ],
            commonMistakes: ["腰が反る", "前膝が内に入る"],
            tips: ["デスクワークの人に必須", "腰の緊張解消"],
            breathing: "リラックスして深呼吸",
            youtubeSearchQuery: "腸腰筋ストレッチ デスクワーク",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "hamstring_stretch", name: "ハムストリングスストレッチ", nameEn: "Hamstring Stretch",
            category: .flexibility, primaryMuscles: ["ハムストリングス"], secondaryMuscles: ["腰"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "座って片足を前に伸ばす",
                "膝はまっすぐ、つま先は上",
                "体を前に倒す",
                "膝裏の張りを感じる"
            ],
            commonMistakes: ["膝を曲げる", "無理に前に倒す"],
            tips: ["ランナーに必須", "腰を丸めない"],
            breathing: "リラックスして深呼吸",
            youtubeSearchQuery: "ハムストリングスストレッチ 座り",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "frog_stretch", name: "フロッグストレッチ", nameEn: "Frog Stretch",
            category: .flexibility, primaryMuscles: ["内転筋", "殿筋"], secondaryMuscles: [],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: 60, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "四つ這いから膝を広げる",
                "足首は外側、つま先は外",
                "肘を床につけ、お尻を後ろに",
                "内腿を伸ばす"
            ],
            commonMistakes: ["無理に広げすぎる", "膝が痛い"],
            tips: ["股関節の可動域拡大", "スクワットの深さUP"],
            breathing: "リラックスして深呼吸",
            youtubeSearchQuery: "フロッグストレッチ 股関節",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "thoracic_spine_rotation", name: "胸椎ローテーション", nameEn: "Thoracic Spine Rotation",
            category: .flexibility, primaryMuscles: ["胸椎", "脊柱"], secondaryMuscles: ["肩"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 2, defaultReps: 10, defaultRestSeconds: 0,
            instructions: [
                "四つ這いで片手を頭の後ろに",
                "その腕を天井に向けて開く",
                "胸椎を捻る",
                "反対側も同様に"
            ],
            commonMistakes: ["腰がねじれる", "肩が上がる"],
            tips: ["胸椎の可動性", "肩こり解消"],
            breathing: "捻るときに吐く、戻すときに吸う",
            youtubeSearchQuery: "胸椎ローテーション ストレッチ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "downward_dog", name: "ダウンドッグ", nameEn: "Downward Dog",
            category: .flexibility, primaryMuscles: ["ハムストリングス", "肩", "ふくらはぎ"], secondaryMuscles: ["背中"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 60, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "四つ這いからお尻を高く上げる",
                "足と手を床につけ、V字になる",
                "かかとを床に近づける",
                "首をリラックスさせる"
            ],
            commonMistakes: ["腰が反る", "かかとが浮く"],
            tips: ["ヨガの基本", "全身のストレッチ"],
            breathing: "リラックスして深呼吸",
            youtubeSearchQuery: "ダウンドッグ ヨガ 初心者",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "cobra_stretch", name: "コブラストレッチ", nameEn: "Cobra Stretch",
            category: .flexibility, primaryMuscles: ["腹筋", "腰"], secondaryMuscles: ["胸", "肩"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 30, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "うつ伏せで手を胸の横に置く",
                "胸を上げて背中を反らす",
                "腰をリラックスさせる",
                "肩を下げる"
            ],
            commonMistakes: ["腰が痛い", "肩が上がる"],
            tips: ["腹筋のストレッチ", "姿勢改善"],
            breathing: "リラックスして深呼吸",
            youtubeSearchQuery: "コブラストレッチ ヨガ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "quadruped_thoracic", name: "四つ這い胸椎ストレッチ", nameEn: "Quadruped Thoracic Stretch",
            category: .flexibility, primaryMuscles: ["胸椎"], secondaryMuscles: ["肩", "腰"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 2, defaultReps: 10, defaultRestSeconds: 0,
            instructions: [
                "四つ這いで片手を耳の横に",
                "肘を天井に向けて捻る",
                "腰は動かさない",
                "反対側も同様に"
            ],
            commonMistakes: ["腰が一緒に捻る", "首が緊張"],
            tips: ["胸椎を分離して動かす", "姿勢改善"],
            breathing: "捻るときに吐く、戻すときに吸う",
            youtubeSearchQuery: "四つ這い胸椎ストレッチ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "seated_spinal_twist", name: "座った脊柱捻り", nameEn: "Seated Spinal Twist",
            category: .flexibility, primaryMuscles: ["脊柱", "腹斜筋"], secondaryMuscles: ["腰"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "座って片足を外側に曲げる",
                "反対の肘を膝の外側に当てる",
                "体を後ろに捻る",
                "背筋を伸ばす"
            ],
            commonMistakes: ["腰が丸まる", "無理に捻る"],
            tips: ["脊柱のねじり", "消化促進"],
            breathing: "リラックスして深呼吸",
            youtubeSearchQuery: "座った脊柱捻り ストレッチ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "shoulder_dislocates", name: "肩ディスロケート", nameEn: "Shoulder Dislocates",
            category: .flexibility, primaryMuscles: ["肩"], secondaryMuscles: ["胸"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 2, defaultReps: 15, defaultRestSeconds: 0,
            instructions: [
                "タオルやベルトを両手で広く握る",
                "腕を前に伸ばす",
                "頭上を越えて背後まで回す",
                "元に戻す"
            ],
            commonMistakes: ["腕を曲げる", "無理に広げすぎる"],
            tips: ["肩の可動域拡大", "ウォームアップに"],
            breathing: "リズミカルに自然に",
            youtubeSearchQuery: "ショルダーディスロケート 可動域",
            icon: "figure.mind.and.body"
        ),

        // ========== SOCCER ==========
        ExerciseInfo(
            id: "soccer_ladder_drill", name: "ラダードリル", nameEn: "Ladder Drill",
            category: .soccer, primaryMuscles: ["脚全体", "敏捷性"], secondaryMuscles: ["心肺機能"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: 60, defaultSets: 4, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "ラダーを地面に置く",
                "片足ずつマスに入れる（ワンフットイン）",
                "または交互に（インアウト）",
                "素早く正確に動く"
            ],
            commonMistakes: ["リズムが乱れる", "踏み外す"],
            tips: ["サッカーの敏捷性向上", "最初はゆっくり正確に"],
            breathing: "リズムに合わせて自然に",
            youtubeSearchQuery: "サッカー ラダードリル",
            icon: "figure.soccer"
        ),
        ExerciseInfo(
            id: "soccer_box_jumps", name: "ボックスジャンプ（横）", nameEn: "Lateral Box Jump",
            category: .soccer, primaryMuscles: ["大腿四頭筋", "殿筋"], secondaryMuscles: ["体幹", "敏捷性"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 60,
            instructions: [
                "段差の横に立つ",
                "両足で横にジャンプして段差の上に着地",
                "着地は静かに、膝を緩める",
                "反対側にも同様に"
            ],
            commonMistakes: ["着地が重い", "膝が内に入る"],
            tips: ["横移動のパワー向上", "タックルの瞬発力に"],
            breathing: "ジャンプ前に吸う、着地で吐く",
            youtubeSearchQuery: "ラテラルボックスジャンプ サッカー",
            icon: "figure.soccer"
        ),
        ExerciseInfo(
            id: "soccer_single_leg_hops", name: "片足ホップ", nameEn: "Single Leg Hop",
            category: .soccer, primaryMuscles: ["殿筋", "大腿四頭筋", "腓腹筋"], secondaryMuscles: ["バランス", "体幹"],
            difficulty: .intermediate, equipment: .bodyweight,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 12, defaultRestSeconds: 45,
            instructions: [
                "片足で立ち、もう片方の脚を後ろに",
                "ホップ（片足ジャンプ）で前に進む",
                "着地は安定して、バランスを保つ",
                "一定のリズムで進む"
            ],
            commonMistakes: ["着地が不安定", "反動を使いすぎる"],
            tips: ["キックのパワー源", "膝の安定化に"],
            breathing: "リズミカルに自然に",
            youtubeSearchQuery: "片足ホップ サッカー パワー",
            icon: "figure.soccer"
        ),
        ExerciseInfo(
            id: "soccer_shuttle_run", name: "シャトルラン", nameEn: "Shuttle Run",
            category: .soccer, primaryMuscles: ["脚全体", "心肺機能"], secondaryMuscles: ["敏捷性"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: 30, defaultSets: 6, defaultReps: 1, defaultRestSeconds: 30,
            instructions: [
                "2つのマーカーを10m離して置く",
                "一方から另一方へ全力疾走",
                "折り返して戻る",
                "タイムを計測する"
            ],
            commonMistakes: ["最後のスパートが弱い", "立ち止まりすぎる"],
            tips: ["サッカーの持久力・瞬発力", "1対1の動きに似ている"],
            breathing: "全力時は自然に、休みは深呼吸",
            youtubeSearchQuery: "シャトルラン サッカー 練習",
            icon: "figure.soccer"
        ),
        ExerciseInfo(
            id: "soccer_ball_control", name: "ボールコントロールドリル", nameEn: "Ball Control Drill",
            category: .soccer, primaryMuscles: ["脚", "バランス", "協調性"], secondaryMuscles: ["敏捷性"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 120, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "ボールを小さくリフティング",
                "足裏、内側、外側、太ももを使う",
                "30秒ずつ部位を変える",
                "視線を上げて周囲を確認"
            ],
            commonMistakes: ["ボールが遠くなる", "視線が下がりすぎる"],
            tips: ["実技の基本", "毎日の習慣に"],
            breathing: "リラックスして自然に",
            youtubeSearchQuery: "サッカー リフティング ドリル",
            icon: "figure.soccer"
        ),
        ExerciseInfo(
            id: "soccer_wall_passes", name: "ウォールパス", nameEn: "Wall Passes",
            category: .soccer, primaryMuscles: ["脚", "反応速度"], secondaryMuscles: ["パッシング精度"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 180, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "壁に向かって1-2タッチでパス",
                "左右足交互に",
                "コントロールからのパスを連続",
                "リズムを一定に保つ"
            ],
            commonMistakes: ["ボールを壁に叩きつけすぎ", "コントロールが甘い"],
            tips: ["1人でできる練習", "パスの精度向上"],
            breathing: "リズミカルに自然に",
            youtubeSearchQuery: "サッカー ウォールパス 1人練習",
            icon: "figure.soccer"
        ),

        // ========== BASKETBALL ==========
        ExerciseInfo(
            id: "basketball_suicide_sprints", name: "スーサイドスプリント", nameEn: "Suicide Sprints",
            category: .basketball, primaryMuscles: ["脚", "心肺機能"], secondaryMuscles: ["敏捷性"],
            difficulty: .advanced, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 1, defaultRestSeconds: 90,
            instructions: [
                "バスケットコートを使用",
                "ベースライン→フリースローライン→ベースライン",
                "→ハーフコート→ベースライン→逆サイドライン",
                "折り返しを繰り返す"
            ],
            commonMistakes: ["最後のスプリントでヘロヘロ", "立ち止まりすぎる"],
            tips: ["バスケの定番練習", "精神力も鍛えられる"],
            breathing: "スプリント中は自然に、休みは深呼吸",
            youtubeSearchQuery: "スーサイド バスケ ランニング",
            icon: "figure.basketball"
        ),
        ExerciseInfo(
            id: "basketball_defensive_slides", name: "ディフェンススライド", nameEn: "Defensive Slide",
            category: .basketball, primaryMuscles: ["大腿四頭筋", "殿筋"], secondaryMuscles: ["体幹", "持久力"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 4, defaultReps: 1, defaultRestSeconds: 30,
            instructions: [
                "低い姿勢でスポーツスタンス",
                "横にステップ、足を交差させない",
                "コート幅分往復",
                "手はアクティブに動かす"
            ],
            commonMistakes: ["腰が上がる", "足を交差させる", "手が止まる"],
            tips: ["ディフェンスの基本", "実戦で必須"],
            breathing: "リズムに合わせて",
            youtubeSearchQuery: "ディフェンススライド バスケ",
            icon: "figure.basketball"
        ),
        ExerciseInfo(
            id: "basketball_layup_drill", name: "レイアップドリル", nameEn: "Layup Drill",
            category: .basketball, primaryMuscles: ["脚", "協調性"], secondaryMuscles: ["スピード"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 5, defaultRestSeconds: 60,
            instructions: [
                "ハーフコートからドリブルでレイアップ",
                "左右のフットワークを練習",
                "左から左足、右から右足で跳ぶ",
                "連続で10本決める"
            ],
            commonMistakes: ["フットワークがバラバラ", "ステップ数が多い"],
            tips: ["得点の基本", "毎日やるべき"],
            breathing: "自然にリズミカルに",
            youtubeSearchQuery: "レイアップ フットワーク 練習",
            icon: "figure.basketball"
        ),
        ExerciseInfo(
            id: "basketball_jumpshot_form", name: "ジャンプショットフォーム", nameEn: "Jump Shot Form",
            category: .basketball, primaryMuscles: ["全身", "協調性"], secondaryMuscles: ["肩", "脚"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 10, defaultRestSeconds: 30,
            instructions: [
                "ボールなしでフォーム練習",
                "ビートフォロースルーの形を作る",
                "一定のリズムで連続",
                "実際のリリースポイントをイメージ"
            ],
            commonMistakes: ["リズムがバラバラ", "肘が外に開く"],
            tips: [ "シュートの形を体に覚えさせる", "1日50回はやる"],
            breathing: "リラックスして自然に",
            youtubeSearchQuery: "ジャンプショット フォーム 練習",
            icon: "figure.basketball"
        ),
        ExerciseInfo(
            id: "basketball_box_drill", name: "ボックスアウトドリリル", nameEn: "Box Out Drill",
            category: .basketball, primaryMuscles: ["殿筋", "大腿四頭筋"], secondaryMuscles: ["体幹"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 6, defaultRestSeconds: 45,
            instructions: [
                "相手（假想）に接触して低い姿勢",
                "お尻を相手の太ももに当てる",
                "両手は広げてリバウンドポジション",
                "180度回転して追従"
            ],
            commonMistakes: ["背中でボックスアウト", "手が下がる"],
            tips: ["リバウンドは勝負", "相手に体を預ける"],
            breathing: "自然に",
            youtubeSearchQuery: "ボックスアウト バスケ 練習",
            icon: "figure.basketball"
        ),
        ExerciseInfo(
            id: "basketball_free_throws", name: "フリースロー練習", nameEn: "Free Throw Practice",
            category: .basketball, primaryMuscles: ["精神集中", "肩", "脚"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 10, defaultRestSeconds: 30,
            instructions: [
                "決まったルーティンでセット",
                "深呼吸してリラックス",
                "膝からの連動でシュート",
                "ビートフォロースルー"
            ],
            commonMistakes: ["ルーティンがバラバラ", "焦って投げる"],
            tips: [ "試合で確実に得点", "精神力も鍛える"],
            breathing: "リラックスした深呼吸",
            youtubeSearchQuery: "フリースロー 練習 ルーティン",
            icon: "figure.basketball"
        ),
        ExerciseInfo(
            id: "basketball_dribble_sprint", name: "ドリブルスプリント", nameEn: "Dribble Sprint",
            category: .basketball, primaryMuscles: ["脚", "協調性"], secondaryMuscles: ["持久力"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 6, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "コート全長をドリブルしながら疾走",
                "片手→両手→片手と切り替え",
                "コーナーでターン",
                "最後までスピード維持"
            ],
            commonMistakes: ["ボールを見すぎる", "ドリブルが乱れる"],
            tips: [ "試合スピードに近い練習", "1人でできる"],
            breathing: "自然にリズミカルに",
            youtubeSearchQuery: "ドリブルスプリント バスケ",
            icon: "figure.basketball"
        ),

        // ========== BASEBALL ==========
        ExerciseInfo(
            id: "baseball_throw_long", name: "ロングトス", nameEn: "Long Toss",
            category: .baseball, primaryMuscles: ["肩", "体幹", "脚"], secondaryMuscles: ["全身連動"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 15, defaultRestSeconds: 60,
            instructions: [
                "パートナーと60m以上離れる",
                "高く放物線を描いてボールを投げる",
                "段階的に距離を延ばす",
                "正しいスローイングフォームで"
            ],
            commonMistakes: ["無理な投球", "肘が痛い時は中止"],
            tips: [ "肩の耐久力向上", "遠投の練習"],
            breathing: "投げる前に息を吸って止める",
            youtubeSearchQuery: "ロングトス 野球 肩強化",
            icon: "figure.baseball"
        ),
        ExerciseInfo(
            id: "baseball_tee_batting", name: "ティーバッティング", nameEn: "Tee Batting",
            category: .baseball, primaryMuscles: ["全身", "手眼協調"], secondaryMuscles: ["体幹回転"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 20, defaultRestSeconds: 45,
            instructions: [
                "バッティングティーをセット",
                "ボールの中心を狙う",
                "フォームを意識してスイング",
                "高低・内外を変えて練習"
            ],
            commonMistakes: ["上体だけで振る", "目線が動く"],
            tips: [ "フォーム矯正に最適", "1日100スイング"],
            breathing: "スイング時に吐く",
            youtubeSearchQuery: "ティーバッティング 練習 フォーム",
            icon: "figure.baseball"
        ),
        ExerciseInfo(
            id: "baseball_swing_weighted", name: "ウェイトバットスイング", nameEn: "Weighted Bat Swing",
            category: .baseball, primaryMuscles: ["上肢", "体幹"], secondaryMuscles: ["手首", "前腕"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 60,
            instructions: [
                "重いバットまたはドーナツウェイト",
                "素振りを30-50回",
                "正しいフォームを維持",
                "通常のバットで素振りして違いを感じる"
            ],
            commonMistakes: ["フォームが崩れる", "怪我するほどの重量"],
            tips: [ "バットスピード向上", "実戦前の準備に"],
            breathing: "スイング時に吐く",
            youtubeSearchQuery: "ウェイトバット 素振り 練習",
            icon: "figure.baseball"
        ),
        ExerciseInfo(
            id: "baseball_agility_ladder", name: "野球用ラダードリル", nameEn: "Baseball Agility Ladder",
            category: .baseball, primaryMuscles: ["脚", "敏捷性"], secondaryMuscles: ["反応速度"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: 60, defaultSets: 4, defaultReps: 1, defaultRestSeconds: 45,
            instructions: [
                "ラダーを設置",
                "イカリ（左右交互）",
                "ヒップターン（前後左右）",
                "スプリントスタート"
            ],
            commonMistakes: ["リズムが乱れる", "踏み外す"],
            tips: [ "ベースランの敏捷性", "守備の反応に"],
            breathing: "リズミカルに自然に",
            youtubeSearchQuery: "野球 ラダードリル 守備",
            icon: "figure.baseball"
        ),
        ExerciseInfo(
            id: "baseball_sprint_base", name: "ベーススプリント", nameEn: "Base Sprint",
            category: .baseball, primaryMuscles: ["脚", "スピード"], secondaryMuscles: ["スタート加速"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 10, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "バッティングスタンスからスタート",
                "1塁まで全力疾走（27m）",
                "タッチを意識",
                "ベースを通過して減速"
            ],
            commonMistakes: ["スタートが遅い", "タッチが甘い"],
            tips: [ "試合の1塁到達タイム測定", "盗塁の基礎"],
            breathing: "スプリント時は自然に",
            youtubeSearchQuery: "ベースラン 野球 スプリント",
            icon: "figure.baseball"
        ),
        ExerciseInfo(
            id: "baseball_fielding_grounders", name: "ゴロ捕球練習", nameEn: "Fielding Grounders",
            category: .baseball, primaryMuscles: ["脚", "体幹", "手眼協調"], secondaryMuscles: ["柔軟性"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 120, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "レディーポジションから",
                "低い姿勢で横移動",
                "ボールの正面で捕球",
                "素早いスローイング"
            ],
            commonMistakes: ["腰が上がる", "横を向いたまま", "オールターム"],
            tips: [ "守備の基本", "毎日の反復が重要"],
            breathing: "自然にリズミカルに",
            youtubeSearchQuery: "ゴロ捕球 練習 守備",
            icon: "figure.baseball"
        ),
        ExerciseInfo(
            id: "baseball_rotator_cuff", name: "ローテーターカフ強化", nameEn: "Rotator Cuff Strengthening",
            category: .baseball, primaryMuscles: ["肩回り筋群", "三角筋後部"], secondaryMuscles: ["肩の安定性"],
            difficulty: .beginner, equipment: .band,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 20, defaultRestSeconds: 30,
            instructions: [
                "バンドをドアノブに固定",
                "外旋：肘を体に固定して外に開く",
                "内旋：反対側でも実施",
                "軽めの重量で高回数"
            ],
            commonMistakes: ["肘が離れる", "重すぎる負荷"],
            tips: [ "肩の怪我予防に必須", "投手は毎日やる"],
            breathing: "リラックスして自然に",
            youtubeSearchQuery: "ローテーターカフ 野球 肩",
            icon: "figure.baseball"
        ),

        // ========== FOOTBALL ==========
        ExerciseInfo(
            id: "football_40yd_sprint", name: "40ヤードスプリント", nameEn: "40 Yard Sprint",
            category: .football, primaryMuscles: ["脚", "スピード"], secondaryMuscles: ["加速力"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 6, defaultReps: 1, defaultRestSeconds: 120,
            instructions: [
                "3点スタンスまたは4点スタンス",
                "最初の3ステップで加速",
                "40ヤード（約36m）を全力疾走",
                "タイムを計測"
            ],
            commonMistakes: ["スタートでスリップ", "後半のスピード低下"],
            tips: [ "NFLのテスト項目", "毎週計測して記録"],
            breathing: "スプリント時は自然に",
            youtubeSearchQuery: "40ヤードダッシュ 練習",
            icon: "figure.american.football"
        ),
        ExerciseInfo(
            id: "football_sled_push", name: "スレッドプッシュ", nameEn: "Sled Push",
            category: .football, primaryMuscles: ["脚", "体幹", "パワー"], secondaryMuscles: ["心肺機能"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 20, defaultRestSeconds: 90,
            instructions: [
                "スレッドに45度で体を預ける",
                "低い姿勢を維持",
                "短いステップで爆発的に押す",
                "20mを目標"
            ],
            commonMistakes: ["腰が上がる", "長いステップ", "手で押しすぎる"],
            tips: [ "ラインの攻防に直結", "最強の下半身トレ"],
            breathing: "プッシュ時は息を止めてから吐く",
            youtubeSearchQuery: "スレッドプッシュ フットボール",
            icon: "figure.american.football"
        ),
        ExerciseInfo(
            id: "football_3cone_drill", name: "3コーンドリル", nameEn: "3 Cone Drill",
            category: .football, primaryMuscles: ["敏捷性", "方向転換"], secondaryMuscles: ["脚"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 1, defaultRestSeconds: 90,
            instructions: [
                "3つのコーンをL字型に5ヤード間隔で配置",
                "スタート→タッチ→戻る→タッチ→コーンを回る",
                "8の字にコーンを回りフィニッシュ",
                "タイムを計測"
            ],
            commonMistakes: ["滑る", "方向転換が遅い"],
            tips: [ "NFLのテスト項目", "方向転換の敏捷性"],
            breathing: "リズミカルに自然に",
            youtubeSearchQuery: "3コーンドリル Lドリル",
            icon: "figure.american.football"
        ),
        ExerciseInfo(
            id: "football_broad_jump", name: "立ち幅跳び", nameEn: "Broad Jump",
            category: .football, primaryMuscles: ["脚", "パワー", "バランス"], secondaryMuscles: [],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "両足肩幅でスタート",
                "素早く腰を落し、腕を振り下ろす",
                "両足で跳び、遠くに着地",
                "バランスを保つ"
            ],
            commonMistakes: ["後ろに転倒", "片足着地", "測定ラインを越えて歩く"],
            tips: [ "NFLのテスト項目", "下半身のパワー測定"],
            breathing: "跳ぶ前に息を吸って止め、着地で吐く",
            youtubeSearchQuery: "立ち幅跳び 練習 フォーム",
            icon: "figure.american.football"
        ),
        ExerciseInfo(
            id: "football_vertical_jump", name: "垂直跳び", nameEn: "Vertical Jump",
            category: .football, primaryMuscles: ["脚", "パワー"], secondaryMuscles: ["体幹"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "壁または測定器の前で立つ",
                "素早くしゃがみ、腕を振り下ろす",
                "垂直に高く跳び、手を伸ばす",
                "到達点を記録"
            ],
            commonMistakes: ["前に跳びすぎる", "腕を使わない"],
            tips: [ "NFLのテスト項目", "下半身の爆発力"],
            breathing: "跳ぶ前に息を吸って止める",
            youtubeSearchQuery: "垂直跳び 練習 測定",
            icon: "figure.american.football"
        ),
        ExerciseInfo(
            id: "football_shuttle", name: "5-10-5シャトル", nameEn: "5-10-5 Shuttle Run",
            category: .football, primaryMuscles: ["敏捷性", "加速"], secondaryMuscles: ["方向転換"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 1, defaultRestSeconds: 90,
            instructions: [
                "スタートラインに立つ",
                "5ヤード横移動→タッチ→戻る",
                "10ヤード反対方向→タッチ→戻る",
                "5ヤード最初の方向→フィニッシュ"
            ],
            commonMistakes: ["滑る", "タッチが遅い"],
            tips: [ "NFLのテスト項目", "横移動の敏捷性"],
            breathing: "スプリント時は自然に",
            youtubeSearchQuery: "5-10-5シャトル プロアジリティ",
            icon: "figure.american.football"
        ),
        ExerciseInfo(
            id: "football_bench_press", name: "ベンチプレス225lb", nameEn: "Bench Press 225lb Test",
            category: .football, primaryMuscles: ["大胸筋", "パワー"], secondaryMuscles: ["上腕三頭筋"],
            difficulty: .advanced, equipment: .barbell,
            defaultDurationSeconds: nil, defaultSets: 1, defaultReps: 1, defaultRestSeconds: 180,
            instructions: [
                "バーベルに102kg（225lb）をセット",
                "できるだけ多くのレップを目指す",
                "リズムを維持",
                "記録を競う"
            ],
            commonMistakes: [ "バウンス", "補助なしで無理"],
            tips: [ "NFLのテスト項目", "持久力とパワー"],
            breathing: "各レップで呼吸、息を止めすぎない",
            youtubeSearchQuery: "225ベンチ レップテスト NFL",
            icon: "figure.american.football"
        ),

        // ========== TENNIS ==========
        ExerciseInfo(
            id: "tennis_footwork_4cones", name: "4コーンフットワーク", nameEn: "4 Cone Footwork",
            category: .tennis, primaryMuscles: ["脚", "敏捷性"], secondaryMuscles: ["方向転換"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: 60, defaultSets: 5, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "4つのコーンを正方形に配置",
                "中心からスタート",
                "各コーンを順にタッチして戻る",
                "前後左右のパターンを変える"
            ],
            commonMistakes: [ "リズムが乱れる", "戻るのが遅い"],
            tips: [ "コートカバレッジの基礎", "実戦的な動き"],
            breathing: "リズミカルに自然に",
            youtubeSearchQuery: "テニス フットワーク 4コーン",
            icon: "figure.tennis"
        ),
        ExerciseInfo(
            id: "tennis_lateral_shuffle", name: "サイドシャッフル", nameEn: "Lateral Shuffle",
            category: .tennis, primaryMuscles: ["脚", "敏捷性"], secondaryMuscles: ["体幹"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 30, defaultSets: 6, defaultReps: 1, defaultRestSeconds: 30,
            instructions: [
                "ロープまたはラインをまたぐ形で",
                "低い姿勢で横にシャッフル",
                "足を交差させない",
                "素早いステップ"
            ],
            commonMistakes: [ "腰が上がる", "ステップが遅い"],
            tips: [ "サイドステップの基本", "リターン時の動き"],
            breathing: "リズミカルに自然に",
            youtubeSearchQuery: "テニス サイドステップ 練習",
            icon: "figure.tennis"
        ),
        ExerciseInfo(
            id: "tennis_medicine_rotation", name: "メディシンボールローテーション", nameEn: "Medicine Ball Rotation",
            category: .tennis, primaryMuscles: ["体幹", "回転力"], secondaryMuscles: ["肩"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 60,
            instructions: [
                "壁に向かって横向きに立つ",
                "メディシンボールまたは水筒を持つ",
                "体を捻って壁にボールを投げる",
                "反対側も実施"
            ],
            commonMistakes: [ "腕だけで投げる", "下半身が動かない"],
            tips: [ "ストロークの回転力向上", "サーブにも効果"],
            breathing: "投げる時に吐く",
            youtubeSearchQuery: "テニス メディシンボール トレーニング",
            icon: "figure.tennis"
        ),
        ExerciseInfo(
            id: "tennis_swing_practice", name: "スイングフォーム練習", nameEn: "Swing Form Practice",
            category: .tennis, primaryMuscles: ["全身", "フォーム"], secondaryMuscles: ["手眼協調"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 20, defaultRestSeconds: 30,
            instructions: [
                "シャドースイング（ボールなし）",
                "フォアハンド・バックハンド・サーブ",
                "ミラーを見てフォーム確認",
                "スローモーションで"
            ],
            commonMistakes: [ "ラケットが下がる", "体が開く"],
            tips: [ "フォームの定着に", "毎日50スイング"],
            breathing: "リラックスして自然に",
            youtubeSearchQuery: "テニス シャドースイング 練習",
            icon: "figure.tennis"
        ),
        ExerciseInfo(
            id: "tennis_split_step", name: "スプリットステップ練習", nameEn: "Split Step Practice",
            category: .tennis, primaryMuscles: ["脚", "反応"], secondaryMuscles: ["バランス"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 10, defaultRestSeconds: 30,
            instructions: [
                "軽くジャンプで両足を開く",
                "着地で即座に方向転換",
                "パートナーの合図で実施",
                "前後左右4方向"
            ],
            commonMistakes: [ "ステップが重い", "反応が遅い"],
            tips: [ "相手のショットに対応", "テニスの基本動作"],
            breathing: "リズミカルに自然に",
            youtubeSearchQuery: "テニス スプリットステップ",
            icon: "figure.tennis"
        ),
        ExerciseInfo(
            id: "tennis_serve_toss", name: "サーブトス練習", nameEn: "Serve Toss Practice",
            category: .tennis, primaryMuscles: ["肩", "協調性"], secondaryMuscles: ["集中力"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 15, defaultRestSeconds: 30,
            instructions: [
                "ボールのみをトスアップ",
                "同じ高さ・同じ位置に",
                "ラケットなしで練習",
                "連続で成功させる"
            ],
            commonMistakes: [ "トスが安定しない", "回転がかかる"],
            tips: [ "サープの基礎", "トスが大事"],
            breathing: "リラックスして",
            youtubeSearchQuery: "テニス サーブトス 練習",
            icon: "figure.tennis"
        ),
        ExerciseInfo(
            id: "tennis_wall_rally", name: "壁打ち", nameEn: "Wall Rally",
            category: .tennis, primaryMuscles: ["全身", "持久力"], secondaryMuscles: ["手眼協調"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: 300, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "壁に向かってラリー",
                "フォア・バック交互に",
                "コントロール重視",
                "連続回数を競う"
            ],
            commonMistakes: [ "ボールが乱れる", "力みすぎ"],
            tips: [ "1人でできる練習", "毎日の習慣に"],
            breathing: "リズミカルに自然に",
            youtubeSearchQuery: "テニス 壁打ち 練習",
            icon: "figure.tennis"
        ),

        // ========== TABLE TENNIS ==========
        ExerciseInfo(
            id: "tt_footwork_side", name: "卓球サイドステップ", nameEn: "Table Tennis Side Step",
            category: .tableTennis, primaryMuscles: ["脚", "敏捷性"], secondaryMuscles: ["体幹"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 60, defaultSets: 5, defaultReps: 1, defaultRestSeconds: 30,
            instructions: [
                "テーブルの端に立つ",
                "低い姿勢でサイドステップ",
                "ラケットの動きも合わせる",
                "素早く軽やかに"
            ],
            commonMistakes: [ "腰が上がる", "ステップが遅い"],
            tips: [ "卓球の命", "毎日練習"],
            breathing: "リズミカルに自然に",
            youtubeSearchQuery: "卓球 フットワーク サイドステップ",
            icon: "figure.table.tennis"
        ),
        ExerciseInfo(
            id: "tt_shadow_swing", name: "卓球素振り", nameEn: "Table Tennis Shadow Swing",
            category: .tableTennis, primaryMuscles: ["上肢", "体幹"], secondaryMuscles: ["協調性"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 30, defaultRestSeconds: 30,
            instructions: [
                "ボールなしでラケットを振る",
                "フォア・バック・ドライブ",
                "ミラーを見てフォーム確認",
                "体全体を使う"
            ],
            commonMistakes: [ "肘だけで振る", "体が動かない"],
            tips: [ "フォームの定着", "毎日100回"],
            breathing: "リラックスして自然に",
            youtubeSearchQuery: "卓球 素振り 練習",
            icon: "figure.table.tennis"
        ),
        ExerciseInfo(
            id: "tt_ghost_service", name: "ゴーストサービス", nameEn: "Ghost Service Practice",
            category: .tableTennis, primaryMuscles: ["手首", "指"], secondaryMuscles: ["集中力"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 5, defaultReps: 20, defaultRestSeconds: 45,
            instructions: [
                "テーブルに向かってサーブ",
                "様々な回転を変える",
                "フォアサイド・バックサイド",
                "2跳目の落ちる場所を狙う"
            ],
            commonMistakes: [ "回転が安定しない", "ネットミス"],
            tips: [ "得点の起点", "毎日30分"],
            breathing: "リラックスして",
            youtubeSearchQuery: "卓球 サーブ 練習",
            icon: "figure.table.tennis"
        ),
        ExerciseInfo(
            id: "tt_pushup_dumbbell", name: "プッシュアップダンベル", nameEn: "Push Up with Dumbbell",
            category: .tableTennis, primaryMuscles: [ "上腕三頭筋", "前腕"], secondaryMuscles: ["握力"],
            difficulty: .intermediate, equipment: .dumbbell,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 15, defaultRestSeconds: 45,
            instructions: [
                "ダンベルを両手で持つ",
                "床に片手ずつ置きながらプッシュアップ",
                "反対側でも実施",
                "コントロールして"
            ],
            commonMistakes: [ "フォームが崩れる", "ダンベルが重すぎる"],
            tips: [ "ラケット操作の基礎", "握力向上"],
            breathing: "下ろす時吸う、上げる時吐く",
            youtubeSearchQuery: "ダンベル プッシュアップ 卓球",
            icon: "figure.table.tennis"
        ),
        ExerciseInfo(
            id: "tt_reaction_ball", name: "反応ボールトレ", nameEn: "Reaction Ball Training",
            category: .tableTennis, primaryMuscles: [ "反応速度", "手眼協調"], secondaryMuscles: ["敏捷性"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: 60, defaultSets: 5, defaultReps: 1, defaultRestSeconds: 30,
            instructions: [
                "バウンドが不規則な反応ボールを使用",
                "壁に投げてバウンドを捕まえる",
                "素早い反応",
                "両手で"
            ],
            commonMistakes: [ "反応が遅い", "取り逃す"],
            tips: [ "反射神経向上", "守備に直結"],
            breathing: "リズミカルに自然に",
            youtubeSearchQuery: "反応ボール 練習 卓球",
            icon: "figure.table.tennis"
        ),
        ExerciseInfo(
            id: "tt_wrist_roll", name: "リストローラー", nameEn: "Wrist Roller",
            category: .tableTennis, primaryMuscles: ["前腕", "手首"], secondaryMuscles: ["握力"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 30,
            instructions: [
                "棒に紐と重りをつける",
                "手首だけで重りを巻き上げる",
                "表で巻いて裏で下ろす",
                "両方向で"
            ],
            commonMistakes: [ "肘を使う", "重りが重すぎる"],
            tips: [ "手首の強化", "卓球の必須"],
            breathing: "リラックスして",
            youtubeSearchQuery: "リストローラー 手首 強化",
            icon: "figure.table.tennis"
        ),
        ExerciseInfo(
            id: "tt_multiball", name: "マルチボール練習", nameEn: "Multiball Practice",
            category: .tableTennis, primaryMuscles: ["全身", "反応"], secondaryMuscles: ["心肺機能"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: 180, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 120,
            instructions: [
                "パートナーが連続でボールを出す",
                "フォア・バック連続",
                "スピードを上げていく",
                "休みなく打ち続ける"
            ],
            commonMistakes: [ "フォームが崩れる", "疲れて動けない"],
            tips: [ "実戦的練習", "パートナーが必要"],
            breathing: "リズミカルに",
            youtubeSearchQuery: "マルチボール 卓球 練習",
            icon: "figure.table.tennis"
        ),

        // ========== ARCHERY ==========
        ExerciseInfo(
            id: "archery_draw_hold", name: "ドローホールド", nameEn: "Draw Hold",
            category: .archery, primaryMuscles: ["背中", "肩"], secondaryMuscles: ["体幹"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 20, defaultSets: 5, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "バウなしでドローの姿勢",
                "リリース手を顎の横に",
                "20秒間キープ",
                "フォームを維持"
            ],
            commonMistakes: [ "肩が上がる", "体がブレる"],
            tips: [ "引きの強化", "姿勢の定着"],
            breathing: "リラックスして自然に",
            youtubeSearchQuery: "弓道 ドローホールド 練習",
            icon: "figure.archery"
        ),
        ExerciseInfo(
            id: "archery_bow_training", name: "重弓トレーニング", nameEn: "Heavy Bow Training",
            category: .archery, primaryMuscles: [ "背中", "肩", "前腕"], secondaryMuscles: ["握力"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 10, defaultRestSeconds: 90,
            instructions: [
                "実戦より10-20#重い弓を使用",
                "素引き（矢なし）でドロー",
                "軽く引いてフォーム確認",
                "無理せず行う"
            ],
            commonMistakes: [ "無理な重量", "フォームが崩れる"],
            tips: [ "引き力向上", "怪我に注意"],
            breathing: "リラックスして",
            youtubeSearchQuery: "重弓 練習 弓道",
            icon: "figure.archery"
        ),
        ExerciseInfo(
            id: "archery_stability_plank", name: "安定性プランク", nameEn: "Stability Plank",
            category: .archery, primaryMuscles: [ "体幹", "肩"], secondaryMuscles: ["背中"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 45,
            instructions: [
                "片手プランク（射法側）",
                "もう片方の手は前に伸ばす",
                "体が揺れないようにキープ",
                "反対側も"
            ],
            commonMistakes: [ "腰が落ちる", "体がねじれる"],
            tips: [ "射法の安定性", "コアの強化"],
            breathing: "浅く自然に",
            youtubeSearchQuery: "プランク 弓道 体幹",
            icon: "figure.archery"
        ),
        ExerciseInfo(
            id: "archery_band_draw", name: "バンドドロー", nameEn: "Band Draw",
            category: .archery, primaryMuscles: [ "背中", "肩"], secondaryMuscles: ["体幹"],
            difficulty: .beginner, equipment: .band,
            defaultDurationSeconds: nil, defaultSets: 4, defaultReps: 15, defaultRestSeconds: 45,
            instructions: [
                "バンドを弓のように持つ",
                "射法のフォームで引く",
                "アンカーポイントまで",
                "ゆっくり戻す"
            ],
            commonMistakes: [ "肘が下がる", "肩が上がる"],
            tips: [ "自宅でできる", "フォーム確認に"],
            breathing: "引く時吸う、戻す時吐く",
            youtubeSearchQuery: "バンド 弓道 練習",
            icon: "figure.archery"
        ),
        ExerciseInfo(
            id: "archery_balance_stand", name: "バランススタンド", nameEn: "Balance Stand",
            category: .archery, primaryMuscles: [ "脚", "体幹"], secondaryMuscles: ["バランス"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 60, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 30,
            instructions: [
                "片足で立つ（射法の足）",
                "もう片方の足を少し浮かす",
                "射法の姿勢をとる",
                "体が揺れないように"
            ],
            commonMistakes: [ "体が大きく揺れる", "無理な姿勢"],
            tips: [ "射法の安定性", "足腰強化"],
            breathing: "リラックスして",
            youtubeSearchQuery: "弓道 バランス 練習",
            icon: "figure.archery"
        ),
        ExerciseInfo(
            id: "archery_target_focus", name: "的集中トレ", nameEn: "Target Focus Training",
            category: .archery, primaryMuscles: ["精神集中", "眼筋"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 120, defaultSets: 3, defaultReps: 1, defaultRestSeconds: 60,
            instructions: [
                "的を見つめる",
                "一定の点に集中",
                "眨眼を最小限に",
                "呼吸を整える"
            ],
            commonMistakes: [ "目が泳ぐ", "眨眼が多い"],
            tips: [ "精神統一", "射法の基礎"],
            breathing: "深呼吸でリラックス",
            youtubeSearchQuery: "弓道 的集中 練習",
            icon: "figure.archery"
        ),

        // ========== SKI ==========
        ExerciseInfo(
            id: "ski_squat_hold", name: "スキースクワットホールド", nameEn: "Ski Squat Hold",
            category: .ski, primaryMuscles: [ "大腿四頭筋", "体幹"], secondaryMuscles: ["腓腹筋"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 60, defaultSets: 4, defaultReps: 1, defaultRestSeconds: 30,
            instructions: [
                "スキー姿勢でスクワット",
                "膝を90度に曲げる",
                "1分間キープ",
                "体幹をまっすぐ"
            ],
            commonMistakes: [ "腰が落ちる", "膝が内に入る"],
            tips: [ "ターンの基礎", "大腿の筋持久力"],
            breathing: "自然にリズミカルに",
            youtubeSearchQuery: "スキー スクワット 練習",
            icon: "figure.skiing.downhill"
        ),
        ExerciseInfo(
            id: "ski_lateral_jump", name: "ラテラルジャンプ", nameEn: "Lateral Jump",
            category: .ski, primaryMuscles: [ "脚", "バランス"], secondaryMuscles: ["体幹"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 4, defaultReps: 15, defaultRestSeconds: 60,
            instructions: [
                "片足で横にジャンプ",
                "着地は安定して",
                "反対足も実施",
                "コントロール"
            ],
            commonMistakes: [ "着地が不安定", "ジャンプが小さい"],
            tips: [ "ターンの練習", "エッジワーク"],
            breathing: "ジャンプ時は息を止め、着地で吐く",
            youtubeSearchQuery: "スキー ラテラル ジャンプ",
            icon: "figure.skiing.downhill"
        ),
        ExerciseInfo(
            id: "ski_balance_board", name: "バランスボード", nameEn: "Balance Board",
            category: .ski, primaryMuscles: [ "脚", "体幹", "バランス"], secondaryMuscles: [],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: 60, defaultSets: 4, defaultReps: 1, defaultRestSeconds: 45,
            instructions: [
                "バランスボードまたはクッションの上に",
                "片足または両足で立つ",
                "体幹を使ってバランス",
                "目線は前"
            ],
            commonMistakes: [ "体が大きく揺れる", "目線が下がる"],
            tips: [ "スキーのバランス", "コア強化"],
            breathing: "リラックスして",
            youtubeSearchQuery: "バランスボード スキー",
            icon: "figure.skiing.downhill"
        ),
        ExerciseInfo(
            id: "ski_leg_blaster", name: "レッグブラスター", nameEn: "Leg Blaster",
            category: .ski, primaryMuscles: [ "脚", "心肺機能"], secondaryMuscles: ["持久力"],
            difficulty: .advanced, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 20, defaultRestSeconds: 120,
            instructions: [
                "エアスクワット×20",
                "ランジ×10（各脚）",
                "ジャンプスクワット×10",
                "休みなしで連続"
            ],
            commonMistakes: [ "フォームが崩れる", "途中で止まる"],
            tips: [ "脚の強化", "スキーのスタミナ"],
            breathing: "リズムに合わせて",
            youtubeSearchQuery: "レッグブラスター スキー",
            icon: "figure.skiing.downhill"
        ),
        ExerciseInfo(
            id: "ski_core_rotation", name: "スキーコアローテーション", nameEn: "Ski Core Rotation",
            category: .ski, primaryMuscles: [ "体幹", "回転力"], secondaryMuscles: ["肩"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 3, defaultReps: 20, defaultRestSeconds: 45,
            instructions: [
                "スキー姿勢をとる",
                "体を左右に捻る",
                "腰は固定",
                "ターンをイメージ"
            ],
            commonMistakes: [ "腰も捻る", "動きが小さい"],
            tips: [ "ターンの体幹", "連動強化"],
            breathing: "捻る時に吐く",
            youtubeSearchQuery: "スキー 体幹 ローテーション",
            icon: "figure.skiing.downhill"
        ),
        ExerciseInfo(
            id: "ski_calf_raises", name: "スキー用カーフレイズ", nameEn: "Ski Calf Raise",
            category: .ski, primaryMuscles: [ "腓腹筋"], secondaryMuscles: ["足首"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: nil, defaultSets: 4, defaultReps: 25, defaultRestSeconds: 30,
            instructions: [
                "スキーブーツの角度をイメージ",
                "かかとを上げる",
                "最上点で2秒キープ",
                "前傾姿勢で"
            ],
            commonMistakes: [ "反動を使う", "キープが短い"],
            tips: [ "前傾の維持", "脚の疲れに対応"],
            breathing: "自然に",
            youtubeSearchQuery: "スキー カーフレイズ 練習",
            icon: "figure.skiing.downhill"
        ),

        // ========== EXTENDED FLEXIBILITY ==========
        ExerciseInfo(
            id: "flex_neck_stretch", name: "首ストレッチ", nameEn: "Neck Stretch",
            category: .flexibility, primaryMuscles: ["首", "僧帽筋"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 30, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "座って背筋を伸ばす",
                "首を横に傾ける",
                "前後にも動かす",
                "ゆっくり回す"
            ],
            commonMistakes: [ "無理に回す", "早すぎる"],
            tips: [ "肩こり解消", "毎日の習慣に"],
            breathing: "リラックスして",
            youtubeSearchQuery: "首ストレッチ 肩こり",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_wrist_flexor", name: "手首屈筋ストレッチ", nameEn: "Wrist Flexor Stretch",
            category: .flexibility, primaryMuscles: ["前腕屈筋"], secondaryMuscles: ["手首"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 30, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "腕を前に伸ばす",
                "手の甲を自分に向ける",
                "反対の手で引っ張る",
                "指も一緒に"
            ],
            commonMistakes: [ "無理に引く", "痛みを無視"],
            tips: [ "マウス・スマホ疲れに", "毎日数回"],
            breathing: "リラックスして",
            youtubeSearchQuery: "手首 ストレッチ 前腕",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_wrist_extensor", name: "手首伸筋ストレッチ", nameEn: "Wrist Extensor Stretch",
            category: .flexibility, primaryMuscles: ["前腕伸筋"], secondaryMuscles: ["手首"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 30, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "腕を前に伸ばす",
                "手のひらを自分に向ける",
                "反対の手で手の甲を引っ張る",
                "肘はまっすぐ"
            ],
            commonMistakes: [ "肘が曲がる", "無理に引く"],
            tips: [ "テニス肘予防", "PC作業の人に"],
            breathing: "リラックスして",
            youtubeSearchQuery: "手首 伸筋 ストレッチ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_hip_rotator", name: "股関節外旋ストレッチ", nameEn: "Hip External Rotator Stretch",
            category: .flexibility, primaryMuscles: ["殿筋", "外旋筋"], secondaryMuscles: ["腰"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "座って一脚を前に出す",
                "外旋させて足首を膝の上に",
                "体を前に倒す",
                "お尻を伸ばす"
            ],
            commonMistakes: [ "腰が丸まる", "無理に倒す"],
            tips: [ "お尻のストレッチ", "腰の疲れに"],
            breathing: "リラックスして深呼吸",
            youtubeSearchQuery: "股関節 外旋 ストレッチ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_quad_couch", name: "ソファー四頭筋ストレッチ", nameEn: "Couch Quad Stretch",
            category: .flexibility, primaryMuscles: ["大腿四頭筋"], secondaryMuscles: ["腰"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: 60, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "壁またはソファーの前で膝をつく",
                "膝を壁に近づけて体を後ろに",
                "四頭筋を伸ばす",
                "後ろに倒れない"
            ],
            commonMistakes: [ "腰が反る", "無理に倒す"],
            tips: [ "膝の健康に", "ランナーに"],
            breathing: "リラックスして",
            youtubeSearchQuery: "四頭筋 ストレッチ ソファー",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_tfl", name: "TFLストレッチ", nameEn: "TFL Stretch",
            category: .flexibility, primaryMuscles: ["大腿筋膜張筋"], secondaryMuscles: ["腸脛靭帯"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "横になり、上の脚を後ろに回す",
                "足首を手でつかむ",
                "腰を伸ばす",
                "反対側も"
            ],
            commonMistakes: [ "腰が浮く", "無理な姿勢"],
            tips: [ "ランナー膝予防", "腸脛靭帯のケア"],
            breathing: "リラックスして",
            youtubeSearchQuery: "TFLストレッチ 腸脛靭帯",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_ankle", name: "足首ストレッチ", nameEn: "Ankle Stretch",
            category: .flexibility, primaryMuscles: ["足首", "ふくらはぎ"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "壁に手をついて前脚を伸ばす",
                "かかとを床につける",
                "ふくらはぎを伸ばす",
                "深いランジでも"
            ],
            commonMistakes: [ "かかとが浮く", "無理に前に"],
            tips: [ "足首の可動域", "歩行の改善"],
            breathing: "リラックスして",
            youtubeSearchQuery: "足首 ストレッチ ふくらはぎ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_upper_trap", name: "上僧帽筋ストレッチ", nameEn: "Upper Trap Stretch",
            category: .flexibility, primaryMuscles: ["僧帽筋上部", "首"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 30, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "座って片手を頭の横に",
                "反対の耳を肩に近づける",
                "首側面を伸ばす",
                "反対側も"
            ],
            commonMistakes: [ "肩を上げる", "無理に倒す"],
            tips: [ "肩こり解消", "デスクワークの人に"],
            breathing: "リラックスして",
            youtubeSearchQuery: "僧帽筋 ストレッチ 首",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_pec_door", name: "ドアウェイ胸ストレッチ", nameEn: "Doorway Pec Stretch",
            category: .flexibility, primaryMuscles: ["大胸筋", "肩"], secondaryMuscles: [],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "ドア枠に両手を置く",
                "肘は90度",
                "体を前に出す",
                "胸を伸ばす"
            ],
            commonMistakes: [ "腰が反る", "無理に前に"],
            tips: [ "猫背改善", "肩の可動域拡大"],
            breathing: "リラックスして深呼吸",
            youtubeSearchQuery: "胸 ストレッチ ドア",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_scapular", name: "肩甲骨ストレッチ", nameEn: "Scapular Stretch",
            category: .flexibility, primaryMuscles: ["肩甲骨周辺"], secondaryMuscles: ["肩"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 30, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "片手を前に伸ばす",
                "反対の手で肘を抱える",
                "肩甲骨を広げる",
                "反対側も"
            ],
            commonMistakes: [ "無理に引く", "肩が上がる"],
            tips: [ "肩こり解消", "姿勢改善"],
            breathing: "リラックスして",
            youtubeSearchQuery: "肩甲骨 はがし ストレッチ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_cat_cow", name: "キャット＆カウ", nameEn: "Cat-Cow Stretch",
            category: .flexibility, primaryMuscles: ["脊柱", "腹筋", "背筋"], secondaryMuscles: ["肩"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "四つん這いになる",
                "吸うと背中を反らす（カウ）",
                "吐くと背中を丸める（キャット）",
                "ゆっくり呼吸に合わせて"
            ],
            commonMistakes: [ "動きが早い", "首が前に出る"],
            tips: [ "朝の目覚めに最適", "腰の可動域向上"],
            breathing: "吸うで反らす、吐くで丸める",
            youtubeSearchQuery: "キャットアンドカウ ストレッチ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_child_pose", name: "チャイルドポーズ", nameEn: "Child's Pose",
            category: .flexibility, primaryMuscles: ["背筋", "お尻", "肩"], secondaryMuscles: ["股関節"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 60, defaultSets: 1, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "ひざをつき、お尻をかかとに近づける",
                "両手を前に伸ばす",
                "額を床につける",
                "脇を閉じて背中を伸ばす"
            ],
            commonMistakes: [ "お尻が浮く", "呼吸を止める"],
            tips: [ "リラックス・回復に", "肩甲骨はがしにも"],
            breathing: "深くゆっくりと",
            youtubeSearchQuery: "チャイルドポーズ やり方",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_standing_forward_fold", name: "立位前屈", nameEn: "Standing Forward Fold",
            category: .flexibility, primaryMuscles: ["ハムストリング", "ふくらはぎ", "腰"], secondaryMuscles: ["背筋"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "両足を肩幅に開く",
                "背筋を伸ばしたまま前屈",
                "手を足元または床に置く",
                "首はリラックス"
            ],
            commonMistakes: [ "膝を伸ばしすぎる", "腰を丸める"],
            tips: [ "朝や運動後に", "ハムストリングの柔軟性向上"],
            breathing: "吐きながら前屈、吸って戻る",
            youtubeSearchQuery: "立位前屈 ストレッチ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_seated_spinal_twist", name: "座位脊柱ねじり", nameEn: "Seated Spinal Twist",
            category: .flexibility, primaryMuscles: ["脊柱", "脊柱起立筋", "腹斜筋"], secondaryMuscles: ["肩", "首"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "座って片足を反対膝の外側に",
                "体を脚側にねじる",
                "手を膝に当てて押す",
                "反対側も実施"
            ],
            commonMistakes: [ "腰が丸まる", "無理にねじる"],
            tips: [ "消化促進", "腰の張り解消"],
            breathing: "ねじる時に吐く",
            youtubeSearchQuery: "座位ねじり ストレッチ 腰",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_low_lunge_hip", name: "ローランジ・腰筋", nameEn: "Low Lunge Hip Flexor Stretch",
            category: .flexibility, primaryMuscles: ["腸腰筋", "大腿四頭筋"], secondaryMuscles: ["股関節"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "片膝をつき、もう片方を前に",
                "前の膝を90度に",
                "骨盤を前に押し出す",
                "反対側も実施"
            ],
            commonMistakes: [ "前の膝が内に入る", "腰が反りすぎる"],
            tips: [ "デスクワーク後に", "股関節前面の柔軟性"],
            breathing: "深くリラックスして",
            youtubeSearchQuery: "ローランジ 腰筋 ストレッチ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_pigeon", name: "ピジョンポーズ", nameEn: "Pigeon Pose",
            category: .flexibility, primaryMuscles: ["殿筋", "外旋筋"], secondaryMuscles: ["腰", "鼠径部"],
            difficulty: .intermediate, equipment: .none,
            defaultDurationSeconds: 60, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "四つん這いから片膝を手前に",
                "脚を斜め前に伸ばす",
                "もう片方の脚は後ろに伸ばす",
                "体を前に倒す"
            ],
            commonMistakes: [ "骨盤が傾く", "無理に前に倒す"],
            tips: [ "お尻の柔軟性向上", "ヨガベーシック"],
            breathing: "深くリラックスして",
            youtubeSearchQuery: "ピジョンポーズ ストレッチ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_butterfly", name: "バタフライストレッチ", nameEn: "Butterfly Stretch",
            category: .flexibility, primaryMuscles: ["内転筋", "股関節"], secondaryMuscles: ["腰"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "座って足の裏を合わせる",
                "かかとを股関節に近づける",
                "両手で足首を持つ",
                "背筋を伸ばして前屈"
            ],
            commonMistakes: [ "腰が丸まる", "無理に膝を押す"],
            tips: [ "内ももの柔軟性", "座り仕事後に"],
            breathing: "吐きながら前屈",
            youtubeSearchQuery: "バタフライストレッチ 股関節",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_standing_quad", name: "立位四頭筋ストレッチ", nameEn: "Standing Quad Stretch",
            category: .flexibility, primaryMuscles: ["大腿四頭筋"], secondaryMuscles: ["足首", "バランス"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 30, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "立って片足のかかとをお尻に近づける",
                "同じ側の手で足首をつかむ",
                "膝を真下に向ける",
                "反対側も実施"
            ],
            commonMistakes: [ "膝が外に開く", "体が前に傾く"],
            tips: [ "ランニング前後に", "壁を使ってバランス"],
            breathing: "リラックスして",
            youtubeSearchQuery: "立位 四頭筋 ストレッチ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_thread_needle", name: "スレッドザニードル", nameEn: "Thread the Needle",
            category: .flexibility, primaryMuscles: ["肩", "脊柱", "広背筋"], secondaryMuscles: ["首"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "四つん這いで片手を前に",
                "反対の手を脇の下に通す",
                "肩を床に近づける",
                "反対側も実施"
            ],
            commonMistakes: [ "お尻が浮く", "首が緊張する"],
            tips: [ "肩甲骨周辺のほぐし", "上半身のねじり"],
            breathing: "深くリラックスして",
            youtubeSearchQuery: "スレッドザニードル ストレッチ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_lat_wall", name: "壁広背筋ストレッチ", nameEn: "Lat Stretch on Wall",
            category: .flexibility, primaryMuscles: ["広背筋", "肩"], secondaryMuscles: ["側腹", "背筋"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "壁に両手を肩幅でつく",
                "腰を後ろに引いて背中を伸ばす",
                "脇を閉じたまま",
                "肩甲骨を広げる"
            ],
            commonMistakes: [ "肘が曲がる", "首が縮こまる"],
            tips: [ "背中全体の伸び", "デスクワーク後に"],
            breathing: "深くリラックスして",
            youtubeSearchQuery: "広背筋 壁 ストレッチ",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_side_body", name: "側屈サイドストレッチ", nameEn: "Side Body Stretch",
            category: .flexibility, primaryMuscles: ["腹斜筋", "腰方形筋", "広背筋"], secondaryMuscles: ["肩"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 30, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "立ってまたは座って",
                "片手を頭の上に伸ばす",
                "反対側に体を倒す",
                "反対側も実施"
            ],
            commonMistakes: [ "体が前後に傾く", "無理に倒す"],
            tips: [ "脇腹の伸び", "立位・座位どちらでもOK"],
            breathing: "吐きながら倒す",
            youtubeSearchQuery: "サイドストレッチ 脇腹",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_figure4", name: "フィギュア4・殿筋", nameEn: "Figure-4 Glute Stretch",
            category: .flexibility, primaryMuscles: ["殿筋", "外旋筋"], secondaryMuscles: [ "腰", "ハムストリング"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "座ってまたは仰向け",
                "片足の足首を反対膝の上に",
                "股関節を外旋させる",
                "体を前に倒すか膝を引き寄せる"
            ],
            commonMistakes: [ "腰が丸まる", "骨盤が傾く"],
            tips: [ "お尻の柔軟性", "座りっぱなし後に"],
            breathing: "リラックスして深呼吸",
            youtubeSearchQuery: "フィギュア4 ストレッチ 殿筋",
            icon: "figure.mind.and.body"
        ),
        ExerciseInfo(
            id: "flex_downward_dog", name: "ダウンドッグ", nameEn: "Downward Dog",
            category: .flexibility, primaryMuscles: ["ハムストリング", "ふくらはぎ", "肩"], secondaryMuscles: [ "背筋", "腕"],
            difficulty: .beginner, equipment: .none,
            defaultDurationSeconds: 45, defaultSets: 2, defaultReps: 1, defaultRestSeconds: 0,
            instructions: [
                "四つん這いから足を伸ばす",
                "お尻を天井に向ける",
                "かかとを床に近づける",
                "背中をまっすぐに"
            ],
            commonMistakes: [ "背中が丸まる", "首が縮こまる"],
            tips: [ "全身ストレッチ", "足のストレッチに"],
            breathing: "深くリラックスして",
            youtubeSearchQuery: "ダウンドッグ ヨガ ストレッチ",
            icon: "figure.mind.and.body"
        ),
    ]

    static func byCategory(_ cat: ExerciseCategory) -> [ExerciseInfo] {
        all.filter { $0.category == cat }
    }

    static func byDifficulty(_ d: WorkoutDifficulty) -> [ExerciseInfo] {
        all.filter { $0.difficulty == d }
    }

    static func byEquipment(_ e: ExerciseInfo.Equipment) -> [ExerciseInfo] {
        all.filter { $0.equipment == e }
    }

    static func search(_ query: String) -> [ExerciseInfo] {
        let q = query.lowercased()
        guard !q.isEmpty else { return all }
        return all.filter {
            $0.name.lowercased().contains(q) ||
            $0.nameEn.lowercased().contains(q) ||
            $0.primaryMuscles.contains { $0.lowercased().contains(q) } ||
            $0.secondaryMuscles.contains { $0.lowercased().contains(q) }
        }
    }
}
