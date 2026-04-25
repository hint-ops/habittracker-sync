import Foundation
import SwiftData
import SwiftUI

// MARK: - Piano Practice Plan
@Model
final class PianoPracticePlan {
    var id: UUID
    var name: String
    var createdAt: Date
    var isActive: Bool
    var linkedHabitId: UUID?

    @Relationship(deleteRule: .cascade, inverse: \PianoTargetPiece.plan)
    var targetPieces: [PianoTargetPiece] = []

    @Relationship(deleteRule: .cascade, inverse: \PianoBasicExercise.plan)
    var basicExercises: [PianoBasicExercise] = []

    @Relationship(deleteRule: .cascade, inverse: \PianoPracticeStep.plan)
    var practiceSteps: [PianoPracticeStep] = []

    init(id: UUID = UUID(), name: String, isActive: Bool = true, linkedHabitId: UUID? = nil) {
        self.id = id
        self.name = name
        self.createdAt = Date()
        self.isActive = isActive
        self.linkedHabitId = linkedHabitId
    }

    var completedStepsCount: Int {
        practiceSteps.filter(\.isCompleted).count
    }

    var completedPiecesCount: Int {
        targetPieces.filter(\.isCompleted).count
    }
}

// MARK: - Target Piece (何を弾きたいか)
@Model
final class PianoTargetPiece {
    var id: UUID
    var title: String
    var composer: String?
    var difficulty: String? // 入門/初級/中級/上級
    var isCompleted: Bool
    var order: Int
    var notes: String?
    var targetDate: Date?

    var plan: PianoPracticePlan?

    init(id: UUID = UUID(), title: String, composer: String? = nil, difficulty: String? = nil,
         isCompleted: Bool = false, order: Int = 0, notes: String? = nil, targetDate: Date? = nil) {
        self.id = id
        self.title = title
        self.composer = composer
        self.difficulty = difficulty
        self.isCompleted = isCompleted
        self.order = order
        self.notes = notes
        self.targetDate = targetDate
    }
}

// MARK: - Basic Exercise (基礎練習は何をするべきか)
@Model
final class PianoBasicExercise {
    var id: UUID
    var name: String
    var categoryRawValue: String // scales, arpeggios, etude, sightReading, earTraining, etc.
    var durationMinutes: Int
    var frequencyPerWeek: Int
    var isActive: Bool
    var order: Int
    var notes: String?

    var plan: PianoPracticePlan?

    init(id: UUID = UUID(), name: String, category: PianoExerciseCategory = .scales,
         durationMinutes: Int = 15, frequencyPerWeek: Int = 7, isActive: Bool = true,
         order: Int = 0, notes: String? = nil) {
        self.id = id
        self.name = name
        self.categoryRawValue = category.rawValue
        self.durationMinutes = durationMinutes
        self.frequencyPerWeek = frequencyPerWeek
        self.isActive = isActive
        self.order = order
        self.notes = notes
    }

    var category: PianoExerciseCategory {
        get { PianoExerciseCategory(rawValue: categoryRawValue) ?? .scales }
        set { categoryRawValue = newValue.rawValue }
    }
}

enum PianoExerciseCategory: String, CaseIterable, Codable {
    case scales = "scales"
    case arpeggios = "arpeggios"
    case etude = "etude"
    case sightReading = "sightReading"
    case earTraining = "earTraining"
    case fingerExercise = "fingerExercise"
    case chord = "chord"
    case improvisation = "improvisation"

    var displayName: String {
        switch self {
        case .scales: return "スケール"
        case .arpeggios: return "アルペジオ"
        case .etude: return "エチュード"
        case .sightReading: return "譜読み"
        case .earTraining: return "耳トレ"
        case .fingerExercise: return "指のトレーニング"
        case .chord: return "コード"
        case .improvisation: return "即興"
        }
    }

    var icon: String {
        switch self {
        case .scales: return "arrow.left.arrow.right"
        case .arpeggios: return "waveform"
        case .etude: return "music.note"
        case .sightReading: return "eye.fill"
        case .earTraining: return "ear.fill"
        case .fingerExercise: return "hand.tap.fill"
        case .chord: return "rectangle.stack.fill"
        case .improvisation: return "wand.and.stars"
        }
    }

    var color: Color {
        switch self {
        case .scales: return .blue
        case .arpeggios: return .cyan
        case .etude: return .purple
        case .sightReading: return .green
        case .earTraining: return .orange
        case .fingerExercise: return .pink
        case .chord: return .indigo
        case .improvisation: return .yellow
        }
    }
}

// MARK: - Practice Step (どの順番で何を達成するべきか)
@Model
final class PianoPracticeStep {
    var id: UUID
    var title: String
    var descriptionText: String?
    var isCompleted: Bool
    var order: Int
    var targetDate: Date?
    var completedDate: Date?

    var plan: PianoPracticePlan?

    init(id: UUID = UUID(), title: String, description: String? = nil,
         isCompleted: Bool = false, order: Int = 0, targetDate: Date? = nil) {
        self.id = id
        self.title = title
        self.descriptionText = description
        self.isCompleted = isCompleted
        self.order = order
        self.targetDate = targetDate
    }
}

// MARK: - Daily Practice Log
@Model
final class PianoDailyLog {
    var id: UUID
    var date: Date
    var exercisedItems: [String] // exercise IDs
    var practicedPieces: [String] // piece IDs
    var durationMinutes: Int
    var notes: String?
    var isLinkedToHabit: Bool

    init(id: UUID = UUID(), date: Date, exercisedItems: [String] = [], practicedPieces: [String] = [],
         durationMinutes: Int = 0, notes: String? = nil, isLinkedToHabit: Bool = false) {
        self.id = id
        self.date = date
        self.exercisedItems = exercisedItems
        self.practicedPieces = practicedPieces
        self.durationMinutes = durationMinutes
        self.notes = notes
        self.isLinkedToHabit = isLinkedToHabit
    }
}

// MARK: - Piano Template (Support)
struct PianoTemplate: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let estimatedWeeks: Int
    let dailyMinutes: Int
    let targetPieces: [(title: String, composer: String?, difficulty: String)]
    let basicExercises: [(name: String, category: PianoExerciseCategory, minutes: Int, frequencyPerWeek: Int)]
    let steps: [(title: String, description: String)]
    let tips: [String]
}

enum PianoTemplateLibrary {
    static let all: [PianoTemplate] = [
        PianoTemplate(
            name: "初級スターター",
            description: "基礎からステップアップし、簡単な曲を弾けるようになる8週間プラン",
            estimatedWeeks: 8, dailyMinutes: 20,
            targetPieces: [
                ("きらきら星変奏曲", nil, "入門"),
                ("バイエル No.50", nil, "入門"),
                ("ミニヨン", nil, "初級")
            ],
            basicExercises: [
                ("C/Gメジャー ハ長調音階", .scales, 5, 7),
                ("簡単アルペジオ C-G-E-G", .arpeggios, 5, 5),
                ("指の独立トレーニング バイエル1-20", .fingerExercise, 5, 7),
                ("簡単な譜読み（音符当て）", .sightReading, 5, 3)
            ],
            steps: [
                ("手の形と椅子の位置を覚える", "指は丸めて、手首は鍵盤と同じ高さに"),
                ("白鍵の音名を覚える", "C-D-E-F-G-A-Bの位置を確認"),
                ("簡単なメロディを両手で弾く", "きらきら星を両手で弾けるように"),
                ("音階をスムーズに弾く", "親指のアンダー・パスを意識"),
                ("アルペジオで和音を感じる", "C-E-Gの響きを耳で覚える"),
                ("初めての曲を完成させる", "ミニヨンをテンポよく弾く")
            ],
            tips: ["毎日短時間でも継続することが上達の近道", "最初はゆっくり正確に", "手首や肩が上がらないように注意"]
        ),
        PianoTemplate(
            name: "中級ブレイクスルー",
            description: "表情豊かな演奏とスケール・アルペジオ拡張を目指す12週間プラン",
            estimatedWeeks: 12, dailyMinutes: 45,
            targetPieces: [
                ("クレメンティ ソナチネ Op.36 No.1", nil, "中級"),
                ("バッカージェ・ミニョーレ", nil, "中級"),
                ("ビゼー アルルの女", nil, "中上級")
            ],
            basicExercises: [
                ("全12調の長音階", .scales, 10, 7),
                ("全12調の短音階", .scales, 10, 5),
                ("broken chord（和音分解）", .arpeggios, 8, 7),
                ("ツェルニー 30番", .etude, 10, 6),
                ("即興でコード進行", .improvisation, 5, 2),
                ("難易度UPの譜読み", .sightReading, 5, 3)
            ],
            steps: [
                ("黒鍵を含む調を覚える", "嬰・変の違いと指番号の切り替え"),
                ("音の強弱（ダイナミクス）を制御", "p と f の差を意識して練習"),
                ("ペダルの基本を覚える", "音が濁らないタイミングで切り替え"),
                ("アルペジオで和声感を養う", "転回形も含めて弾く"),
                ("エチュードで指の速さを上げる", "メトロノームで少しずつテンポUP"),
                ("表情をつけて曲を完成させる", "クレシェンド・デクレシェンドを入れる")
            ],
            tips: ["メトロノームを使い無理なく5BPMずつ上げる", "録音して客観的に聴く", "難しい箇所だけを切り取って繰り返し"]
        ),
        PianoTemplate(
            name: "上級マスター",
            description: "高度な技巧と音楽性を磨く16週間の本格プラン",
            estimatedWeeks: 16, dailyMinutes: 60,
            targetPieces: [
                ("ショパン ノクターン Op.9 No.2", "ショパン", "上級"),
                ("ベートーヴェン 悲愴ソナタ 第2楽章", "ベートーヴェン", "上級"),
                ("ドビュッシー アラベスク", "ドビュッシー", "上級")
            ],
            basicExercises: [
                ("全24調の長短音階 4オクターブ", .scales, 15, 7),
                ("全24調の和音分解 4オクターブ", .arpeggios, 15, 7),
                ("ショパン エチュード", .etude, 15, 6),
                ("耳コピ（メロディ聞き取り）", .earTraining, 10, 3),
                ("コードボイシング（ジャズ）", .chord, 10, 2),
                ("即興セッション", .improvisation, 10, 2),
                ("オーケストラ譜読み", .sightReading, 10, 3)
            ],
            steps: [
                ("全調の音階・アルペジオを完璧に", "指番号を意識しないで弾けるレベル"),
                ("楽句の起伏を設計する", "旋律のピークと谷を見つける"),
                ("音色を変化させるタッチを習得", "指先・指腹・手の重さの使い分け"),
                ("ラブルの練習", "同音反復を滑らかに"),
                ("オクターブの正確さを追求", "手首の柔らかさと指の拡張"),
                ("音楽史の文脈で作品を理解", "作曲者の意図と時代背景を調べる")
            ],
            tips: ["演奏会や動画に向けて目標を設定する", "スロープラクティスで神経を鍛える", "体の使い方（重心・腕の重さ）に注意"]
        )
    ]
}
