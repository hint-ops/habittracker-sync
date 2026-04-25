import Foundation
import SwiftUI

class MealViewModel: ObservableObject {
    @Published var meals: [MealRecord] = []
    @Published var selectedDate: Date = Date()
    @Published var showAddSheet = false
    @Published var showEditSheet = false
    
    // Add form
    @Published var newMealType: MealType = .breakfast
    @Published var newFoods: String = ""
    @Published var newCalories: String = ""
    @Published var newProtein: String = ""
    @Published var newCarbs: String = ""
    @Published var newFat: String = ""
    @Published var newNotes: String = ""
    @Published var newPhotoData: Data?
    
    // Edit form
    @Published var editingMeal: MealRecord?
    @Published var editMealType: MealType = .breakfast
    @Published var editFoods: String = ""
    @Published var editCalories: String = ""
    @Published var editProtein: String = ""
    @Published var editCarbs: String = ""
    @Published var editFat: String = ""
    @Published var editNotes: String = ""
    @Published var editPhotoData: Data?
    
    private let storageKey = "mealRecords"
    
    init() {
        loadMeals()
    }
    
    // MARK: - Computed
    var todayMeals: [MealRecord] {
        meals.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
            .sorted { $0.date < $1.date }
    }
    
    var todayCalories: Int {
        todayMeals.compactMap { $0.calories }.reduce(0, +)
    }
    
    var todayProtein: Int {
        todayMeals.compactMap { $0.protein }.reduce(0, +)
    }
    
    var todayCarbs: Int {
        todayMeals.compactMap { $0.carbs }.reduce(0, +)
    }
    
    var todayFat: Int {
        todayMeals.compactMap { $0.fat }.reduce(0, +)
    }
    
    func mealsForType(_ type: MealType) -> [MealRecord] {
        todayMeals.filter { $0.type == type }
    }
    
    // MARK: - CRUD
    func addMeal() {
        let foods = newFoods.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }
        let meal = MealRecord(
            date: selectedDate,
            type: newMealType,
            foods: foods,
            calories: Int(newCalories),
            protein: Int(newProtein),
            carbs: Int(newCarbs),
            fat: Int(newFat),
            notes: newNotes,
            photoData: newPhotoData
        )
        meals.append(meal)
        saveMeals()
        resetAddForm()
        showAddSheet = false
    }
    
    func deleteMeal(_ meal: MealRecord) {
        meals.removeAll { $0.id == meal.id }
        saveMeals()
    }
    
    func startEdit(_ meal: MealRecord) {
        editingMeal = meal
        editMealType = meal.type
        editFoods = meal.foods.joined(separator: ", ")
        editCalories = meal.calories.map { String($0) } ?? ""
        editProtein = meal.protein.map { String($0) } ?? ""
        editCarbs = meal.carbs.map { String($0) } ?? ""
        editFat = meal.fat.map { String($0) } ?? ""
        editNotes = meal.notes
        editPhotoData = meal.photoData
        showEditSheet = true
    }
    
    func saveEdit() {
        guard let editing = editingMeal,
              let index = meals.firstIndex(where: { $0.id == editing.id }) else { return }
        let foods = editFoods.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }
        meals[index] = MealRecord(
            id: editing.id,
            date: editing.date,
            type: editMealType,
            foods: foods,
            calories: Int(editCalories),
            protein: Int(editProtein),
            carbs: Int(editCarbs),
            fat: Int(editFat),
            notes: editNotes,
            photoData: editPhotoData
        )
        saveMeals()
        editingMeal = nil
        showEditSheet = false
    }
    
    func resetAddForm() {
        newMealType = .breakfast
        newFoods = ""
        newCalories = ""
        newProtein = ""
        newCarbs = ""
        newFat = ""
        newNotes = ""
        newPhotoData = nil
    }
    
    // MARK: - Persistence
    private func saveMeals() {
        if let data = try? JSONEncoder().encode(meals) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    
    private func loadMeals() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([MealRecord].self, from: data) {
            meals = decoded
        }
    }
}
