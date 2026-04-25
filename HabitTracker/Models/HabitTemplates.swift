import Foundation
import SwiftUI

// MARK: - Habit Template Models
struct HabitTemplate: Identifiable, Codable {
    let id: UUID
    let name: String
    let emoji: String
    let description: String
    let category: HabitCategory
    let difficulty: TemplateDifficulty
    let durationDays: Int
    let habits: [TemplateHabit]
    let schedule: TemplateSchedule
    let tips: [String]
    let benefits: [String]
    let author: TemplateAuthor
    let popularity: Int
    let rating: Double
    let reviewCount: Int
    let featured: Bool
    let premium: Bool
    let tags: [String]
    
    init(id: UUID = UUID(), name: String, emoji: String, description: String, category: HabitCategory, difficulty: TemplateDifficulty, durationDays: Int, habits: [TemplateHabit], schedule: TemplateSchedule, tips: [String], benefits: [String], author: TemplateAuthor, popularity: Int = 0, rating: Double = 0, reviewCount: Int = 0, featured: Bool = false, premium: Bool = false, tags: [String] = []) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.description = description
        self.category = category
        self.difficulty = difficulty
        self.durationDays = durationDays
        self.habits = habits
        self.schedule = schedule
        self.tips = tips
        self.benefits = benefits
        self.author = author
        self.popularity = popularity
        self.rating = rating
        self.reviewCount = reviewCount
        self.featured = featured
        self.premium = premium
        self.tags = tags
    }
}

struct TemplateHabit: Codable {
    let name: String
    let emoji: String
    let targetDays: [WeekDay]
    let duration: Int? // in minutes
    let reminderTime: String? // HH:mm format
    let notes: String
}

struct TemplateSchedule: Codable {
    let type: ScheduleType
    let phases: [TemplatePhase]?
    let intensityCurve: IntensityCurve
}

enum ScheduleType: String, Codable {
    case gradual = "gradual"
    case intensive = "intensive"
    case flexible = "flexible"
    case strict = "strict"
}

enum IntensityCurve: String, Codable {
    case linear = "linear"
    case exponential = "exponential"
    case wave = "wave"
    case plateau = "plateau"
}

struct TemplatePhase: Codable {
    let name: String
    let durationDays: Int
    let habits: [TemplateHabit]
    let description: String
}

enum TemplateDifficulty: String, Codable, CaseIterable {
    case beginner = "beginner"
    case intermediate = "intermediate"
    case advanced = "advanced"
    case expert = "expert"
    
    var displayName: String {
        switch self {
        case .beginner: return "初級"
        case .intermediate: return "中級"
        case .advanced: return "上級"
        case .expert: return "エキスパート"
        }
    }
    
    var color: Color {
        switch self {
        case .beginner: return .green
        case .intermediate: return .blue
        case .advanced: return .orange
        case .expert: return .purple
        }
    }
}

struct TemplateAuthor: Codable {
    let name: String
    let title: String
    let bio: String
    let imageUrl: String?
    let verified: Bool
    let specialty: String?
}

// MARK: - Pre-built Templates Data
struct TemplateLibrary {
    static let shared = TemplateLibrary()
    
    let templates: [HabitTemplate] = [
        // Morning Routine
        HabitTemplate(
            name: "朝のルーティン - 最高の1日を始める",
            emoji: "🌅",
            description: "成功する人の朝の習慣を取り入れた30日プログラム。朝の時間を有効活用して、1日の生産性を最大化します。",
            category: .productivity,
            difficulty: .beginner,
            durationDays: 30,
            habits: [
                TemplateHabit(name: "早起き", emoji: "🌅", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: nil, reminderTime: "06:00", notes: "同じ時間に起きることが重要です"),
                TemplateHabit(name: "水を飲む", emoji: "💧", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: nil, reminderTime: "06:05", notes: "朝一番の水は体の代謝を活性化します"),
                TemplateHabit(name: "軽い運動", emoji: "🤸", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: 10, reminderTime: "06:15", notes: "ストレッチや軽いヨガで体を目覚めさせます"),
                TemplateHabit(name: "瞑想", emoji: "🧘", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: 5, reminderTime: "06:30", notes: "心を落ち着けて1日の方向性を確認"),
                TemplateHabit(name: "日記を書く", emoji: "📓", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: 5, reminderTime: "06:40", notes: "感謝の気持ちや目標を記録します")
            ],
            schedule: TemplateSchedule(type: .gradual, phases: nil, intensityCurve: .linear),
            tips: [
                "寝る前にスマホを見ない",
                "朝日を浴びる",
                "朝食は必ず摂る",
                "前日の夜に準備する"
            ],
            benefits: [
                "生産性が向上する",
                "ストレスが減少する",
                "メンタルヘルスが改善する",
                "時間管理が上手くなる"
            ],
            author: TemplateAuthor(name: "田中健一", title: "認定ライフコーチ", bio: "10年以上のコーチング経験を持つ。朝のルーティン専門家として、世界中で10,000人以上を指導。", imageUrl: nil, verified: true, specialty: "朝活・時間管理"),
            popularity: 12500,
            rating: 4.8,
            reviewCount: 2300,
            featured: true,
            premium: false,
            tags: ["朝活", "生産性", "初心者向け", "人気"]
        ),
        
        // Fitness Program
        HabitTemplate(
            name: "30日フィットネスチャレンジ",
            emoji: "💪",
            description: "運動初心者でも始められる、段階的に強度を上げる30日間の運動プログラム。週3回の効率的なトレーニングで体を引き締めます。",
            category: .fitness,
            difficulty: .intermediate,
            durationDays: 30,
            habits: [
                TemplateHabit(name: "筋トレ", emoji: "🏋️", targetDays: [.monday, .wednesday, .friday], duration: 30, reminderTime: "18:00", notes: "週3回、全身を鍛えるワークアウト"),
                TemplateHabit(name: "有酸素運動", emoji: "🏃", targetDays: [.tuesday, .thursday, .saturday], duration: 20, reminderTime: "07:00", notes: "ジョギング、ウォーキング、または自転車"),
                TemplateHabit(name: "ストレッチ", emoji: "🤸", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: 10, reminderTime: "22:00", notes: "寝る前のストレッチで筋肉をリラックス"),
                TemplateHabit(name: "水分補給", emoji: "💧", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: nil, reminderTime: nil, notes: "1日2リットルの水を目標に")
            ],
            schedule: TemplateSchedule(
                type: .gradual,
                phases: [
                    TemplatePhase(name: "適応期", durationDays: 7, habits: [], description: "軽い運動で体を慣らします"),
                    TemplatePhase(name: "強化期", durationDays: 14, habits: [], description: "運動強度を上げて筋力をつけます"),
                    TemplatePhase(name: "定着期", durationDays: 9, habits: [], description: "習慣として定着させます")
                ],
                intensityCurve: .exponential
            ),
            tips: [
                "無理せず自分のペースで",
                "筋肉痛は成長のサイン",
                "休養も大切です",
                "栄養バランスも意識"
            ],
            benefits: [
                "筋力が向上する",
                "基礎代謝が上がる",
                "睡眠の質が改善する",
                "自信がつく"
            ],
            author: TemplateAuthor(name: "佐藤美咲", title: "パーソナルトレーナー", bio: "フィットネスインストラクターとして15年の経験。初心者向けプログラムの専門家。", imageUrl: nil, verified: true, specialty: "フィットネス・ダイエット"),
            popularity: 9800,
            rating: 4.7,
            reviewCount: 1800,
            featured: true,
            premium: false,
            tags: ["運動", "健康", "ダイエット", "フィットネス"]
        ),
        
        // Mindfulness & Meditation
        HabitTemplate(
            name: "瞑想習慣 - 心の平穏を取り戻す",
            emoji: "🧘",
            description: "ストレス社会で生きる現代人のための瞑想入門プログラム。毎日数分の瞑想で心の余裕を取り戻します。",
            category: .mindfulness,
            difficulty: .beginner,
            durationDays: 21,
            habits: [
                TemplateHabit(name: "朝の瞑想", emoji: "🌅", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: 5, reminderTime: "07:00", notes: "1日を穏やかに始めるための朝瞑想"),
                TemplateHabit(name: "深呼吸", emoji: "🌬️", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday], duration: 3, reminderTime: "12:00", notes: "昼休みにリセット"),
                TemplateHabit(name: "夕方の瞑想", emoji: "🌆", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: 10, reminderTime: "18:00", notes: "仕事終わりの切り替え"),
                TemplateHabit(name: "寝前瞑想", emoji: "🌙", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: 15, reminderTime: "22:00", notes: "良質な睡眠のために")
            ],
            schedule: TemplateSchedule(type: .flexible, phases: nil, intensityCurve: .plateau),
            tips: [
                "無理に空気を払わない",
                "思考が浮かんでもOK",
                "快適な姿勢を選ぶ",
                "音楽を使っても良い"
            ],
            benefits: [
                "ストレスが軽減する",
                "集中力が向上する",
                "睡眠の質が改善する",
                "心の平穏が得られる"
            ],
            author: TemplateAuthor(name: "山田禅師", title: "マインドフルネス指導者", bio: "25年の瞑想経験を持つ指導者。企業向けマインドフルネスプログラムも展開中。", imageUrl: nil, verified: true, specialty: "瞑想・マインドフルネス"),
            popularity: 7500,
            rating: 4.9,
            reviewCount: 1200,
            featured: false,
            premium: false,
            tags: ["瞑想", "マインドフルネス", "リラックス", "メンタルヘルス"]
        ),
        
        // Reading Challenge
        HabitTemplate(
            name: "毎日読書30分 - 知識の習慣",
            emoji: "📚",
            description: "1年で50冊の本を読むための読書習慣プログラム。毎日30分の読書で、知識と教養を広げます。",
            category: .learning,
            difficulty: .beginner,
            durationDays: 30,
            habits: [
                TemplateHabit(name: "朝の読書", emoji: "📖", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday], duration: 15, reminderTime: "07:30", notes: "朝の30分で1日の学びを始める"),
                TemplateHabit(name: "寝前の読書", emoji: "📚", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: 30, reminderTime: "21:30", notes: "スマホの代わりに本を手に取る"),
                TemplateHabit(name: "読書ノート", emoji: "✍️", targetDays: [.sunday], duration: 20, reminderTime: "10:00", notes: "週に1度、読んだ内容を振り返る")
            ],
            schedule: TemplateSchedule(type: .gradual, phases: nil, intensityCurve: .linear),
            tips: [
                "スマホを遠ざける",
                "興味のある本から始める",
                "読書リストを作る",
                "無理に読まない"
            ],
            benefits: [
                "知識が増える",
                "語彙力が向上する",
                "集中力がつく",
                "創造力が刺激される"
            ],
            author: TemplateAuthor(name: "鈴木健二", title: "読書コーチ", bio: "年間100冊の本を読む読書家。読書習慣を通じて人生を変えた経験を持つ。", imageUrl: nil, verified: true, specialty: "読書・学習法"),
            popularity: 5200,
            rating: 4.6,
            reviewCount: 890,
            featured: false,
            premium: false,
            tags: ["読書", "学習", "教養", "自己啓発"]
        ),
        
        // Early Rising Challenge
        HabitTemplate(
            name: "早起きチャレンジ - 朝型人間になる",
            emoji: "🌄",
            description: "夜型生活から朝型生活へ。早起き習慣をつけることで、1日の生産性と幸福感を高めます。",
            category: .productivity,
            difficulty: .intermediate,
            durationDays: 21,
            habits: [
                TemplateHabit(name: "5時に起床", emoji: "⏰", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: nil, reminderTime: "05:00", notes: "週7日同じ時間に起きる"),
                TemplateHabit(name: "朝日を浴びる", emoji: "☀️", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: 10, reminderTime: "05:15", notes: "体内時計をリセット"),
                TemplateHabit(name: "22時に就寝", emoji: "🛏️", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: nil, reminderTime: "21:30", notes: "7時間の睡眠を確保")
            ],
            schedule: TemplateSchedule(type: .strict, phases: [
                TemplatePhase(name: "適応期", durationDays: 7, habits: [], description: "徐々に起床時間を早めます"),
                TemplatePhase(name: "定着期", durationDays: 14, habits: [], description: "朝型習慣を確立します")
            ], intensityCurve: .linear),
            tips: [
                "段階的に起床時間を早める",
                "寝る前のスマホは禁止",
                "朝の楽しみを作る",
                "週末も同じリズムを守る"
            ],
            benefits: [
                "1日が長く感じる",
                "朝の集中力が高い",
                "自律神経が整う",
                "睡眠の質が向上する"
            ],
            author: TemplateAuthor(name: "高橋早苗", title: "睡眠コンシェルジュ", bio: "睡眠の専門家として15年。朝型生活のメリットを広く啓蒙している。", imageUrl: nil, verified: true, specialty: "睡眠・早起き"),
            popularity: 8900,
            rating: 4.5,
            reviewCount: 1500,
            featured: true,
            premium: false,
            tags: ["早起き", "睡眠", "生産性", "朝活"]
        ),
        
        // Daily Bath Routine
        HabitTemplate(
            name: "毎日の入浴 - リラックス習慣",
            emoji: "🛁",
            description: "毎日の入浴を習慣化し、心身のリフレッシュと質の高い睡眠を手に入れましょう",
            category: .health,
            difficulty: .beginner,
            durationDays: 14,
            habits: [
                TemplateHabit(name: "お風呂に入る", emoji: "🛁", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: 20, reminderTime: "21:00", notes: "寝る90分前が理想。ゆっくり体を温めましょう"),
                TemplateHabit(name: "入浴後の水分補給", emoji: "💧", targetDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday], duration: nil, reminderTime: nil, notes: "お風呂上がりに1杯の水を")
            ],
            schedule: TemplateSchedule(type: .gradual, phases: nil, intensityCurve: .linear),
            tips: [
                "寝る90分前の入浴が理想",
                "ぬるめのお湯でゆっくり温める",
                "スマホはお風呂場に持ち込まない",
                "入浴後は軽くストレッチ"
            ],
            benefits: [
                "睡眠の質が向上する",
                "自律神経が整う",
                "副交感神経が優位になりリラックスできる",
                "肌の状態が改善する"
            ],
            author: TemplateAuthor(name: "佐藤美咲", title: "パーソナルトレーナー", bio: "フィットネスインストラクターとして15年。リカバリーと睡眠の専門家。", imageUrl: nil, verified: true, specialty: "リラックス・睡眠"),
            popularity: 7600,
            rating: 4.7,
            reviewCount: 1100,
            featured: true,
            premium: false,
            tags: ["お風呂", "リラックス", "睡眠", "健康"]
        )
    ]
    
    func getFeaturedTemplates() -> [HabitTemplate] {
        return templates.filter { $0.featured }
    }
    
    func getTemplatesByCategory(_ category: HabitCategory) -> [HabitTemplate] {
        return templates.filter { $0.category == category }
    }
    
    func getTemplatesByDifficulty(_ difficulty: TemplateDifficulty) -> [HabitTemplate] {
        return templates.filter { $0.difficulty == difficulty }
    }
    
    func getPopularTemplates() -> [HabitTemplate] {
        return templates.sorted { $0.popularity > $1.popularity }
    }
    
    func searchTemplates(query: String) -> [HabitTemplate] {
        return templates.filter { template in
            template.name.localizedCaseInsensitiveContains(query) ||
            template.description.localizedCaseInsensitiveContains(query) ||
            template.tags.contains { $0.localizedCaseInsensitiveContains(query) }
        }
    }
}

enum WeekDay: String, Codable, CaseIterable {
    case monday = "monday"
    case tuesday = "tuesday"
    case wednesday = "wednesday"
    case thursday = "thursday"
    case friday = "friday"
    case saturday = "saturday"
    case sunday = "sunday"
}
