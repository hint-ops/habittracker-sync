import SwiftUI

// MARK: - Models
struct KnowledgeTopic: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let color: Color
    let items: [KnowledgeItem]
}

struct KnowledgeItem: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    let tags: [String]
}

enum KnowledgeCategory: String, CaseIterable {
    case sports = "スポーツ知識"
    case subculture = "サブカルチャー知識"

    var icon: String {
        switch self {
        case .sports: return "sportscourt.fill"
        case .subculture: return "sparkles.tv.fill"
        }
    }

    var accent: Color {
        switch self {
        case .sports: return .green
        case .subculture: return .purple
        }
    }

    var topics: [KnowledgeTopic] {
        switch self {
        case .sports: return SportsData.topics
        case .subculture: return SubcultureData.topics
        }
    }
}

// MARK: - Sports Data
struct SportsData {
    static let topics: [KnowledgeTopic] = [
        // MARK: Soccer
        KnowledgeTopic(
            title: "サッカー",
            icon: "soccerball",
            color: .green,
            items: [
                KnowledgeItem(title: "試合時間", detail: "前後半45分ずつ合計90分。ハーフタイム15分。サッカーは時計が止まらないのが基本で、審判が加算時間（ロスタイム）を判断する。", tags: ["基礎", "必須"]),
                KnowledgeItem(title: "オフサイド", detail: "味方がボールを蹴った瞬間に、相手ゴールラインより2番目に近い相手選手より前にいた攻撃選手がボールに関与しようとするとオフサイド。自分のハーフや相手2人以上の後ろならOK。", tags: ["基礎", "重要"]),
                KnowledgeItem(title: "カード", detail: "重大な反則でイエローカード（警告）、さらに悪質な場合はレッドカード（退場）。同試合でイエロー2枚で退場処分となる。", tags: ["基礎", "必須"]),
                KnowledgeItem(title: "フリーキック・PK", detail: "相手の反則で得られるセットプレー。ダイレクトはそのままシュート可。インダイレクトは味方が一度触れてから。ペナルティエリア内のファウルはPK（11mから1対1）。", tags: ["基礎", "セットプレー"]),
                KnowledgeItem(title: "VAR", detail: "2018年W杯から導入されたビデオ判定。ゴール判定・PK判定・直接退場・身元確認の4局面で使用される。", tags: ["最新", "判定"]),
                KnowledgeItem(title: "プレミアリーグの魅力", detail: "イングランドのトップディビジョン。20クラブがホーム＆アウェーで38試合。激しいコンタクト、ハイテンポな攻防、世界中のスター選手が集結。", tags: ["クラブ", "魅力"]),
                KnowledgeItem(title: "ビッグ6", detail: "マンチェスター・シティ、マンチェスター・ユナイテッド、リバプール、アーセナル、チェルシー、トッテナム。近年はシティが圧倒的だが、アーセナルやリバプールもタイトルを争う。", tags: ["クラブ", "強豪"]),
                KnowledgeItem(title: "注目選手", detail: "Haaland（シティ）：圧倒的得点力\nSaka（アーセナル）：万能ウィング\nSalah（リバプール）：スタミナと得点力\nFernandes（ユナイテッド）：創造力豊か\nPalmer（チェルシー）：若手中心選手", tags: ["選手", "注目"]),
                KnowledgeItem(title: "2024-25シーズン", detail: "シティは4連覇を狙うも追撃が激しい。アーセナルは2年連続2位と成長。注目は昇格組の活躍やビッグクラブの新人たち。", tags: ["2024-25", "展望"]),
                KnowledgeItem(title: "日本代表", detail: "2022年W杯でドイツ・スペインを破りグループ1位突破。三笘薫、久保建英、遠藤航など欧州で活躍する選手が多数。アジア最強クラスの実力を持つ。", tags: ["日本", "代表"])
            ]
        ),
        // MARK: Volleyball
        KnowledgeTopic(
            title: "バレーボール",
            icon: "volleyball.fill",
            color: .orange,
            items: [
                KnowledgeItem(title: "基本ルール", detail: "1セット25点先取で勝利。3セット先取で試合勝利（5セット目は15点）。1チーム6人で、同じ選手が連続してボールに触れられない（連続は1回まで）。", tags: ["基礎", "必須"]),
                KnowledgeItem(title: "ローテーション", detail: "サーブを取るたびに時計回りにローテーション。前衛3人・後衛3人の配置で、後衛選手は前衛でアタック（スパイク）できない（バックアタックはOK）。", tags: ["基礎", "重要"]),
                KnowledgeItem(title: "タッチの回数", detail: "チームでボールに触れるのは最大3回。ブロックはタッチ数に含まない。4回目のタッチは反則（フォールト）。", tags: ["基礎", "必須"]),
                KnowledgeItem(title: "サーブ", detail: "コート後方からボールを打ち込む。相手コートに落とせば得点。アンダーサーブ（下から）とオーバーサーブ（上から）がある。", tags: ["基礎", "得点"]),
                KnowledgeItem(title: "ブロック", detail: "相手のスパイクをネット際で防ぐ。1人でも2人でも可。ブロックのタッチはチームの3回に含まれない。", tags: ["基礎", "守備"]),
                KnowledgeItem(title: "Vリーグ", detail: "日本のトップリーグ。男子はV1・V2・V3、女子も同様。代表選手の大半はVリーグ所属。Suntory Sunbirds、Panasonic Panthersなどが強豪。", tags: ["国内", "リーグ"]),
                KnowledgeItem(title: "注目選手（男子）", detail: "石川祐希（ミラン）：日本代表エース。強力なジャンプサーブと高い打点が武器。\n高橋藍（パドヴァ）：攻守にわたる高い完成度。\n宮浦健人（ウルフドグ）：強烈なスパイクで注目。", tags: ["選手", "男子"]),
                KnowledgeItem(title: "注目選手（女子）", detail: "古賀紗理那（NEC）：主将としてチームを牽引するオールラウンダー。\n林琴奈（JT）：高い攻撃力と安定したレセプション。\n石川真佑（東レ）：世界トップクラスのスパイク力。", tags: ["選手", "女子"]),
                KnowledgeItem(title: "ポジション", detail: "セッター（S）：司令塔\nアウトサイドヒター（OH）：左右の攻撃\nミドルブロッカー（MB）：速攻とブロック\nオポジット（OP）：右利きの強打者\nリベロ（L）：守備専門、前衛不可", tags: ["基礎", "ポジション"])
            ]
        ),
        // MARK: Basketball
        KnowledgeTopic(
            title: "バスケットボール",
            icon: "basketball.fill",
            color: .orange,
            items: [
                KnowledgeItem(title: "基本ルール", detail: "1試合4Q×10分（NBAは12分）。5人対5人。ドリブルしながら進み、ボールを持って歩くとトラベリング反則。バスケットに入れると得点。", tags: ["基礎", "必須"]),
                KnowledgeItem(title: "得点体系", detail: "通常のシュートは2点、3ポイントライン外からは3点、フリースローは1点。24秒以内にシュートしなければ違反（ショットクロック）。", tags: ["基礎", "得点"]),
                KnowledgeItem(title: "ファウル", detail: "相手への過剰なコンタクトがファウル。個人で5回（NBAは6回）で退場。チームファウルが一定数を超えるとフリースローが与えられる。", tags: ["基礎", "必須"]),
                KnowledgeItem(title: "ポジション", detail: "PG（ポイントガード）：司令塔\nSG（シューティングガード）：得点役\nSF（スモールフォワード）：万能\nPF（パワーフォワード）：ゴール下\nC（センター）：ゴール下の柱", tags: ["基礎", "ポジション"]),
                KnowledgeItem(title: "NBAの魅力", detail: "世界最高峰のプロリーグ。レブロン・ジェームズ、ステフィン・カリー、ケビン・デュラントなどスター選手が集結。プレーオフは7戦4勝制で熱戦が繰り広げられる。", tags: ["NBA", "海外"]),
                KnowledgeItem(title: "NBA注目選手", detail: "Nikola Jokic（デンバー）：連続MVPのオールラウンダー\nLuka Doncic（ダラス）：驚異的なビジョンとパス\nVictor Wembanyama（サンアントニオ）：身長224cmの異次元新人\nShai Gilgeous-Alexander（OKC）：得点王候補の若手エース", tags: ["NBA", "選手"]),
                KnowledgeItem(title: "Bリーグ", detail: "日本のプロバスケリーグ。B1・B2・B3の3ディビジョン。川崎ブレイブサンダース、琉球ゴールデンキングスなどが強豪。アリーナ全体が一体となる熱狂が魅力。", tags: ["国内", "リーグ"]),
                KnowledgeItem(title: "Bリーグ注目選手", detail: "河村勇輝（横浜）：NBAグリズリーズに挑戦中。驚異的なスピードと視野。\n富樫勇樹（千葉）：日本代表主将。アジア最高レベルのPG。\n馬場雄大（東京Z）：NBA経験あり、攻守にわたる実力者。", tags: ["国内", "選手"]),
                KnowledgeItem(title: "日本代表", detail: "FIBAランキングでアジアトップクラス。2024年パリ五輪出場。八村塁（NBAレイカーズ）、渡邊雄太（NBA終了後はBリーグ）が海外組の中心。", tags: ["日本", "代表"])
            ]
        ),
        // MARK: Kyudo
        KnowledgeTopic(
            title: "弓道",
            icon: "figure.archery",
            color: .red,
            items: [
                KnowledgeItem(title: "弓道とは", detail: "日本の伝統武道の一つ。礼法を重んじ、心身の鍛錬を目的とする。弓を引き、的（まと）に矢を射る。単なる命中競技ではなく、射法八節という決まった所作を重視する。", tags: ["基礎", "概念"]),
                KnowledgeItem(title: "射法八節", detail: "足踏み・胴造り・弓構え・打起し・引分け・会・離れ・残心の8つの動作。それぞれに心のあり方（射法八節の心）があり、単に矢を当てるだけでなく所作の美しさも評価される。", tags: ["基礎", "重要"]),
                KnowledgeItem(title: "的（まと）", detail: "通常、直径36cmの的を28m先（近的）に射る。大会では遠的（60m）もある。的に当たれば「中」、外れば「外れ」。的の中心に命中させることを極める。", tags: ["基礎", "道具"]),
                KnowledgeItem(title: "道具", detail: "弓（和弓）は長さ約2.2m。矢は竹またはカーボン。弦（つる）は麻や合成繊維。弦音（つね）という独特の音が弓道の象徴的な音。指には弽（ゆがけ）をはめる。", tags: ["基礎", "道具"]),
                KnowledgeItem(title: "競技形式", detail: "近的：28m先の的を射る。遠的：60m先の大きな的を射る。大会では通常4本ずつ、複数回射ち、中率で順位を競う。団体戦と個人戦がある。", tags: ["競技", "形式"]),
                KnowledgeItem(title: "段位・級位", detail: "級位（5級〜1級）→段位（初段〜十段）。昇段審査は中率だけでなく、射法の正確さも評価される。師範や錬士などの称号制度もある。", tags: ["体系", "段位"]),
                KnowledgeItem(title: "礼法", detail: "弓道場では礼儀作法が非常に重視される。入退場の礼、弓・矢への礼、射前射後の礼など。武道としての精神性が現代でも大切に守られている。", tags: ["精神", "礼法"]),
                KnowledgeItem(title: "初心者向け", detail: "弓道場を探して「見学」から始めるのが一般的。弓具は初心者用の貸し出しが多い。最初は体の使い方や安全な射ち方を学ぶ。月謝制の道場が多い。", tags: ["初心者", "入門"])
            ]
        ),
        KnowledgeTopic(
            title: "サッカー練習",
            icon: "figure.soccer",
            color: .green,
            items: [
                KnowledgeItem(title: "ドリブル練習", detail: "コーンを置いてスラローム。両足で内側・外側を使い速度を変えて進む。1日15分。ステップオーバーとダブルタッチを加える。", tags: ["個人", "ドリブル"]),
                KnowledgeItem(title: "パス練習", detail: "壁を使ってワントゥーパス。距離3m〜10mで足裏・内側・外側を使い分ける。パートナーがいれば3m間隔で20回×3セット。", tags: ["個人", "パス"]),
                KnowledgeItem(title: "シュート練習", detail: "ゴール前16mから内側・外側両方でシュート。力より正確性を意識。1タッチシュートやクロスからのシュートを加える。", tags: ["個人", "シュート"]),
                KnowledgeItem(title: "トラップ練習", detail: "高いボールを胸や太ももで受けてすぐグラウンドに落とす。空中ボールを足裏で受けて次の動作に繋げる。壁に蹴って戻ってくるボールをトラップ→パス。", tags: ["個人", "トラップ"]),
                KnowledgeItem(title: "初心者メニュー", detail: "1.ジョギング10分→2.ドリブル10分→3.壁パス10分→4.シュート10分→5.ストレッチ。週3回。大事なのは継続。", tags: ["初心者", "メニュー"])
            ]
        ),
        KnowledgeTopic(
            title: "バレー練習",
            icon: "figure.volleyball",
            color: .orange,
            items: [
                KnowledgeItem(title: "トス練習", detail: "壁に向かってトス→キャッチを50回。次に連続トス。頭上で両手で包み込むように。肘を伸ばし、指で押し出す感覚を掴む。", tags: ["個人", "トス"]),
                KnowledgeItem(title: "レセプション練習", detail: "壁に投げて戻ってくるのを前腕で受け止める。腕を伸ばして体の正面で受ける。角度を変えて左・右・低いボールを練習。", tags: ["個人", "レセプション"]),
                KnowledgeItem(title: "スパイク練習", detail: "まずステップを覚える。左足→右足→両足ジャンプ（右利き）。次に助走なしで打つ。最後に助走込みでネットを意識して打つ。", tags: ["個人", "スパイク"]),
                KnowledgeItem(title: "サーブ練習", detail: "アンダーサーブから始める。ボールを左手に乗せ、右手で下から叩く。対角コートを狙う。慣れてきたらオーバーサーブに挑戦。", tags: ["個人", "サーブ"]),
                KnowledgeItem(title: "初心者メニュー", detail: "1.ウォーミングアップ10分→2.壁トス50回→3.壁レセプション50回→4.ステップ練習10分→5.サーブ20回。パートナーがいればトス→スパイク繰り返し。", tags: ["初心者", "メニュー"])
            ]
        ),
        KnowledgeTopic(
            title: "バスケ練習",
            icon: "figure.basketball",
            color: .orange,
            items: [
                KnowledgeItem(title: "ドリブル練習", detail: "ストレート・クロスオーバー・バックドリブルをラインを使って練習。目線は上げたまま。両手で同じ回数練習。1日15分。", tags: ["個人", "ドリブル"]),
                KnowledgeItem(title: "シュート練習", detail: "フリースローラインからフォーム固定で50回。次にレイアップ。ゴール下のMikan Drill（交互レイアップ）が基本中の基本。", tags: ["個人", "シュート"]),
                KnowledgeItem(title: "パス練習", detail: "壁に向かってチェストパス・バウンドパスを交互に30回ずつ。パートナーがいれば3m間隔で素早いパス交換。", tags: ["個人", "パス"]),
                KnowledgeItem(title: "フットワーク", detail: "スライドステップ、ピボット、Vカットをラインを使って練習。バスケは足元が8割。低い姿勢で素早く方向転換。", tags: ["個人", "フットワーク"]),
                KnowledgeItem(title: "初心者メニュー", detail: "1.ウォーミングアップ10分→2.Mikan Drill 50回→3.フリースロー30回→4.ドリブル10分→5.フットワーク10分。週3回で基礎が身につく。", tags: ["初心者", "メニュー"])
            ]
        ),
        KnowledgeTopic(
            title: "弓道練習",
            icon: "figure.archery",
            color: .red,
            items: [
                KnowledgeItem(title: "体配り・姿勢", detail: "足踏みから始める。的に向かって平行に立ち、足の間隔は肩幅の1.5倍。弦を引く前から心を整える。道場で指導員に習うのが最善。", tags: ["初心者", "姿勢"]),
                KnowledgeItem(title: "弽（ゆがけ）", detail: "弽は指に装着して弦を引く道具。三つ指か四つ指。初めは道場の貸し出しを使い、慣れてから購入。毎日指に入れて弦を持つ練習から。", tags: ["初心者", "道具"]),
                KnowledgeItem(title: "的への意識", detail: "最初は的中より射法八節の所作を正しく行うことを優先。毎日弦を引く動作（ゴム弓などで）を行い、体に覚え込ませる。実射は週1〜2回で十分。", tags: ["初心者", "所作"]),
                KnowledgeItem(title: "呼吸法", detail: "弓道では「五重の間」と呼ばれる呼吸のリズムがある。無心で呼吸を整え、弦を引き、離す。呼吸が乱れると狙いも定まらない。瞑想的な集中力が身につく。", tags: ["初心者", "精神"]),
                KnowledgeItem(title: "初心者メニュー", detail: "1.足踏みと姿勢の確認→2.弓構えの練習（弦を引く動作のみ）→3.実射（近い距離から）→4.的を見ずに所作を整える練習。週1〜2回、道場で指導員と。", tags: ["初心者", "メニュー"])
            ]
        )
    ]
}

// MARK: - Subculture Data
struct SubcultureData {
    static let topics: [KnowledgeTopic] = [
        // MARK: Youkai Watch
        KnowledgeTopic(
            title: "妖怪ウォッチ",
            icon: "eyes.inverse",
            color: .red,
            items: [
                KnowledgeItem(title: "作品概要", detail: "レベルファイブが開発したゲーム・メディアミックス作品。2013年のゲーム発売をきっかけに大ブーム。妖怪が見える少年・天野景太と妖怪のジバニャンたちが活躍する。", tags: ["概要", "歴史"]),
                KnowledgeItem(title: "主人公", detail: "天野景太（ケータ）：普通の小学生だが、妖怪ウォッチを手に入れて妖怪が見えるようになる。\nジバニャン：赤い猫型妖怪。元は人間の猫だったが交通事故で死んで妖怪に。必殺技は「ひゃくれつ肉球」。", tags: ["キャラ", "主要"]),
                KnowledgeItem(title: "有名妖怪", detail: "ウィスパー：ケータの相棒。自称「妖怪執事」。長い体が特徴。\nコマさん／コマじろう：コマ犬型の双子妖怪。定番の口癖「もんげー！」。\nキュウビ：九尾の狐型。女の子に化けて人間を惑わす。\nロボニャン：未来から来たロボット版ジバニャン。", tags: ["キャラ", "人気"]),
                KnowledgeItem(title: "メダル", detail: "妖怪はメダルに封印されている。妖怪ウォッチにメダルをセットして召喚する。メダルはガシャポンなどでコレクションされ、子どもたちの間で社会現象となった。", tags: ["システム", "グッズ"]),
                KnowledgeItem(title: "アニメ", detail: "2014年から2018年までTVアニメが放送。主題歌「ゲラゲラポーのうた」が大ヒット。2014年度のキャラクター売上は約551億円と社会現象に。", tags: ["アニメ", "ヒット"]),
                KnowledgeItem(title: "映画", detail: "『映画 妖怪ウォッチ 誕生の秘密だニャン！』（2014）が動員約160万人、興収約16億円の大ヒット。その後も毎年映画が公開され、全6作が製作された。", tags: ["映画", "興行"]),
                KnowledgeItem(title: "妖怪ウォッチ4", detail: "2019年発売のNintendo Switch向け最新作。過去・現在・未来の3つの時代を舞台に、ケータの子孫や曾祖母も登場。アクションRPG要素が強い。", tags: ["ゲーム", "最新"]),
                KnowledgeItem(title: "人気の理由", detail: "「かわいいけどちょっと不気味」な妖怪デザイン、コマさんの口癖などのミーム性、親子で楽しめるバランス、ゲーム・アニメ・玩具の三位一体の展開が成功要因。", tags: ["分析", "社会現象"])
            ]
        ),
        // MARK: Inazuma Eleven
        KnowledgeTopic(
            title: "イナズマイレブン",
            icon: "flame.fill",
            color: .orange,
            items: [
                KnowledgeItem(title: "作品概要", detail: "レベルファイブが開発したサッカーRPG。2008年にDSゲームとして発売。必殺技シュートや超能力サッカーが特徴。元日本代表・円堂守が主役の初代から、時系列で続編が展開。", tags: ["概要", "歴史"]),
                KnowledgeItem(title: "円堂守（初代主人公）", detail: "雷門中学サッカー部のキャプテン。ゴールキーパー。祖父・円堂大介伝説の「ゴッドハンド」を継承。熱血漢で仲間を信じ抜く性格。声優は竹内順子。", tags: ["キャラ", "主人公"]),
                KnowledgeItem(title: "初代・雷門イレブン", detail: "廃部寸前の弱小サッカー部が、円堂を中心に仲間を増やし「フットボールフロンティア」で日本一を目指す。豪炎寺修也（FW）、鬼道有人（MF）など個性豊かなメンバーが続々加入。", tags: ["キャラ", "初代"]),
                KnowledgeItem(title: "必殺技システム", detail: "通常のサッカーではありえないスーパープレイが可能。GK用の「ゴッドハンド」、シュートの「爆熱ストーム」「イナズマオーバー」など。必殺技はTP（タクティクスポイント）を消費する。", tags: ["システム", "必殺技"]),
                KnowledgeItem(title: "アレスの天秤", detail: "2018年に放送された新シリーズ。円堂たちの初代メンバーはスペインに留学し、新キャラの稲森明日人たちが雷門の中心となる。サッカー禁止令など社会問題的な要素も含む。", tags: ["アニメ", "続編"]),
                KnowledgeItem(title: "イナズマイレブン 英雄たちのヴィクトリーロード", detail: "2024年発売予定（数度の延期あり）のNintendo Switch向け最新作。クラウドファンディングで開発資金を調達する異例の経緯。3Dモデルが一新され、戦略性が高まる。", tags: ["ゲーム", "最新"]),
                KnowledgeItem(title: "世界編", detail: "『イナズマイレブン2』から世界大会へ。世界の強豪チームと対戦。イタリア、スペイン、ブラジルなど各国に個性的なチームが登場。最終的に宇宙チーム「ジェネシス」とも戦う。", tags: ["展開", "世界編"]),
                KnowledgeItem(title: "声優", detail: "竹内順子（円堂守）、野島裕史（鬼道有人）、吉野裕行（豪炎寺修也）など豪華声優陣。アニメは10年以上続く人気シリーズで、サッカー不人気時代に子どもたちにサッカーブームを巻き起こした一作。", tags: ["声優", "影響"])
            ]
        )
    ]
}

// MARK: - Views
struct KnowledgeBaseView: View {
    let category: KnowledgeCategory
    @State private var selectedTopic: KnowledgeTopic? = nil
    @State private var searchText = ""

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                headerBanner
                searchBar
                ForEach(category.topics) { topic in
                    topicSection(topic)
                }
            }
            .padding(.bottom, 30)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(category.rawValue)
        .navigationBarTitleDisplayMode(.large)
        .sheet(item: $selectedTopic) { topic in
            KnowledgeTopicDetailView(topic: topic)
        }
    }

    private var headerBanner: some View {
        VStack(spacing: 12) {
            Image(systemName: category.icon)
                .font(.system(size: 48, weight: .bold))
                .foregroundStyle(
                    LinearGradient(colors: [category.accent, category.accent.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
            Text(category.rawValue)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.primary)
            Text("ルール・選手・見どころをチェック")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(LinearGradient(colors: [category.accent.opacity(0.3), category.accent.opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                )
        )
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            TextField("キーワードで検索...", text: $searchText)
                .font(.system(size: 15))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .padding(.horizontal, 16)
    }

    private func topicSection(_ topic: KnowledgeTopic) -> some View {
        let filtered = searchText.isEmpty ? topic.items : topic.items.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.detail.localizedCaseInsensitiveContains(searchText)
        }
        guard !filtered.isEmpty else { return AnyView(EmptyView()) }

        return AnyView(
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: topic.icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(topic.color)
                    Text(topic.title)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.primary)
                    Spacer()
                    Text("\(filtered.count)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(topic.color.opacity(0.12))
                        .cornerRadius(8)
                }
                .padding(.horizontal, 20)

                VStack(spacing: 8) {
                    ForEach(filtered) { item in
                        itemRow(item, accent: topic.color)
                    }
                }
                .padding(.horizontal, 16)
            }
        )
    }

    private func itemRow(_ item: KnowledgeItem, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(item.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.primary)
                Spacer()
            }
            Text(item.detail)
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
            HStack(spacing: 6) {
                ForEach(item.tags, id: \.self) { tag in
                    Text(tag)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(accent)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(accent.opacity(0.1))
                        .cornerRadius(6)
                }
                Spacer()
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(LinearGradient(colors: [accent.opacity(0.2), accent.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                )
        )
    }
}

struct KnowledgeTopicDetailView: View {
    let topic: KnowledgeTopic
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(topic.items) { item in
                        detailCard(item, accent: topic.color)
                    }
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(topic.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }

    private func detailCard(_ item: KnowledgeItem, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(item.title)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.primary)
            Text(item.detail)
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .lineSpacing(4)
            HStack(spacing: 6) {
                ForEach(item.tags, id: \.self) { tag in
                    Text(tag)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(accent.opacity(0.12))
                        .cornerRadius(8)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(LinearGradient(colors: [accent.opacity(0.25), accent.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                )
        )
    }
}

#Preview {
    KnowledgeBaseView(category: .sports)
}
