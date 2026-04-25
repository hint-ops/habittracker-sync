import Foundation
import SwiftData
import SwiftUI

enum MovieGenre: String, CaseIterable, Codable {
    case action = "アクション"
    case adventure = "アドベンチャー"
    case animation = "アニメ"
    case comedy = "コメディ"
    case crime = "犯罪・サスペンス"
    case documentary = "ドキュメンタリー"
    case drama = "ドラマ"
    case family = "ファミリー"
    case fantasy = "ファンタジー"
    case horror = "ホラー"
    case musical = "ミュージカル"
    case mystery = "ミステリー"
    case romance = "ロマンス"
    case scifi = "SF"
    case thriller = "スリラー"
    case war = "戦争"
    case western = "西部劇"
    case indie = "インディーズ"
    case japanese = "日本映画"
    case foreign = "海外映画"
    case superhero = "スーパーヒーロー"
    case noir = "フィルムノワール"
    case psychological = "心理"
    case sliceOfLife = "日常・青春"

    var icon: String {
        switch self {
        case .action: return "bolt.fill"
        case .adventure: return "mountain.fill"
        case .animation: return "paintbrush.fill"
        case .comedy: return "face.smiling.fill"
        case .crime: return "magnifyingglass"
        case .documentary: return "video.fill"
        case .drama: return "theatermasks.fill"
        case .family: return "figure.2.and.child.holdinghands"
        case .fantasy: return "wand.and.stars"
        case .horror: return "exclamationmark.triangle.fill"
        case .musical: return "music.note"
        case .mystery: return "questionmark.circle.fill"
        case .romance: return "heart.fill"
        case .scifi: return "cpu.fill"
        case .thriller: return "eye.fill"
        case .war: return "shield.fill"
        case .western: return "sun.haze.fill"
        case .indie: return "sparkles"
        case .japanese: return "j.circle.fill"
        case .foreign: return "globe"
        case .superhero: return "star.fill"
        case .noir: return "moon.fill"
        case .psychological: return "brain.head.profile"
        case .sliceOfLife: return "house.fill"
        }
    }

    var color: Color {
        switch self {
        case .action: return .red
        case .adventure: return .cyan
        case .animation: return .orange
        case .comedy: return .yellow
        case .crime: return .gray
        case .documentary: return .mint
        case .drama: return .indigo
        case .family: return .pink
        case .fantasy: return .purple
        case .horror: return .black
        case .musical: return .orange
        case .mystery: return .blue
        case .romance: return .pink
        case .scifi: return .green
        case .thriller: return .secondary
        case .war: return .brown
        case .western: return .orange
        case .indie: return .teal
        case .japanese: return .red
        case .foreign: return .blue
        case .superhero: return .yellow
        case .noir: return .black
        case .psychological: return .purple
        case .sliceOfLife: return .blue
        }
    }
}

@Model
final class MovieRecord {
    var id: UUID
    var title: String
    var director: String?
    var releaseYear: Int?
    var genres: [String]
    var rating: Int
    var review: String?
    var watchedDate: Date
    var watchLocation: String?
    var streamingService: String?
    var isRewatch: Bool
    var createdAt: Date
    var tags: [String]
    var posterEmoji: String?

    init(id: UUID = UUID(), title: String, director: String? = nil, releaseYear: Int? = nil, genres: [String] = [], rating: Int = 0, review: String? = nil, watchedDate: Date = Date(), watchLocation: String? = nil, streamingService: String? = nil, isRewatch: Bool = false, tags: [String] = [], posterEmoji: String? = nil) {
        self.id = id
        self.title = title
        self.director = director
        self.releaseYear = releaseYear
        self.genres = genres
        self.rating = max(0, min(5, rating))
        self.review = review
        self.watchedDate = watchedDate
        self.watchLocation = watchLocation
        self.streamingService = streamingService
        self.isRewatch = isRewatch
        self.createdAt = Date()
        self.tags = tags
        self.posterEmoji = posterEmoji
    }

    var genreEnums: [MovieGenre] { genres.compactMap { MovieGenre(rawValue: $0) } }
}

@Model
final class WatchlistItem {
    var id: UUID
    var title: String
    var director: String?
    var releaseYear: Int?
    var genres: [String]
    var priority: Int
    var note: String?
    var addedDate: Date
    var isWatched: Bool
    var recommendedReason: String?
    var source: String?

    init(id: UUID = UUID(), title: String, director: String? = nil, releaseYear: Int? = nil, genres: [String] = [], priority: Int = 2, note: String? = nil, recommendedReason: String? = nil, source: String? = nil) {
        self.id = id; self.title = title; self.director = director; self.releaseYear = releaseYear
        self.genres = genres; self.priority = max(1, min(3, priority)); self.note = note
        self.addedDate = Date(); self.isWatched = false; self.recommendedReason = recommendedReason; self.source = source
    }
}

struct CuratedMovie: Identifiable {
    let id = UUID()
    let title: String
    let director: String
    let year: Int
    let genres: [MovieGenre]
    let description: String
    let emoji: String
    let tags: [String]
}

extension CuratedMovie {
    static let allMovies: [CuratedMovie] = [
        CuratedMovie(title: "ショーシャンクの空に", director: "フランク・ダラボン", year: 1994, genres: [.drama], description: "希望と友情の物語", emoji: "🔑", tags: ["感動", "名作"]),
        CuratedMovie(title: "ゴッドファーザー", director: "フランシス・フォード・コッポラ", year: 1972, genres: [.crime, .drama], description: "マフィア家族の栄光と崩壊", emoji: "🌹", tags: ["名作"]),
        CuratedMovie(title: "ダークナイト", director: "クリストファー・ノーラン", year: 2008, genres: [.action, .crime], description: "ヒーロー映画の到達点", emoji: "🦇", tags: ["傑作"]),
        CuratedMovie(title: "パルプ・フィクション", director: "タランティーノ", year: 1994, genres: [.crime, .drama], description: "時系列を崩した犯罪譚", emoji: "🍔", tags: ["カルト"]),
        CuratedMovie(title: "ファイト・クラブ", director: "デビッド・フィンチャー", year: 1999, genres: [.drama, .psychological], description: "消費社会への反抗", emoji: "🧼", tags: ["衝撃の結末"]),
        CuratedMovie(title: "フォレスト・ガンプ", director: "ロバート・ゼメキス", year: 1994, genres: [.drama, .romance, .comedy], description: "純粋な男が歴史を駆け抜ける", emoji: "🍫", tags: ["感動"]),
        CuratedMovie(title: "インセプション", director: "ノーラン", year: 2010, genres: [.scifi, .action, .thriller], description: "夢の中の夢", emoji: "🌀", tags: ["SF"]),
        CuratedMovie(title: "マトリックス", director: "ウォシャウスキー姉妹", year: 1999, genres: [.scifi, .action], description: "仮想現実の発見", emoji: "💊", tags: ["SF"]),
        CuratedMovie(title: "千と千尋の神隠し", director: "宮崎駿", year: 2001, genres: [.animation, .fantasy, .japanese], description: "神々の世界での成長", emoji: "🐉", tags: ["ジブリ"]),
        CuratedMovie(title: "七人の侍", director: "黒澤明", year: 1954, genres: [.action, .drama, .japanese], description: "時代劇アクションの金字塔", emoji: "⚔️", tags: ["時代劇"]),
        CuratedMovie(title: "君の名は。", director: "新海誠", year: 2016, genres: [.animation, .romance, .japanese], description: "入れ替わりから始まる恋", emoji: "☄️", tags: ["アニメ"]),
        CuratedMovie(title: "万引き家族", director: "是枝裕和", year: 2018, genres: [.drama, .japanese], description: "血の繋がらない家族", emoji: "🏠", tags: ["日本映画"]),
        CuratedMovie(title: "シン・ゴジラ", director: "庵野秀明", year: 2016, genres: [.scifi, .thriller, .japanese], description: "政治ドラマとしての怪獣映画", emoji: "🦖", tags: ["日本映画"]),
        CuratedMovie(title: "容疑者Xの献身", director: "西谷弘", year: 2008, genres: [.mystery, .drama, .japanese], description: "究極の愛と論理", emoji: "📐", tags: ["ミステリー"]),
        CuratedMovie(title: "ムルホランド・ドライブ", director: "デビッド・リンチ", year: 2001, genres: [.mystery, .thriller, .psychological], description: "夢と現実の境界", emoji: "🔷", tags: ["カルト"]),
        CuratedMovie(title: "エターナル・サンシャイン", director: "ミシェル・ゴンドリー", year: 2004, genres: [.romance, .scifi, .drama], description: "記憶を消す技術と恋愛", emoji: "💭", tags: ["恋愛"]),
        CuratedMovie(title: "2001年宇宙の旅", director: "キューブリック", year: 1968, genres: [.scifi, .adventure], description: "人類の進化を描く詩的SF", emoji: "🛰️", tags: ["SF"]),
        CuratedMovie(title: "ブレードランナー 2049", director: "デニス・ヴィルヌーヴ", year: 2017, genres: [.scifi, .thriller], description: "究極の映像美", emoji: "🌃", tags: ["映像美"]),
        CuratedMovie(title: "アメリ", director: "ジャン＝ピエール・ジュネ", year: 2001, genres: [.comedy, .romance, .foreign], description: "色彩が爆発するファンタジー", emoji: "🎈", tags: ["恋愛"]),
        CuratedMovie(title: "グッドフェローズ", director: "マーティン・スコセッシ", year: 1990, genres: [.crime, .drama], description: "リアルなマフィアの生き様", emoji: "🗽", tags: ["犯罪"]),
        CuratedMovie(title: "サイレンス・オブ・ザ・ラム", director: "ジョナサン・デミ", year: 1991, genres: [.crime, .thriller, .horror], description: "天才犯罪者との心理戦", emoji: "🦋", tags: ["サスペンス"]),
        CuratedMovie(title: "スタンド・バイ・ミー", director: "ロブ・ライナー", year: 1986, genres: [.drama, .adventure], description: "12歳の夏の冒険", emoji: "🛤️", tags: ["青春"]),
        CuratedMovie(title: "アバウト・タイム", director: "リチャード・カーティス", year: 2013, genres: [.romance, .comedy, .fantasy], description: "時間を操る恋愛", emoji: "⏰", tags: ["恋愛"]),
        CuratedMovie(title: "グランド・ブダペスト・ホテル", director: "ウェス・アンダーソン", year: 2014, genres: [.comedy, .adventure, .drama], description: "対称美の世界", emoji: "🏨", tags: ["映像美"]),
        CuratedMovie(title: "レオン", director: "リュック・ベッソン", year: 1994, genres: [.action, .crime, .drama], description: "殺し屋と少女の絆", emoji: "🌿", tags: ["アクション"]),
        CuratedMovie(title: "バック・トゥ・ザ・フューチャー", director: "ロバート・ゼメキス", year: 1985, genres: [.scifi, .comedy, .adventure], description: "タイムトラベルの決定版", emoji: "🚗", tags: ["SF"]),
        CuratedMovie(title: "パラサイト 半地下の家族", director: "ポン・ジュノ", year: 2019, genres: [.thriller, .comedy, .drama], description: "貧富の階層を描く傑作", emoji: "🏠", tags: ["社会派"]),
        CuratedMovie(title: "ラ・ラ・ランド", director: "デイミアン・シャゼル", year: 2016, genres: [.musical, .romance, .drama], description: "夢と恋のミュージカル", emoji: "🎹", tags: ["ミュージカル"]),
        CuratedMovie(title: "ハリー・ポッターと賢者の石", director: "クリス・コロンバス", year: 2001, genres: [.fantasy, .adventure, .family], description: "魔法世界への入り口", emoji: "⚡", tags: ["ファンタジー"]),
        CuratedMovie(title: "時をかける少女", director: "細田守", year: 2006, genres: [.animation, .romance, .scifi, .japanese], description: "時間跳跃で恋を知る少女", emoji: "⏳", tags: ["アニメ"]),
        CuratedMovie(title: "アキラ", director: "大友克洋", year: 1988, genres: [.animation, .scifi, .action, .japanese], description: "近未来の暴走", emoji: "🏍️", tags: ["アニメ"]),
        CuratedMovie(title: "おくりびと", director: "滝田洋二郎", year: 2008, genres: [.drama, .japanese], description: "納棺師の仕事と死生観", emoji: "🎻", tags: ["日本映画"]),
        CuratedMovie(title: "ワンス・アポン・ア・タイム・イン・ハリウッド", director: "タランティーノ", year: 2019, genres: [.comedy, .drama], description: "1969年のハリウッド", emoji: "🎬", tags: ["カルト"]),
        CuratedMovie(title: "ソーシャル・ネットワーク", director: "デビッド・フィンチャー", year: 2010, genres: [.drama], description: "Facebook創業の裏側", emoji: "💻", tags: ["脚本"]),
        CuratedMovie(title: "グレイテスト・ショーマン", director: "マイケル・グレーシー", year: 2017, genres: [.musical, .drama], description: "サーカス興行主の生涯", emoji: "🎪", tags: ["ミュージカル"]),
        CuratedMovie(title: "ミッドサマー", director: "アリ・アスター", year: 2019, genres: [.horror, .psychological, .drama], description: "白昼の恐怖", emoji: "🌸", tags: ["ホラー"]),
        CuratedMovie(title: "君に届け", director: "熊澤尚人", year: 2010, genres: [.romance, .sliceOfLife, .japanese], description: "不器用な青春恋愛", emoji: "💌", tags: ["恋愛"]),
        CuratedMovie(title: "カールじいさんの空飛ぶ家", director: "ピート・ドクター", year: 2009, genres: [.animation, .adventure, .family], description: "冒険への旅立ち", emoji: "🏠", tags: ["アニメ"]),
        CuratedMovie(title: "そして父になる", director: "是枝裕和", year: 2013, genres: [.drama, .family, .japanese], description: "6年間育てた子が別人だったら", emoji: "👨‍👦", tags: ["日本映画"]),
        CuratedMovie(title: "デトロイト・メタル・シティ", director: "李相日", year: 2008, genres: [.comedy, .drama, .japanese], description: "カオスな笑い", emoji: "🤘", tags: ["コメディ"]),
        CuratedMovie(title: "イージー・ライダー", director: "デニス・ホッパー", year: 1969, genres: [.drama, .adventure], description: "自由を求めてアメリカを横断", emoji: "🏍️", tags: ["カルト"]),
        CuratedMovie(title: "カーズ", director: "ジョン・ラセター", year: 2006, genres: [.animation, .comedy, .family], description: "レースカーの友情物語", emoji: "🏎️", tags: ["アニメ"]),
        CuratedMovie(title: "トイ・ストーリー", director: "ジョン・ラセター", year: 1995, genres: [.animation, .comedy, .family], description: "おもちゃの冒険", emoji: "🤠", tags: ["アニメ"]),
        CuratedMovie(title: "モンスターズ・インク", director: "ピート・ドクター", year: 2001, genres: [.animation, .comedy, .family], description: "恐怖は電力になる世界", emoji: "👹", tags: ["アニメ"]),
        CuratedMovie(title: "バットマン ビギンズ", director: "ノーラン", year: 2005, genres: [.action, .drama, .superhero], description: "ブルース・ウェインの起源", emoji: "🦇", tags: ["アクション"]),
        CuratedMovie(title: "ホエア・ザ・クローバーズ・エンド", director: "ゲン・セア", year: 2020, genres: [.drama, .japanese], description: "介護と青春の現在地", emoji: "🍀", tags: ["日本映画"]),
        CuratedMovie(title: "ドライブ・マイ・カー", director: "濱口竜介", year: 2021, genres: [.drama, .japanese], description: "演劇と喪失のロードムービー", emoji: "🚗", tags: ["日本映画"]),
        CuratedMovie(title: "海街Diary", director: "是枝裕和", year: 2015, genres: [.drama, .sliceOfLife, .japanese], description: "鎌倉の4姉妹の日常", emoji: "🌸", tags: ["日常"]),
        CuratedMovie(title: "HER", director: "スパイク・ジョーンズ", year: 2013, genres: [.romance, .scifi, .drama], description: "AIとの恋愛", emoji: "💻", tags: ["恋愛"]),
        CuratedMovie(title: "マッドマックス 怒りのデス・ロード", director: "ジョージ・ミラー", year: 2015, genres: [.action, .scifi, .adventure], description: "砂漠のカーチェイス映画の到達点", emoji: "🏜️", tags: ["アクション"]),
        CuratedMovie(title: "秒速5センチメートル", director: "新海誠", year: 2007, genres: [.animation, .romance, .sliceOfLife, .japanese], description: "距離と時間が引き裂く恋", emoji: "🌸", tags: ["アニメ"]),
        CuratedMovie(title: "天空の城ラピュタ", director: "宮崎駿", year: 1986, genres: [.animation, .adventure, .fantasy, .japanese], description: "空に浮かぶ島を探す冒険", emoji: "☁️", tags: ["ジブリ"]),
    ]
}
