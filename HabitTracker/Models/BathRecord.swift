import Foundation
import SwiftUI

struct BathRecord: Identifiable, Codable {
    let id: UUID
    var startTime: Date
    var endTime: Date
    var temperature: Int? // 水温 (任意)
    var satisfaction: BathSatisfaction
    var notes: String
    
    init(id: UUID = UUID(), startTime: Date, endTime: Date, temperature: Int? = nil, satisfaction: BathSatisfaction = .good, notes: String = "") {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.temperature = temperature
        self.satisfaction = satisfaction
        self.notes = notes
    }
    
    var duration: TimeInterval {
        endTime.timeIntervalSince(startTime)
    }
    
    var durationMinutes: Int {
        Int(duration / 60.0)
    }
    
    var durationFormatted: String {
        let mins = durationMinutes
        if mins < 60 {
            return "\(mins)分"
        }
        let h = mins / 60
        let m = mins % 60
        return "\(h)時間\(m)分"
    }
}

enum BathSatisfaction: String, Codable, CaseIterable {
    case great = "great"
    case good = "good"
    case fair = "fair"
    case poor = "poor"
    
    var displayName: String {
        switch self {
        case .great: return "最高"
        case .good: return "良い"
        case .fair: return "普通"
        case .poor: return "イマイチ"
        }
    }
    
    var emoji: String {
        switch self {
        case .great: return "🤩"
        case .good: return "😊"
        case .fair: return "😐"
        case .poor: return "😣"
        }
    }
    
    var color: Color {
        switch self {
        case .great: return .pink
        case .good: return .blue
        case .fair: return .orange
        case .poor: return .gray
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
