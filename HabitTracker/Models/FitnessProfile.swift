import Foundation
import SwiftUI

// MARK: - Fitness Profile (パーソナライズ用)
/// ユーザーの体格・目標・レベルを保存。UserDefaultsに格納。
/// カロリー推定、エクササイズ推薦、レスト時間の調整などに使用。
struct FitnessProfile: Codable, Equatable {
    var weightKg: Double = 60
    var heightCm: Double = 165
    var age: Int = 25
    var sex: Sex = .unspecified
    var fitnessLevel: WorkoutDifficulty = .beginner
    var primaryGoal: WorkoutGoal = .general
    var availableEquipment: [ExerciseInfo.Equipment] = [.bodyweight]
    /// 1週間の目標トレーニング回数
    var weeklyTargetDays: Int = 3

    enum Sex: String, Codable, CaseIterable {
        case male, female, unspecified
        var displayName: String {
            switch self {
            case .male: return "男性"
            case .female: return "女性"
            case .unspecified: return "指定しない"
            }
        }
    }

    /// BMR (Basal Metabolic Rate) ハリス・ベネディクト式
    var bmr: Int {
        let w = weightKg, h = heightCm, a = Double(age)
        let val: Double
        switch sex {
        case .male: val = 88.362 + 13.397 * w + 4.799 * h - 5.677 * a
        case .female: val = 447.593 + 9.247 * w + 3.098 * h - 4.330 * a
        case .unspecified: val = 370 + 21.6 * (w * 0.85) // 簡易平均
        }
        return Int(val)
    }

    /// MET × 体重 × 時間(h) で消費カロリー推定
    func estimateCalories(met: Double, minutes: Int) -> Int {
        let h = Double(minutes) / 60.0
        return Int(met * weightKg * h)
    }

    /// BMI
    var bmi: Double {
        let h = heightCm / 100
        return weightKg / (h * h)
    }
}

// MARK: - Profile Store
@MainActor
class FitnessProfileStore: ObservableObject {
    static let shared = FitnessProfileStore()
    private let key = "fitnessProfile_v1"

    @Published var profile: FitnessProfile

    private init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(FitnessProfile.self, from: data) {
            self.profile = decoded
        } else {
            self.profile = FitnessProfile()
        }
    }

    func save() {
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    /// 現在のプロフィールで推薦されるエクササイズ
    func recommendedExercises(limit: Int = 10) -> [ExerciseInfo] {
        var candidates = ExerciseLibrary.all
        // 難易度フィルタ
        candidates = candidates.filter { $0.difficulty.rank <= profile.fitnessLevel.rank }
        // 器具フィルタ (持っているまたは自重)
        candidates = candidates.filter {
            profile.availableEquipment.contains($0.equipment) ||
            $0.equipment == .bodyweight || $0.equipment == .none
        }
        // 目標に合わせた部位優先
        let priorityCategories = categoriesForGoal(profile.primaryGoal)
        candidates.sort { (a, b) in
            let aP = priorityCategories.contains(a.category)
            let bP = priorityCategories.contains(b.category)
            if aP != bP { return aP }
            return a.name < b.name
        }
        return Array(candidates.prefix(limit))
    }

    private func categoriesForGoal(_ goal: WorkoutGoal) -> [ExerciseCategory] {
        switch goal {
        case .muscleGain: return [.chest, .back, .legs, .shoulders, .arms]
        case .fatLoss: return [.cardio, .fullBody, .core]
        case .strength: return [.legs, .back, .chest]
        case .endurance: return [.cardio, .legs]
        case .general: return [.fullBody, .core, .cardio]
        }
    }
}

extension WorkoutDifficulty {
    var rank: Int {
        switch self {
        case .beginner: return 1
        case .intermediate: return 2
        case .advanced: return 3
        }
    }
}
