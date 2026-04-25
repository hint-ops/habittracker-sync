import Foundation
import SwiftUI

// MARK: - Learning Support Model
struct LearningSession: Identifiable, Codable {
    let id: UUID
    var date: Date
    var subject: String
    var duration: Int // minutes
    var notes: String
    var focusRating: Int // 1-5
    
    init(id: UUID = UUID(), date: Date = Date(), subject: String, duration: Int, notes: String = "", focusRating: Int = 3) {
        self.id = id
        self.date = date
        self.subject = subject
        self.duration = duration
        self.notes = notes
        self.focusRating = focusRating
    }
}

// MARK: - Mindfulness Model
struct MeditationSession: Identifiable, Codable {
    let id: UUID
    var date: Date
    var duration: Int // minutes
    var type: MeditationType
    var feelingAfter: Mood
    
    init(id: UUID = UUID(), date: Date = Date(), duration: Int, type: MeditationType, feelingAfter: Mood) {
        self.id = id
        self.date = date
        self.duration = duration
        self.type = type
        self.feelingAfter = feelingAfter
    }
}

enum MeditationType: String, Codable, CaseIterable {
    case breathing = "breathing"
    case bodyScan = "bodyScan"
    case unguided = "unguided"
    
    var displayName: String {
        switch self {
        case .breathing: return "呼吸瞑想"
        case .bodyScan: return "ボディスキャン"
        case .unguided: return "自由瞑想"
        }
    }
    
    var icon: String {
        switch self {
        case .breathing: return "wind"
        case .bodyScan: return "figure.mind.and.body"
        case .unguided: return "brain.head.profile"
        }
    }
}

// MARK: - Meal Tracking Model
struct MealRecord: Identifiable, Codable {
    let id: UUID
    var date: Date
    var type: MealType
    var foods: [String]
    var calories: Int?
    var protein: Int?
    var carbs: Int?
    var fat: Int?
    var notes: String
    var photoData: Data?
    
    init(id: UUID = UUID(), date: Date = Date(), type: MealType, foods: [String] = [], calories: Int? = nil, protein: Int? = nil, carbs: Int? = nil, fat: Int? = nil, notes: String = "", photoData: Data? = nil) {
        self.id = id
        self.date = date
        self.type = type
        self.foods = foods
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.notes = notes
        self.photoData = photoData
    }
    
    #if canImport(UIKit)
    var photoImage: UIImage? {
        guard let data = photoData else { return nil }
        return UIImage(data: data)
    }
    #elseif canImport(AppKit)
    var photoImage: NSImage? {
        guard let data = photoData else { return nil }
        return NSImage(data: data)
    }
    #endif
}

enum MealType: String, Codable, CaseIterable {
    case breakfast = "breakfast"
    case lunch = "lunch"
    case dinner = "dinner"
    case snack = "snack"
    
    var displayName: String {
        switch self {
        case .breakfast: return "朝食"
        case .lunch: return "昼食"
        case .dinner: return "夕食"
        case .snack: return "間食"
        }
    }
    
    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.fill"
        case .snack: return "cup.and.saucer.fill"
        }
    }
}
