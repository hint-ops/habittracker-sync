import SwiftUI

struct QuizQuestion: Identifiable {
    let id = UUID()
    let sport: String
    let category: String
    let question: String
    let scenario: String?
    let options: [String]
    let correctIndex: Int
    let explanation: String
    let fakeItTip: String
}

struct QuizData {
    static let all: [QuizQuestion] = [
        QuizQuestion(sport: "サッカー", category: "基本知識", question: "オフサイドの条件は？", scenario: nil, options: ["味方がパスを出した瞬間に相手DFより前にいてボールを受けた", "GKより前にいた", "ハーフウェイラインより前にいた", "相手ゴールラインに近かった"], correctIndex: 0, explanation: "味方がボールを蹴った瞬間に、相手ゴールラインに2番目に近い選手より前にいて、ボールに関与しようとした場合がオフサイド。自分のハーフ内や相手2人以上の後ろならOK。", fakeItTip: "「ラストディフェンダーより前じゃん」って言えばにわかっぽく見えない。VAR時は「ライン引くの見て待とう」と言うとリアル。"),
        QuizQuestion(sport: "サッカー", category: "基本知識", question: "VARが使われる局面は？", scenario: nil, options: ["すべてのファウル", "ゴール判定・PK判定・直接退場・身元確認のみ", "オフサイドのみ", "審判が判断できない全ての場面"], correctIndex: 1, explanation: "VARは4つの局面のみ：ゴール判定、PK判定、直接退場、身元確認。すべての判定ではない。", fakeItTip: "VARが入ったら「ゴール、PK、赤、身元のどれだ？」って言うとマニアっぽい。審判がピッチサイドモニター見に行くのは「オンスクリーン・レビュー」。"),
        QuizQuestion(sport: "サッカー", category: "状況判断", question: "この状況で正しい対応は？", scenario: "味方から背後にスルーパス。あなたは相手DFラインの後ろにいるが、ハーフウェイラインより前。", options: ["全力で追いかけてシュート", "オフサイドなので動かない", "審判の笛を待つ", "味方に戻ってもう一度パスをもらう"], correctIndex: 1, explanation: "ハーフウェイラインより前でDFラインの後ろはオフサイドポジション。ボールに関与しないでいれば反則にならないが、追いかけるとオフサイド。", fakeItTip: "「あー、ラインに合わせろよ！」って味方に言うとFWっぽい。オフサイドトラップはDF側がラインを上げて相手をキャッチする戦術。"),
        QuizQuestion(sport: "サッカー", category: "状況判断", question: "ペナルティエリア内で味方が倒された。審判は笛を吹いていない。", scenario: nil, options: ["審判に抗議する", "プレーを続けてゴールを狙う", "倒れた味方のもとに戻る", "プレーを止めて相手を助ける"], correctIndex: 1, explanation: "審判がプレーを止めない限り続けるのが基本（アドバンテージ）。倒れたプレーヤーもボールが近ければすぐ立ち上がって戻る。", fakeItTip: "「アドバンテージ！」って審判の判断に同意するフリは上級者テク。アドバンテージがなければ審判が笛を吹いて戻す。"),
        QuizQuestion(sport: "サッカー", category: "状況判断", question: "ゴール前30mでトラップ成功。相手DFが距離を置いて守っている。", scenario: nil, options: ["すぐにシュート", "パスを回してチャンスを作る", "ドリブルで相手をかわす", "ロングシュート"], correctIndex: 2, explanation: "30mはシュート圏外。相手が距離を置いているならドリブルで仕掛けて接近してからシュートやパスを選択するのが正解。", fakeItTip: "「もっと引きつけろよ」って味方に言うと攻撃的選手っぽい。引きつけてからパスは「引きつけてパス」と言うと超サッカー詳しい感じ。"),
        QuizQuestion(sport: "サッカー", category: "にわかテスト", question: "ビッグ6に含まれないクラブは？", scenario: nil, options: ["マンチェスター・シティ", "アーセナル", "ニューカッスル", "チェルシー"], correctIndex: 2, explanation: "ビッグ6はシティ、ユナイテッド、リバプール、アーセナル、チェルシー、トッテナム。ニューカッスルは近年サウジ資本で強化されたが伝統的には含まれない。", fakeItTip: "「ビッグ6？いや、今はビッグ7の流れあるよね。ニューカッスル入れて」って言うとガチ感出る。ただし「伝統は6」って付け加えると超自然。"),
        QuizQuestion(sport: "サッカー", category: "にわかテスト", question: "Haalandの特徴的なプレーは？", scenario: nil, options: ["ドリブルで複数人をかわす", "驚異的なフィジカルと得点嗅覚", "40mのロングシュート", "自由奔放なポジション変更"], correctIndex: 1, explanation: "Haalandはドリブルやパスワークよりも、圧倒的なフィジカル、スプリント、そしてゴール前の嗅覚が売り。", fakeItTip: "「ハーランドはむしろ脳筋ってよりインスティンクト型。インボックスのシリアルキラー」って言うと海外サッカーファンっぽい。"),

        QuizQuestion(sport: "バレーボール", category: "基本知識", question: "チームでボールに触れる最大回数は？", scenario: nil, options: ["2回", "3回", "4回", "制限なし"], correctIndex: 1, explanation: "バレーではチームで最大3回まで。4回目はフォールト。ブロックはタッチ数に含まれない。", fakeItTip: "「3カウント！」ってコールするのはセッターの仕事だけど、観戦中に「あと1回」ってカウントダウンしてる風に見せると詳しい感じ。"),
        QuizQuestion(sport: "バレーボール", category: "状況判断", question: "相手エースの強力スパイクが飛んできた。あなたはリベロで後衛。", scenario: nil, options: ["必死にダイブして救う", "コースを読んで体を低くして受ける", "ブロックに任せる", "どく"], correctIndex: 1, explanation: "リベロは守備専門。強力なスパイクに対してコースを読んで体を低くして受ける（レセプション）のが正解。無理にダイブすると次のプレーに繋がらない。", fakeItTip: "「リベロのレセプション見てくれ」って言うとマニアっぽい。守備範囲が広いリベロは「守備の要」と呼ばれる。"),
        QuizQuestion(sport: "バレーボール", category: "にわかテスト", question: "石川祐希の所属チームは？", scenario: nil, options: ["ミラン", "パドヴァ", "パナソニック", "三得利"], correctIndex: 0, explanation: "石川祐希はイタリア・ミラン（Power Volley Milano）。パドヴァは高橋藍、パナソニックは過去の所属、三得利は宮浦健人。", fakeItTip: "「石川はセリエAのミランでエース。高橋はパドヴァで完成度高いよね」って言えるとマジでにわかバレない。"),

        QuizQuestion(sport: "バスケットボール", category: "基本知識", question: "NBAの1クォーター時間は？", scenario: nil, options: ["10分", "12分", "15分", "8分"], correctIndex: 1, explanation: "NBAは1Q12分、合計48分。FIBAや日本の高校・大学は10分×4で合計40分。24秒ルールは共通。", fakeItTip: "「NBAは48分でFIBAは40分。ペース全然違うよね」って言うと海外バスケ見てる感じ出る。"),
        QuizQuestion(sport: "バスケットボール", category: "状況判断", question: "残り3秒、同点でボールを持っている。どうする？", scenario: nil, options: ["すぐに3ポイントシュート", "時間を使って確実な2点シュート", "パスして味方に任せる", "フリースローを狙う"], correctIndex: 1, explanation: "同点で残り時間が少ない場合、無理な3Pよりも確実な2点でリードを奪うのが基本。ただし状況による。", fakeItTip: "「ここは確実に2点取ってディフェンスに繋げるゲーム」って解説するフリするとガチ勢に見える。"),
        QuizQuestion(sport: "バスケットボール", category: "にわかテスト", question: "河村勇輝が挑戦しているNBAチームは？", scenario: nil, options: ["レイカーズ", "グリズリーズ", "ウォリアーズ", "サンズ"], correctIndex: 1, explanation: "河村勇輝は2024年にNBAメンフィス・グリズリーズとツーウェイ契約。富樫勇樹はダラス・マーベリックスとサマーリーグ契約経験あり。", fakeItTip: "「河村はグリズリーズでツーウェイ。富樫はマブスのサマーリーグ出たよね」って言えると日本バスケ詳しい。"),

        QuizQuestion(sport: "弓道", category: "基本知識", question: "射法八節に含まれないものは？", scenario: nil, options: ["足踏み", "打起し", "引き絞り", "残心"], correctIndex: 2, explanation: "射法八節は「足踏み・胴造り・弓構え・打起し・引分け・会・離れ・残心」。「引き絞り」ではなく「引分け」が正しい。", fakeItTip: "「射法八節の心が大事」って言うと弓道やってる感じ。「射位の心は正しく構え」など8つの心がある。"),
        QuizQuestion(sport: "弓道", category: "にわかテスト", question: "弓道の的（近的）までの距離は？", scenario: nil, options: ["18m", "28m", "50m", "70m"], correctIndex: 1, explanation: "近的は28m。遠的は60m。的の直径は36cm。大会では通常4本ずつ射ち、中率で順位を競う。", fakeItTip: "「近的は28mで、的は36cm。遠的は60m」って言うと弓道場に通ってる感じ。弽の種類（三つ指・四つ指）も知ってると超リアル。"),

        // MARK: ONE PIECE
        QuizQuestion(sport: "ONE PIECE", category: "基本知識", question: "ONE PIECEの作者は？", scenario: nil, options: ["鳥山明", "尾田栄一郎", "岸本斉史", "冨樫義博"], correctIndex: 1, explanation: "作者は尾田栄一郎。1997年から週刊少年ジャンプで連載中。", fakeItTip: "「尾田先生は週刊で休載ほぼなし」って言うとファンっぽい。"),
        QuizQuestion(sport: "ONE PIECE", category: "基本知識", question: "ONE PIECEの連載開始年は？", scenario: nil, options: ["1995年", "1997年", "1999年", "2001年"], correctIndex: 1, explanation: "1997年7月22日、週刊少年ジャンプ1997年34号で連載開始。", fakeItTip: "「97年からだから30年近い。ロマンスドーン（読み切り）は96年」って言うと古参感出る。"),
        QuizQuestion(sport: "ONE PIECE", category: "基本知識", question: "2026年3月時点の国内累計発行部数は？", scenario: nil, options: ["2億部", "3億部", "4億5000万部", "5億部"], correctIndex: 2, explanation: "国内累計4億5000万部突破。世界累計は6億部突破。日本の漫画では最高。", fakeItTip: "「4.5億、世界で6億。ギネスも更新中」って数字を正確に言うとマニア感ある。"),
        QuizQuestion(sport: "ONE PIECE", category: "基本知識", question: "テレビアニメの放送開始年は？", scenario: nil, options: ["1997年", "1998年", "1999年", "2000年"], correctIndex: 2, explanation: "1999年10月よりフジテレビ系列で放送開始。東映アニメーション製作。", fakeItTip: "「アニメは99年から。東映アニメ史上最長ロングラン」って言うとアニメ勢にも通じる。"),
        QuizQuestion(sport: "ONE PIECE", category: "基本知識", question: "2026年3月時点で刊行されている最新巻は？", scenario: nil, options: ["100巻", "108巻", "110巻", "114巻"], correctIndex: 3, explanation: "2026年3月時点で単行本第114巻まで刊行。", fakeItTip: "「114巻、あと少しで完結？いやまだエッグヘッド編続いてる」って言うと最新話追ってる感じ。"),
        QuizQuestion(sport: "ONE PIECE", category: "基本知識", question: "ONE PIECEがギネス世界記録を持つ項目は？", scenario: nil, options: ["最も多く発行された単一作者によるコミックシリーズ", "最長期連載漫画", "最も売れた映画", "最も多いキャラクター数"], correctIndex: 0, explanation: "2015年に「最も多く発行された単一作者によるコミックシリーズ」としてギネス世界記録に認定。", fakeItTip: "「ギネスは単一作者・コミックシリーズ部門。ドラえもんやコナンは違うジャンル」って言うと正確。"),
        QuizQuestion(sport: "ONE PIECE", category: "登場人物", question: "ルフィが食べた悪魔の実の正体は？", scenario: nil, options: ["ゴムゴムの実", "メラメラの実", "ゴムゴムの実（実は人人の実 幻獣種 ニカ形態）", "ヒトヒトの実"], correctIndex: 2, explanation: "当初は「ゴムゴムの実」とされたが、後に「人人の実 幻獣種 ニカ形態」であることが判明。", fakeItTip: "「ゴムゴムじゃなくてニカだよ。太陽の神」って言うと最新話まで追ってる。ネタバレ注意。"),
        QuizQuestion(sport: "ONE PIECE", category: "登場人物", question: "ロロノア・ゾロの役割は？", scenario: nil, options: ["航海士", "狙撃手", "戦闘員（剣士）", "船医"], correctIndex: 2, explanation: "ゾロは戦闘員で三刀流の剣士。世界最強の剣士になることを目指す。", fakeItTip: "「ゾロは剣士で戦闘員。サンジはコックで戦闘員」って役割を正確に言うと詳しい。"),
        QuizQuestion(sport: "ONE PIECE", category: "登場人物", question: "ナミの夢は？", scenario: nil, options: ["世界一の剣士になる", "世界地図を描く", "オールブルを見つける", "あらゆる病気を治せる医者になる"], correctIndex: 1, explanation: "ナミは航海士で「世界地図を描く」ことが夢。天候を操る才能を持つ。", fakeItTip: "「ナミは航海士で世界地図。オールブルーはサンジの夢」って混同しないで言うとマニア。"),
        QuizQuestion(sport: "ONE PIECE", category: "登場人物", question: "サンジの役割と夢は？", scenario: nil, options: ["船医であらゆる病気を治す", "コックでオールブルを見つける", "船大工で夢の船を作る", "音楽家でラブーンと再会する"], correctIndex: 1, explanation: "サンジはコックで脚技を得意とする紳士。「オールブルー」を見つけるのが夢。", fakeItTip: "「サンジはコックでオールブルー。黒足の蹴り技がマーク」って言うと最新話まで知ってる感じ。"),
        QuizQuestion(sport: "ONE PIECE", category: "登場人物", question: "トニートニー・チョッパーの正体は？", scenario: nil, options: ["人間", "トナカイ", "魚人", "巨人"], correctIndex: 1, explanation: "チョッパーは人間の話せるトナカイ。ヒトヒトの実を食べた。船医の役割。", fakeItTip: "「チョッパーはヒトヒトの実食べたトナカイ。懸賞金が安すぎるのがネタ」って言うとファン。"),
        QuizQuestion(sport: "ONE PIECE", category: "登場人物", question: "ニコ・ロビンの役割は？", scenario: nil, options: ["航海士", "考古学者", "船大工", "音楽家"], correctIndex: 1, explanation: "ロビンは考古学者。ハナハナの実の能力者で、空白の100年の真実を明らかにしたい。", fakeItTip: "「ロビンは考古学者でポーネグリフ解読。オハラの生き残り」って言うと詳しい。"),
        QuizQuestion(sport: "ONE PIECE", category: "登場人物", question: "ブルックの正体は？", scenario: nil, options: ["生きた骸骨で音楽家", "魚人で舵取り", "巨人で船医", "人間で考古学者"], correctIndex: 0, explanation: "ブルックはヨミヨミの実の能力者で生きた骸骨。音楽家の役割。ラブーンとの再会を夢見る。", fakeItTip: "「ブルックはヨミヨミの実で死んで蘇ったから白骨化。紳士で音楽家」って説明できると古参。"),
        QuizQuestion(sport: "ONE PIECE", category: "登場人物", question: "ジンベエの正体は？", scenario: nil, options: ["巨人族の戦士", "元王下七武海の魚人", "元海軍大将", "天竜人"], correctIndex: 1, explanation: "ジンベエは元王下七武海の魚人。人間と魚人の共存を目指す。舵取りの役割。", fakeItTip: "「ジンベエは元七武海で魚人の船乗り。海流操るのが得意」って言うと魚人島編まで知ってる。"),
        QuizQuestion(sport: "ONE PIECE", category: "登場人物", question: "麦わらの一味の現在の人数は？", scenario: nil, options: ["8人", "9人", "10人", "11人"], correctIndex: 2, explanation: "麦わらの一味は10人。ルフィ、ゾロ、ナミ、ウソップ、サンジ、チョッパー、ロビン、フランキー、ブルック、ジンベエ。", fakeItTip: "「10人目ジンベエ。9人時代が長かったからまだ慣れない」って言うとワノ国編以降を知ってる。"),
        QuizQuestion(sport: "ONE PIECE", category: "世界観", question: "悪魔の実の大きな系統はいくつある？", scenario: nil, options: ["2つ", "3つ", "4つ", "5つ"], correctIndex: 1, explanation: "悪魔の実は3系統。自然系・動物系・超人系。", fakeItTip: "「自然・動物・超人の3系統。動物系は幻獣種が最強クラス」って言うと詳しい。"),
        QuizQuestion(sport: "ONE PIECE", category: "世界観", question: "「三大勢力」に含まれないものは？", scenario: nil, options: ["海軍", "王下七武海", "四皇", "革命軍"], correctIndex: 3, explanation: "三大勢力は海軍・王下七武海・四皇。革命軍は別の勢力。", fakeItTip: "「三大勢力は海軍・七武海・四皇。革命軍は別枠」って言うと世界観を正しく理解してる。"),
        QuizQuestion(sport: "ONE PIECE", category: "世界観", question: "覇気の種類で「まれに持つ者がいる」ものは？", scenario: nil, options: ["見聞色の覇気", "武装色の覇気", "覇王色の覇気", "全ての人が持てる"], correctIndex: 2, explanation: "覇王色の覇気は百万人に一人の確率で持つとされるまれな覇気。王の資質と呼ばれる。", fakeItTip: "「覇王色は選ばれし者の資質。ルフィ、シャンクス、カイドウ、ビッグ・マムなど」って列挙できるとマニア。"),
        QuizQuestion(sport: "ONE PIECE", category: "世界観", question: "偉大なる航路の別名は？", scenario: nil, options: ["イーストブルー", "グランドライン", "ノースブルー", "新世界"], correctIndex: 1, explanation: "偉大なる航路は「グランドライン」と呼ばれる。赤い土の大陸を一周する海賊たちの航路。", fakeItTip: "「グランドラインは偉大なる航路。後半は新世界」って言うと地理をちゃんと知ってる。"),
        QuizQuestion(sport: "ONE PIECE", category: "世界観", question: "「ワンピース」とは？", scenario: nil, options: ["海賊王の名前", "海賊王が残したとされる大秘宝", "悪魔の実の一種", "船の名前"], correctIndex: 1, explanation: "ワンピースは海賊王ゴールド・ロジャーが残したとされる大秘宝。作中最大のミステリー。", fakeItTip: "「ワンピースが本当にあるのか、それともロジャーの戯言か」って言うと考察勢っぽい。"),
        QuizQuestion(sport: "ONE PIECE", category: "にわかテスト", question: "第67巻の初版発行部数は？", scenario: nil, options: ["300万部", "350万部", "405万部", "450万部"], correctIndex: 2, explanation: "第67巻は初版405万部。国内出版史上最高記録を樹立した。", fakeItTip: "「67巻の初版405万部は出版史上最高。それ以降も300万部超えを維持」って正確に言うとマニア。"),
        QuizQuestion(sport: "ONE PIECE", category: "にわかテスト", question: "2022年に公開された劇場版のタイトルは？", scenario: nil, options: ["FILM Z", "FILM GOLD", "STAMPEDE", "FILM RED"], correctIndex: 3, explanation: "2022年に「ONE PIECE FILM RED」が公開。累計興行収入197億円の大ヒット。", fakeItTip: "「FILM REDはUTAが主役。Adoが歌った」って言うと映画勢にも通じる。"),
        QuizQuestion(sport: "ONE PIECE", category: "にわかテスト", question: "Netflix実写ドラマのルフィ役は？", scenario: nil, options: ["イニaki・ゴドイ", "ノア・セントジョーヌ", "ジェイコブ・ロメロ・ギブソン", "タズ・スカイラー"], correctIndex: 0, explanation: "Netflix実写ドラマのルフィ役はイニaki・ゴドイ（Inaki Godoy）。", fakeItTip: "「実写版ルフィはイニaki・ゴドイ。メキシコ出身」って言うと実写版も見てる感じ。"),
        QuizQuestion(sport: "ONE PIECE", category: "にわかテスト", question: "Webアニメ「THE ONE PIECE」を制作するスタジオは？", scenario: nil, options: ["東映アニメーション", "WIT STUDIO", "MAPPA", "Ufotable"], correctIndex: 1, explanation: "「THE ONE PIECE」はWIT STUDIOが制作し、Netflixで配信予定。東の海編から再アニメ化。", fakeItTip: "「WIT STUDIOが東の海編からリメイク。東映版とは別ライン」って言うとアニメ業界にも詳しい感じ。"),
        QuizQuestion(sport: "ONE PIECE", category: "にわかテスト", question: "「四皇」に含まれるのは？", scenario: nil, options: ["赤犬", "黒ひげ", "黄猿", "藤虎"], correctIndex: 1, explanation: "四皇はビッグ・マム、カイドウ、赤髪のシャンクス、黒ひげ（元は白ひげ）。", fakeItTip: "「四皇は海軍じゃなくて海賊側。新四皇はルフィも入った」って言うと最新話まで知ってる。"),
        QuizQuestion(sport: "ONE PIECE", category: "にわかテスト", question: "王下七武海はどうなった？", scenario: nil, options: ["現在も存続", "廃止された", "四皇に吸収", "海軍に編入"], correctIndex: 1, explanation: "王下七武海は後に廃止された。ドレスローザ編以降の出来事。", fakeItTip: "「七武海は廃止。代わりにSSGのpacifistaが開発された」って言うと新世界編を追ってる感じ。"),
        QuizQuestion(sport: "ONE PIECE", category: "にわかテスト", question: "古代兵器の名前でないものは？", scenario: nil, options: ["プルトン", "ポセイドン", "ウラヌス", "ゼウス"], correctIndex: 3, explanation: "古代兵器はプルトン、ポセイドン、ウラヌスの3つ。ゼウスはビッグ・マムのホーミー。", fakeItTip: "「古代兵器3つはプルトン・ポセイドン・ウラヌス。ゼウスはビッグ・マムの雷雲」って区別できるとマニア。"),
        QuizQuestion(sport: "ONE PIECE", category: "にわかテスト", question: "ルフィの父親は？", scenario: nil, options: ["ガープ", "ドラゴン", "ロジャー", "シャンクス"], correctIndex: 1, explanation: "ルフィの父親はモンキー・D・ドラゴン。革命軍の総司令官。", fakeItTip: "「ルフィの父はドラゴン（革命軍）。祖父はガープ（海軍）」って家族構成を正確に言うとマニア。"),

        // MARK: プレミアリーグ
        QuizQuestion(sport: "プレミアリーグ", category: "基本知識", question: "FAプレミアリーグの設立日は？", scenario: nil, options: ["1990年2月20日", "1992年2月20日", "1995年8月1日", "2000年1月1日"], correctIndex: 1, explanation: "1992年2月20日にFAプレミアリーグが設立された。", fakeItTip: "「92年設立。最初のゴールはシェフィールド・ユナイテッドのブライアン・ディーン」って言うと歴史に詳しい。"),
        QuizQuestion(sport: "プレミアリーグ", category: "基本知識", question: "プレミアリーグの所属クラブ数は？", scenario: nil, options: ["18クラブ", "20クラブ", "22クラブ", "24クラブ"], correctIndex: 1, explanation: "プレミアリーグは20クラブで構成。各クラブ38試合戦う。", fakeItTip: "「20クラブで38試合。ホーム・アウェイで全チームと2試合ずつ」って言うとルールを知ってる。"),
        QuizQuestion(sport: "プレミアリーグ", category: "基本知識", question: "プレミアリーグのシーズン期間は？", scenario: nil, options: ["3月〜11月", "6月〜翌2月", "8月〜翌5月", "10月〜翌7月"], correctIndex: 2, explanation: "シーズンは8月から翌5月まで。欧州主要リーグの中で最も人気が高い。", fakeItTip: "「8月開幕で5月終了。冬の移籍市場は1月」って言うと欧州サッカーのサイクルを知ってる。"),
        QuizQuestion(sport: "プレミアリーグ", category: "基本知識", question: "「バークレイズ・プレミアリーグ」と呼ばれたのはいつからいつまで？", scenario: nil, options: ["1992年〜2000年", "2007年〜2015年", "2000年〜2010年", "2010年〜2020年"], correctIndex: 1, explanation: "2007年にバークレイズ・プレミアリーグと改称。2015-16シーズン終了後に契約終了し「プレミアリーグ」に戻った。", fakeItTip: "「バークレイズ時代は2007〜2015。今はスポンサー名なし」って言うと名称の変遷を知ってる。"),
        QuizQuestion(sport: "プレミアリーグ", category: "歴代", question: "プレミアリーグで最も優勝回数が多いクラブは？", scenario: nil, options: ["リヴァプール", "チェルシー", "マンチェスター・シティ", "マンチェスター・ユナイテッド"], correctIndex: 3, explanation: "マンチェスター・ユナイテッドが13回で最多。ただしフットボールリーグ時代も含めるとリヴァプールも20回。", fakeItTip: "「プレミア時代はマンUの13回が最多。通算ならリヴァプールも20回」って区別して言うとガチ勢。"),
        QuizQuestion(sport: "プレミアリーグ", category: "歴代", question: "プレミアリーグで無敗優勝を達成したクラブは？", scenario: nil, options: ["マンチェスター・ユナイテッド", "アーセナル", "チェルシー", "マンチェスター・シティ"], correctIndex: 1, explanation: "2003-04シーズンのアーセナルが無敗優勝を達成。通称「インビンシブルズ」。", fakeItTip: "「アーセナルの03-04無敗優勝は伝説。インビンシブルズ」って言うと歴史に詳しい。"),
        QuizQuestion(sport: "プレミアリーグ", category: "歴代", question: "2015-16シーズンの優勝クラブは？", scenario: nil, options: ["アーセナル", "トッテナム", "レスター・シティ", "チェルシー"], correctIndex: 2, explanation: "2015-16シーズンはレスター・シティが優勝。5,000対1のオッズで奇跡的な優勝を果たした。", fakeItTip: "「レスターの15-16優勝は5,000対1の奇跡。ヴァーディとマーレズが活躍」って言うと伝説を知ってる。"),
        QuizQuestion(sport: "プレミアリーグ", category: "歴代", question: "アラン・シアラーが獲得したゴールデンブーツ（最多得点）の回数は？", scenario: nil, options: ["1回", "2回", "3回", "4回"], correctIndex: 2, explanation: "アラン・シアラーは3回ゴールデンブーツを獲得（1994-95、1995-96、1996-97）。ブラックバーンとニューカッスルで。", fakeItTip: "「シアラーは3回ゴールデンブーツ。ブラックバーンとニューカッスルで」ってクラブも合わせて言うとマニア。"),
        QuizQuestion(sport: "プレミアリーグ", category: "歴代", question: "ゴールデンブーツを最多回数獲得した選手は？", scenario: nil, options: ["アラン・シアラー", "ティエリ・アンリ", "ハリー・ケイン", "モハメド・サラー"], correctIndex: 1, explanation: "ティエリ・アンリが4回（2001-02、2003-04、2004-05、2005-06）で最多。アーセナル時代。", fakeItTip: "「アンリが4回でゴールデンブーツ最多。アーセナル全盛期」って言うと歴代記録に詳しい。"),
        QuizQuestion(sport: "プレミアリーグ", category: "2024-25", question: "2024-25シーズンの優勝クラブは？", scenario: nil, options: ["マンチェスター・シティ", "アーセナル", "リヴァプール", "チェルシー"], correctIndex: 2, explanation: "2024-25シーズンはアーネ・スロット率いるリヴァプールが優勝。通算20回目のリーグ優勝でマンUに並んだ。", fakeItTip: "「リヴァプールが24-25で20回目。スロット監督デビューシーズンで優勝」って言うと今シーズン詳しい。"),
        QuizQuestion(sport: "プレミアリーグ", category: "2024-25", question: "2024-25シーズンの得点王（ゴールデンブーツ）は？", scenario: nil, options: ["エルリング・ハーランド", "アレクサンダー・イサク", "モハメド・サラー", "コール・パーマー"], correctIndex: 2, explanation: "2024-25シーズンの得点王はモハメド・サラー（リヴァプール）。", fakeItTip: "「サラーが24-25の得点王。リヴァプール優勝の原動力」って言うと最新シーズンのスタッツを知ってる。"),
        QuizQuestion(sport: "プレミアリーグ", category: "2024-25", question: "2024-25シーズンで最多クリーンシート（ゴールデングローブ）を記録したのは？", scenario: nil, options: ["ダビド・ラヤ", "マッツ・セルス", "アリソン", "ジョーダン・ピックフォード"], correctIndex: 1, explanation: "2024-25シーズンはノッティンガムのマッツ・セルスが最多クリーンシート。", fakeItTip: "「セルスがノッティンガムでクリーンシート最多。ラヤはアーセナルで同率だった」って言うと詳細を知ってる。"),
        QuizQuestion(sport: "プレミアリーグ", category: "2024-25", question: "2024-25シーズンでUCL出場権を獲得しなかったクラブは？", scenario: nil, options: ["アーセナル", "チェルシー", "マンチェスター・ユナイテッド", "ニューカッスル"], correctIndex: 2, explanation: "2024-25シーズン、マンチェスター・ユナイテッドはUCL出場権を獲得できなかった。", fakeItTip: "「マンUは24-25で欧州大会出場なし。テン・ハーグ解任後も低迷」って言うと今シーズンの動向を知ってる。"),
        QuizQuestion(sport: "プレミアリーグ", category: "にわかテスト", question: "ビッグ6に含まれないクラブは？", scenario: nil, options: ["マンチェスター・ユナイテッド", "チェルシー", "リヴァプール", "ニューカッスル"], correctIndex: 3, explanation: "ビッグ6はシティ、ユナイテッド、リヴァプール、アーセナル、チェルシー、トッテナム。ニューカッスルは近年強化されたが伝統的には含まれない。", fakeItTip: "「ビッグ6は伝統的な6クラブ。ニューカッスルはPIF買収後に台頭」って言うとクラブの歴史を知ってる。"),
        QuizQuestion(sport: "プレミアリーグ", category: "にわかテスト", question: "マンチェスター・シティの監督ペップ・グアルディオラの特徴的な戦術は？", scenario: nil, options: ["カウンター重視", "ポゼッションサッカー", "猫足守備", "ロングボール"], correctIndex: 1, explanation: "ペップ・グアルディオラはポゼッションサッカーの極致を追求。可変フォーメーションも特徴。", fakeItTip: "「ペップはポゼッションの極致。4-2-3-1から3-2-4-1まで可変」って言うと戦術に詳しい。"),
        QuizQuestion(sport: "プレミアリーグ", category: "にわかテスト", question: "アーセナルが無敗優勝したシーズンは何シーズン？", scenario: nil, options: ["1997-98", "2001-02", "2003-04", "2007-08"], correctIndex: 2, explanation: "アーセナルは2003-04シーズンに無敗優勝。通称「インビンシブルズ」（無敵艦隊）。", fakeItTip: "「アーセナルの03-04はインビンシブルズ。ヴェンゲル監督時代」って言うと歴史に詳しい。"),
        QuizQuestion(sport: "プレミアリーグ", category: "にわかテスト", question: "2024-25シーズンの監督交代で、解任されたマンチェスター・ユナイテッドの監督は？", scenario: nil, options: ["オレ・グunnar・スールシャール", "ラルフ・ラングニック", "エリック・テン・ハーグ", "ルーベン・アモリム"], correctIndex: 2, explanation: "2024-25シーズン、エリック・テン・ハーグが10月28日に解任（14位）。後任はルーベン・アモリム。", fakeItTip: "「テン・ハーグは10月に解任されてアモリムが後任。14位の時点で」って言うとシーズンの動向を知ってる。"),
        QuizQuestion(sport: "プレミアリーグ", category: "にわかテスト", question: "リヴァプールの2024-25シーズンの監督は？", scenario: nil, options: ["ユルゲン・クロップ", "ブレンダン・ロジャーズ", "アーネ・スロット", "ラファエル・ベニテス"], correctIndex: 2, explanation: "2024-25シーズンはアーネ・スロットが監督。デビューシーズンで優勝を果たした。", fakeItTip: "「スロット監督はデビューシーズンで20回目のリーグ優勝。クロップの後任」って言うと移行期の知識もある。"),
        QuizQuestion(sport: "プレミアリーグ", category: "にわかテスト", question: "チェルシーの2024-25シーズンの特徴は？", scenario: nil, options: ["ベテラン中心", "若手大量獲得の「ブルー・プロジェクト」", "監督不変", "守備重視"], correctIndex: 1, explanation: "チェルシーは若手大量獲得の「ブルー・プロジェクト」を展開。監督も若手重視。", fakeItTip: "「チェルシーはブループロジェクトで若手大量獲得。コール・パーマーが活躍」って言うと最新のチーム事情を知ってる。"),
        QuizQuestion(sport: "プレミアリーグ", category: "にわかテスト", question: "プレミアリーグの前身リーグは？", scenario: nil, options: ["フットボールリーグ", "チャンピオンシップ", "リーグ1", "リーグ2"], correctIndex: 0, explanation: "プレミアリーグの前身はフットボールリーグ（Football League）。1888年に設立された。", fakeItTip: "「プレミアの前身はフットボールリーグ。92年にビッグ5が離脱してプレミア設立」って言うと歴史に詳しい。"),
        QuizQuestion(sport: "プレミアリーグ", category: "にわかテスト", question: "1992-93シーズンのプレミア初ゴールを決めたのは？", scenario: nil, options: ["アラン・シアラー", "エリック・カントナ", "ブライアン・ディーン", "ライアン・ギグス"], correctIndex: 2, explanation: "プレミアリーグ最初のゴールは、シェフィールド・ユナイテッドのブライアン・ディーンが決めた。", fakeItTip: "「プレミア初ゴールはシェフィールドUのブライアン・ディーン。92-93シーズン」って言うと歴史の細部を知ってる。"),

        // MARK: 妖怪ウォッチ
        QuizQuestion(sport: "妖怪ウォッチ", category: "基本知識", question: "妖怪ウォッチのゲーム初作の発売日は？", scenario: nil, options: ["2012年7月11日", "2013年7月11日", "2014年7月11日", "2015年7月11日"], correctIndex: 1, explanation: "2013年7月11日に3DSソフト『妖怪ウォッチ』が発売された。", fakeItTip: "「13年7月11日発売。初期は右肩下がりで14年アニメ放送後にブーム」って言うと展開を知ってる。"),
        QuizQuestion(sport: "妖怪ウォッチ", category: "基本知識", question: "妖怪ウォッチのテレビアニメ放送開始日は？", scenario: nil, options: ["2013年1月8日", "2014年1月8日", "2015年1月8日", "2016年1月8日"], correctIndex: 1, explanation: "2014年1月8日にテレビアニメ版が放送開始。これをきっかけに社会現象的ブームとなった。", fakeItTip: "「14年1月8日アニメ開始。それまで低迷してたのが一躍ブームに」って言うと正確。"),
        QuizQuestion(sport: "妖怪ウォッチ", category: "基本知識", question: "妖怪ウォッチの開発会社は？", scenario: nil, options: ["任天堂", "バンダイナムコ", "レベルファイブ", "カプコン"], correctIndex: 2, explanation: "妖怪ウォッチはレベルファイブが開発。日野晃博が代表。", fakeItTip: "「レベルファイブの日野晃博がプロデュース。イナズマイレブンやダンボール戦機も同社」って言うと会社まで知ってる。"),
        QuizQuestion(sport: "妖怪ウォッチ", category: "基本知識", question: "コミカライズ連載が開始された雑誌は？", scenario: nil, options: ["週刊少年ジャンプ", "月刊コロコロコミック", "ちゃお", "週刊少年マガジン"], correctIndex: 1, explanation: "2012年12月15日に『月刊コロコロコミック』でコミカライズ連載開始。ゲームより一足早く。", fakeItTip: "「コロコロで小西紀行先生が漫画連載。ゲームより早く開始」って言うとメディア展開を知ってる。"),
        QuizQuestion(sport: "妖怪ウォッチ", category: "キャラクター", question: "主人公のパートナーである妖怪執事の名前は？", scenario: nil, options: ["ジバニャン", "コマさん", "ウィスパー", "ブシニャン"], correctIndex: 2, explanation: "ウィスパーは妖怪執事で主人公のパートナー。常に主人公のそばにいる。", fakeItTip: "「ウィスパーは妖怪執事でパートナー。ジバニャンはシリーズ顔役」って違いを説明できると詳しい。"),
        QuizQuestion(sport: "妖怪ウォッチ", category: "キャラクター", question: "シリーズの顔的存在である猫型妖怪は？", scenario: nil, options: ["ウィスパー", "ジバニャン", "コマさん", "フユニャン"], correctIndex: 1, explanation: "ジバニャンはシリーズの顔的存在。赤いジバニャンが有名。", fakeItTip: "「ジバニャンは顔役で赤い猫妖怪。ひとだま火を放つ」って言うと基礎知識を知ってる。"),
        QuizQuestion(sport: "妖怪ウォッチ", category: "シリーズ", question: "初映画のタイトルは？", scenario: nil, options: ["映画 妖怪ウォッチ 誕生の秘密だニャン!", "映画 妖怪ウォッチ エンマ大王と5つの物語だニャン!", "妖怪ウォッチ シャドウサイド 鬼王の復活", "妖怪ウォッチ♪ ジバニャン VS 小宇宙人"], correctIndex: 0, explanation: "2014年12月20日に初映画『映画 妖怪ウォッチ 誕生の秘密だニャン!』公開。2日間で16億円を記録。", fakeItTip: "「初映画は誕生の秘密だニャン。14年12月公開で東宝史上最高記録」って言うと興行成績まで知ってる。"),
        QuizQuestion(sport: "妖怪ウォッチ", category: "シリーズ", question: "妖怪ウォッチ2のサブタイトルは？", scenario: nil, options: ["赤猫団/白犬隊", "元祖/本家", "スシ/テンプラ", "真打"], correctIndex: 1, explanation: "『妖怪ウォッチ2』は「元祖/本家」が最初の2バージョン。その後「真打」が発売された。", fakeItTip: "「2は元祖・本家・真打の3バージョン。真打はマイナーチェンジ版」って言うとゲーム詳しい。"),
        QuizQuestion(sport: "妖怪ウォッチ", category: "シリーズ", question: "『妖怪ウォッチ4』が発売されたプラットフォームは？", scenario: nil, options: ["3DSのみ", "Switch", "Switch/PS4", "iOS/Android"], correctIndex: 2, explanation: "『妖怪ウォッチ4++』はSwitch/PS4で発売。シリーズ初のPS4展開。", fakeItTip: "「4++はSwitchとPS4。シリーズ初のPS4展開」って言うとハード展開を知ってる。"),
        QuizQuestion(sport: "妖怪ウォッチ", category: "シリーズ", question: "第65回NHK紅白歌合戦で披露されたのはいつ？", scenario: nil, options: ["2013年", "2014年", "2015年", "2016年"], correctIndex: 1, explanation: "2014年12月31日の第65回NHK紅白歌合戦で本作のキャラクターや楽曲を披露する企画コーナーが設けられた。", fakeItTip: "「14年紅白で妖怪ウォッチコーナーが設けられた。社会現象の頂点」って言うと流行の時期を知ってる。"),
        QuizQuestion(sport: "妖怪ウォッチ", category: "にわかテスト", question: "シリーズ10周年があったのは？", scenario: nil, options: ["2021年", "2022年", "2023年", "2024年"], correctIndex: 2, explanation: "2023年にシリーズ10周年。復刻版玩具などが発売された。同年でアニメ・玩具等のメディア展開は一旦休止。", fakeItTip: "「2023年で10周年。同年にアニメ・玩具は休止。ぷにぷには継続」って言うと最新情報を知ってる。"),
        QuizQuestion(sport: "妖怪ウォッチ", category: "にわかテスト", question: "スマートフォンリメイク版がリリースされたのは？", scenario: nil, options: ["2019年", "2020年", "2021年", "2022年"], correctIndex: 2, explanation: "2021年7月10日にスマートフォンリメイク版がリリースされた。", fakeItTip: "「スマホリメイクは2021年7月10日。Switch版も同年」って正確に言えると詳しい。"),
        QuizQuestion(sport: "妖怪ウォッチ", category: "にわかテスト", question: "『妖怪ウォッチ ぷにぷに』のジャンルは？", scenario: nil, options: ["RPG", "アクション", "パズル", "リズム"], correctIndex: 2, explanation: "『妖怪ウォッチ ぷにぷに』はiOS/Android向けパズルゲーム。2015年にリリース。", fakeItTip: "「ぷにぷにはスマホのパズルゲーム。派生作品で人気が高い」って言うと派生作品まで知ってる。"),
        QuizQuestion(sport: "妖怪ウォッチ", category: "にわかテスト", question: "『妖怪ウォッチバスターズ』の発売年は？", scenario: nil, options: ["2014年", "2015年", "2016年", "2017年"], correctIndex: 1, explanation: "『妖怪ウォッチバスターズ 赤猫団/白犬隊』は2015年7月11日に発売。", fakeItTip: "「バスターズは15年発売。赤猫団と白犬隊の2バージョン」って言うとスピンオフを知ってる。")
    ]
}

struct KnowledgeQuizView: View {
    @AppStorage("quizBestScore") private var bestScore: Int = 0
    @AppStorage("quizTotalPlayed") private var totalPlayed: Int = 0
    @State private var questions: [QuizQuestion] = []
    @State private var current = 0
    @State private var selected: Int? = nil
    @State private var score = 0
    @State private var showExp = false
    @State private var catFilter = "すべて"
    @State private var sportFilter = "すべて"
    @State private var started = false
    @State private var done = false
    private let cats = ["すべて", "基本知識", "状況判断", "にわかテスト"]
    private let sports = ["すべて", "サッカー", "バレーボール", "バスケットボール", "弓道", "ONE PIECE", "プレミアリーグ", "妖怪ウォッチ"]

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()
                if !started {
                    setupView
                } else if !done {
                    qView
                } else {
                    resultView
                }
            }
            .navigationTitle("知識クイズ")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var setupView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                VStack(spacing: 12) {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundStyle(LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing))
                    Text("スポーツ知識クイズ")
                        .font(.system(size: 18, weight: .bold))
                    Text("基本知識・状況判断・にわかテストで実力チェック")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(20)
                .background(cardBg(.orange))
                .padding(.horizontal, 16)

                statCard

                VStack(alignment: .leading, spacing: 10) {
                    Text("ジャンル")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 20)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(sports, id: \.self) { s in
                                chip(s, sportFilter == s, .blue) { sportFilter = s }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    Text("カテゴリー")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(cats, id: \.self) { c in
                                chip(c, catFilter == c, .orange) { catFilter = c }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }

                Button {
                    startQuiz()
                } label: {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("クイズスタート (\(filteredQuestions().count)問)")
                    }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .cornerRadius(16)
                    .shadow(color: .orange.opacity(0.4), radius: 10, x: 0, y: 5)
                }
                .padding(.top, 10)

                if bestScore > 0 {
                    VStack(spacing: 8) {
                        Text("前回の最高スコア: \(bestScore)点")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                        Text("総プレイ回数: \(totalPlayed)回")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 8)
                }
            }
            .padding(.vertical, 20)
        }
    }

    private var statCard: some View {
        HStack(spacing: 16) {
            statTile("全部", "\(QuizData.all.count)", "questionmark.circle.fill", .blue)
            statTile("最高", "\(bestScore)", "star.circle.fill", .yellow)
            statTile("回数", "\(totalPlayed)", "number.circle.fill", .green)
        }
        .padding(.horizontal, 16)
    }

    private func statTile(_ title: String, _ value: String, _ icon: String, _ color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(cardBg(color))
    }

    private var qView: some View {
        let q = questions[current]
        return ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                progressBar

                VStack(spacing: 12) {
                    HStack {
                        Text(q.sport)
                            .font(.system(size: 12, weight: .bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(.blue.opacity(0.12))
                            .foregroundColor(.blue)
                            .cornerRadius(8)
                        Text(q.category)
                            .font(.system(size: 12, weight: .bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(.orange.opacity(0.12))
                            .foregroundColor(.orange)
                            .cornerRadius(8)
                        Spacer()
                        Text("\(current + 1)/\(questions.count)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.secondary)
                    }

                    Text(q.question)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if let sc = q.scenario {
                        Text(sc)
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(Color(.tertiarySystemGroupedBackground))
                            .cornerRadius(10)
                    }
                }
                .padding(16)
                .background(cardBg(.blue))

                VStack(spacing: 10) {
                    ForEach(0..<q.options.count, id: \.self) { i in
                        optionButton(i)
                    }
                }
                .padding(.horizontal, 16)

                if showExp {
                    explanationCard
                }
            }
            .padding(.vertical, 20)
        }
    }

    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(.tertiarySystemGroupedBackground))
                    .frame(height: 8)
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing))
                    .frame(width: geo.size.width * CGFloat(current + (showExp ? 1 : 0)) / CGFloat(questions.count), height: 8)
            }
        }
        .frame(height: 8)
        .padding(.horizontal, 16)
    }

    private func optionButton(_ i: Int) -> some View {
        let q = questions[current]
        let correct = i == q.correctIndex
        let show = selected != nil
        let bg: Color = {
            guard show else { return Color(.secondarySystemGroupedBackground) }
            if correct { return .green.opacity(0.15) }
            if selected == i && !correct { return .red.opacity(0.15) }
            return Color(.secondarySystemGroupedBackground)
        }()
        let border: Color = {
            guard show else { return .clear }
            if correct { return .green }
            if selected == i && !correct { return .red }
            return .clear
        }()

        return Button {
            guard selected == nil else { return }
            selected = i
            if correct { score += 1 }
            showExp = true
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(show ? (correct ? .green : (selected == i ? .red : .gray)) : .blue.opacity(0.15))
                        .frame(width: 28, height: 28)
                    Text("\(String(Character(UnicodeScalar(0x41 + i)!)))")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(show ? .white : .blue)
                }
                Text(q.options[i])
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
                Spacer()
                if show {
                    Image(systemName: correct ? "checkmark.circle.fill" : (selected == i ? "xmark.circle.fill" : ""))
                        .foregroundColor(correct ? .green : .red)
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(bg)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(border, lineWidth: 2)
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(show)
    }

    private var explanationCard: some View {
        let q = questions[current]
        return VStack(alignment: .leading, spacing: 12) {
            Text("解説")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.primary)
            Text(q.explanation)
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .lineSpacing(3)

            Divider()

            HStack(spacing: 6) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.yellow)
                Text("にわかバレないコツ")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.orange)
            }
            Text(q.fakeItTip)
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .lineSpacing(3)

            Button {
                nextQuestion()
            } label: {
                Text(current < questions.count - 1 ? "次の問題 →" : "結果を見る")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .cornerRadius(14)
            }
        }
        .padding(16)
        .background(cardBg(.yellow))
        .padding(.horizontal, 16)
    }

    private var resultView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                VStack(spacing: 12) {
                    Image(systemName: score >= questions.count / 2 ? "trophy.fill" : "book.fill")
                        .font(.system(size: 56, weight: .bold))
                        .foregroundStyle(LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing))

                    Text("クイズ結果")
                        .font(.system(size: 20, weight: .bold))

                    Text("\(score) / \(questions.count) 点")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(LinearGradient(colors: [.orange, .red], startPoint: .top, endPoint: .bottom))

                    Text(resultMessage)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(24)
                .background(cardBg(.orange))
                .padding(.horizontal, 16)

                if score < questions.count {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("おすすめ")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 20)

                        VStack(spacing: 8) {
                            recoRow(icon: "sportscourt.fill", title: "スポーツ知識を復習", color: .green)
                            recoRow(icon: "arrow.clockwise", title: "もう一度挑戦", color: .blue)
                        }
                        .padding(.horizontal, 16)
                    }
                }

                Button {
                    reset()
                } label: {
                    Text("もう一度挑戦する")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .cornerRadius(14)
                }
                .padding(.horizontal, 16)
            }
            .padding(.vertical, 30)
        }
    }

    private var resultMessage: String {
        let pct = Double(score) / Double(max(questions.count, 1))
        if pct >= 1.0 { return "パーフェクト！あなたはマスターです！" }
        if pct >= 0.8 { return "素晴らしい！にわかっぽく見えません！" }
        if pct >= 0.6 { return "なかなかの実力者。もう少しで完璧！" }
        if pct >= 0.4 { return "まだまだ勉強が必要かも。知識を復習しよう！" }
        return "初心者でも大丈夫。知識をためて再挑戦！"
    }

    private func recoRow(icon: String, title: String, color: Color) -> some View {
        Button {
            reset()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(color)
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            .padding(14)
            .background(cardBg(color))
        }
        .buttonStyle(.plain)
    }

    private func chip(_ text: String, _ active: Bool, _ color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 13, weight: active ? .bold : .medium))
                .foregroundColor(active ? .white : color)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(active ? color : color.opacity(0.1))
                .cornerRadius(20)
        }
        .buttonStyle(.plain)
    }

    private func cardBg(_ accent: Color) -> some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color(.secondarySystemGroupedBackground))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(LinearGradient(colors: [accent.opacity(0.25), accent.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
            )
    }

    private func filteredQuestions() -> [QuizQuestion] {
        QuizData.all.filter {
            (sportFilter == "すべて" || $0.sport == sportFilter) &&
            (catFilter == "すべて" || $0.category == catFilter)
        }
    }

    private func startQuiz() {
        questions = filteredQuestions().shuffled()
        current = 0
        score = 0
        selected = nil
        showExp = false
        started = true
        done = false
    }

    private func nextQuestion() {
        if current < questions.count - 1 {
            current += 1
            selected = nil
            showExp = false
        } else {
            done = true
            totalPlayed += 1
            if score > bestScore { bestScore = score }
        }
    }

    private func reset() {
        started = false
        done = false
    }
}

#Preview {
    KnowledgeQuizView()
}
