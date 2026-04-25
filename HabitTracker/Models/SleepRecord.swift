import Foundation
import SwiftUI

struct SleepRecord: Identifiable, Codable {
    let id: UUID
    var bedTime: Date
    var wakeTime: Date
    var quality: SleepQuality
    var notes: String
    
    init(id: UUID = UUID(), bedTime: Date, wakeTime: Date, quality: SleepQuality = .good, notes: String = "") {
        self.id = id
        self.bedTime = bedTime
        self.wakeTime = wakeTime
        self.quality = quality
        self.notes = notes
    }
    
    var duration: TimeInterval {
        wakeTime.timeIntervalSince(bedTime)
    }
    
    var durationHours: Double {
        duration / 3600.0
    }
    
    var durationFormatted: String {
        let hours = Int(durationHours)
        let minutes = Int((durationHours - Double(hours)) * 60)
        return "\(hours)時間\(minutes)分"
    }
}

enum SleepQuality: String, Codable, CaseIterable {
    case great = "great"
    case good = "good"
    case fair = "fair"
    case poor = "poor"
    
    var displayName: String {
        switch self {
        case .great: return "最高"
        case .good: return "良い"
        case .fair: return "普通"
        case .poor: return "悪い"
        }
    }
    
    var emoji: String {
        switch self {
        case .great: return "😴"
        case .good: return "🙂"
        case .fair: return "😐"
        case .poor: return "😫"
        }
    }
    
    var color: Color {
        switch self {
        case .great: return .purple
        case .good: return .blue
        case .fair: return .orange
        case .poor: return .red
        }
    }
    
    var icon: String {
        switch self {
        case .great: return "moon.stars.fill"
        case .good: return "moon.fill"
        case .fair: return "moon.haze.fill"
        case .poor: return "cloud.moon.fill"
        }
    }

    var score: Double {
        switch self {
        case .great: return 4
        case .good: return 3
        case .fair: return 2
        case .poor: return 1
        }
    }
}
