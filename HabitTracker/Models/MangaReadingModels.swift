import Foundation
import SwiftData
import SwiftUI

// MARK: - Manga Reading Plan
@Model
final class MangaReadingPlan {
    var id: UUID
    var name: String
    var author: String?
    var startDate: Date
    var targetEndDate: Date?
    var isActive: Bool
    var createdAt: Date
    var linkedHabitId: UUID?
    var dailyTargetVolumes: Int // 1日の目標巻数

    @Relationship(deleteRule: .cascade, inverse: \MangaVolume.plan)
    var volumes: [MangaVolume] = []

    @Relationship(deleteRule: .cascade, inverse: \MangaReadingLog.plan)
    var logs: [MangaReadingLog] = []

    init(id: UUID = UUID(), name: String, author: String? = nil,
         startDate: Date = Date(), targetEndDate: Date? = nil,
         isActive: Bool = true, linkedHabitId: UUID? = nil,
         dailyTargetVolumes: Int = 1) {
        self.id = id
        self.name = name
        self.author = author
        self.startDate = startDate
        self.targetEndDate = targetEndDate
        self.isActive = isActive
        self.createdAt = Date()
        self.linkedHabitId = linkedHabitId
        self.dailyTargetVolumes = dailyTargetVolumes
    }

    var completedVolumesCount: Int {
        volumes.filter { $0.isCompleted }.count
    }

    var totalVolumesCount: Int {
        volumes.count
    }

    var progressPercent: Double {
        guard totalVolumesCount > 0 else { return 0 }
        return Double(completedVolumesCount) / Double(totalVolumesCount)
    }

    // MARK: - Episode-based progress
    var totalEpisodesCount: Int {
        volumes.reduce(0) { $0 + max($1.totalEpisodes, 0) }
    }

    var completedEpisodesCount: Int {
        volumes.reduce(0) { $0 + min($1.completedEpisodes, $1.totalEpisodes) }
    }

    var episodeProgressPercent: Double {
        let total = totalEpisodesCount
        guard total > 0 else { return 0 }
        return Double(completedEpisodesCount) / Double(total)
    }

    var nextEpisodeToRead: (volume: MangaVolume, episode: Int)? {
        let sortedVolumes = volumes.sorted { $0.order < $1.order }
        for volume in sortedVolumes {
            let total = max(volume.totalEpisodes, 0)
            if !volume.isCompleted || volume.completedEpisodes < total {
                let nextEpisode = min(volume.completedEpisodes + 1, total)
                if total > 0 && nextEpisode <= total {
                    return (volume, nextEpisode)
                }
            }
        }
        return nil
    }

    var isCompleted: Bool {
        completedVolumesCount >= totalVolumesCount && totalVolumesCount > 0
    }

    var remainingVolumesCount: Int {
        totalVolumesCount - completedVolumesCount
    }

    var estimatedDaysRemaining: Int? {
        guard dailyTargetVolumes > 0, remainingVolumesCount > 0 else { return nil }
        return (remainingVolumesCount + dailyTargetVolumes - 1) / dailyTargetVolumes
    }

    var nextVolumeToRead: MangaVolume? {
        volumes.sorted { $0.order < $1.order }.first { !$0.isCompleted }
    }
}

// MARK: - Manga Volume
@Model
final class MangaVolume {
    var id: UUID
    var volumeNumber: Int
    var title: String?
    var isCompleted: Bool
    var completedDate: Date?
    var order: Int
    var notes: String?

    // MARK: - Episode tracking
    var totalEpisodes: Int
    var completedEpisodes: Int

    var plan: MangaReadingPlan?

    init(id: UUID = UUID(), volumeNumber: Int, title: String? = nil,
         isCompleted: Bool = false, order: Int = 0, notes: String? = nil,
         totalEpisodes: Int = 0, completedEpisodes: Int = 0) {
        self.id = id
        self.volumeNumber = volumeNumber
        self.title = title
        self.isCompleted = isCompleted
        self.order = order
        self.notes = notes
        self.totalEpisodes = totalEpisodes
        self.completedEpisodes = completedEpisodes
    }

    var episodeProgressPercent: Double {
        guard totalEpisodes > 0 else { return 0 }
        return Double(min(completedEpisodes, totalEpisodes)) / Double(totalEpisodes)
    }
}

// MARK: - Manga Reading Log
@Model
final class MangaReadingLog {
    var id: UUID
    var date: Date
    var volumeNumbers: [Int]
    var notes: String?
    var durationMinutes: Int
    var isLinkedToHabit: Bool

    var plan: MangaReadingPlan?

    init(id: UUID = UUID(), date: Date, volumeNumbers: [Int] = [],
         notes: String? = nil, durationMinutes: Int = 0,
         isLinkedToHabit: Bool = false) {
        self.id = id
        self.date = date
        self.volumeNumbers = volumeNumbers
        self.notes = notes
        self.durationMinutes = durationMinutes
        self.isLinkedToHabit = isLinkedToHabit
    }
}

// MARK: - Manga Template
struct MangaTemplate: Identifiable {
    let id = UUID()
    let name: String
    let author: String
    let volumes: [(number: Int, title: String?, totalEpisodes: Int)]
    let estimatedDailyVolumes: Int
    let genre: String?
}

enum MangaTemplateLibrary {
    static let deathNote: MangaTemplate = MangaTemplate(
        name: "DEATH NOTE",
        author: "大場つぐみ・小畑健",
        volumes: [
            (1, "バイト", 9),
            (2, "合流", 9),
            (3, "激走", 9),
            (4, "恋心", 9),
            (5, "白紙", 9),
            (6, "給与", 9),
            (7, "零", 9),
            (8, "的", 9),
            (9, "接触", 9),
            (10, "削除", 9),
            (11, "同心", 9),
            (12, "完", 9),
            (13, "HOW TO READ 13", 0)
        ],
        estimatedDailyVolumes: 2,
        genre: "サスペンス"
    )

    static let onePiece: MangaTemplate = MangaTemplate(
        name: "ONE PIECE",
        author: "尾田栄一郎",
        volumes: onePieceVolumes(),
        estimatedDailyVolumes: 1,
        genre: "少年冒険"
    )

    static let all: [MangaTemplate] = [deathNote, onePiece]

    private static func onePieceVolumes() -> [(Int, String?, Int)] {
        var volumes: [(Int, String?, Int)] = []
        let arcGroups: [(range: ClosedRange<Int>, label: String, episodesPerVolume: Int)] = [
            (1...3, "East Blue", 11),
            (4...12, "アラバスタ", 11),
            (13...23, "空島・スカイピア", 10),
            (24...32, "ウォーターセブン", 10),
            (33...45, "スリラーバーク〜頂上戦争", 10),
            (46...61, "新世界前半", 10),
            (62...70, "魚人島〜ドレスローザ", 10),
            (71...82, "ゾウ〜ホールケーキアイランド", 10),
            (83...90, "ワノ国", 10),
            (91...102, "ワノ国決戦", 10),
            (103...110, "エッグヘッド", 10)
        ]
        for (range, label, episodes) in arcGroups {
            for n in range {
                volumes.append((n, n == range.lowerBound ? label : nil, episodes))
            }
        }
        return volumes
    }
}
