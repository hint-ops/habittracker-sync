import Foundation
import SwiftData
import SwiftUI

@Model
final class DiaryEntry {
    var id: UUID
    var date: Date
    var content: String
    var moodRawValue: String
    var tags: [String]
    var createdAt: Date
    var updatedAt: Date
    var photoData: [Data] // Photo attachments
    
    @Relationship(deleteRule: .cascade, inverse: \DiaryStamp.entry)
    var stamps: [DiaryStamp] = []
    
    var voiceMemoData: Data? // Voice memo
    var drawingData: Data? // Drawing/sketch
    var location: String? // Location tag
    var weatherRawValue: String? // Weather tracking
    
    @Transient
    var mood: Mood {
        get { Mood(rawValue: moodRawValue) ?? .neutral }
        set { moodRawValue = newValue.rawValue }
    }
    
    @Transient
    var weather: WeatherType? {
        get {
            guard let rawValue = weatherRawValue else { return nil }
            return WeatherType(rawValue: rawValue)
        }
        set { weatherRawValue = newValue?.rawValue }
    }
    
    init(id: UUID = UUID(), date: Date = Date(), content: String, moodRawValue: String = Mood.neutral.rawValue, tags: [String] = [], photoData: [Data] = []) {
        self.id = id
        self.date = date
        self.content = content
        self.moodRawValue = moodRawValue
        self.tags = tags
        self.createdAt = Date()
        self.updatedAt = Date()
        self.photoData = photoData
        self.voiceMemoData = nil
        self.drawingData = nil
        self.location = nil
        self.weatherRawValue = nil
    }
}

enum Mood: String, Codable, CaseIterable {
    case amazing = "amazing"
    case good = "good"
    case neutral = "neutral"
    case bad = "bad"
    case terrible = "terrible"
    
    var emoji: String {
        switch self {
        case .amazing: return "🤩"
        case .good: return "😊"
        case .neutral: return "😐"
        case .bad: return "😔"
        case .terrible: return "😢"
        }
    }
    
    var displayName: String {
        switch self {
        case .amazing: return "最高"
        case .good: return "良い"
        case .neutral: return "普通"
        case .bad: return "悪い"
        case .terrible: return "最悪"
        }
    }
    
    var color: Color {
        switch self {
        case .amazing: return Color(red: 255/255, green: 193/255, blue: 7/255)
        case .good: return Color(red: 76/255, green: 175/255, blue: 80/255)
        case .neutral: return Color(red: 158/255, green: 158/255, blue: 158/255)
        case .bad: return Color(red: 255/255, green: 152/255, blue: 0/255)
        case .terrible: return Color(red: 244/255, green: 67/255, blue: 54/255)
        }
    }
}

// MARK: - Diary Stamp
@Model
final class DiaryStamp {
    var id: UUID
    var emoji: String
    var x: Double // Position in percentage (0-1)
    var y: Double
    var scale: Double
    var rotation: Double
    
    var entry: DiaryEntry?
    
    init(id: UUID = UUID(), emoji: String, x: Double, y: Double, scale: Double = 1.0, rotation: Double = 0) {
        self.id = id
        self.emoji = emoji
        self.x = x
        self.y = y
        self.scale = scale
        self.rotation = rotation
    }
}

// MARK: - Weather Type
enum WeatherType: String, Codable, CaseIterable {
    case sunny = "sunny"
    case cloudy = "cloudy"
    case rainy = "rainy"
    case snowy = "snowy"
    case stormy = "stormy"
    
    var emoji: String {
        switch self {
        case .sunny: return "☀️"
        case .cloudy: return "☁️"
        case .rainy: return "🌧️"
        case .snowy: return "❄️"
        case .stormy: return "⛈️"
        }
    }
    
    var displayName: String {
        switch self {
        case .sunny: return "晴れ"
        case .cloudy: return "曇り"
        case .rainy: return "雨"
        case .snowy: return "雪"
        case .stormy: return "嵐"
        }
    }
}

// MARK: - Available Stamps
struct StampCollection {
    static let allStamps = [
        "🔥", "💯", "⭐", "✨", "🎉", "🌟", "💪", "🎯", "🏆", "🎨",
        "🌸", "🌈", "☀️", "🌙", "💎", "🎵", "📸", "🎁", "💖", "🍀",
        "🎸", "📚", "✈️", "🏠", "🍎", "☕", "🎂", "🎃", "🎄", "🎆"
    ]
}
