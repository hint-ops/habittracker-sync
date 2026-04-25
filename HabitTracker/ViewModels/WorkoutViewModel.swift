import Foundation
import SwiftUI
import SwiftData

@MainActor
class WorkoutViewModel: ObservableObject {
    @Published var workouts: [WorkoutRecord] = []
    @Published var meals: [MealRecord] = []
    @Published var selectedDate: Date = Date()
    @Published var selectedTab: Int = 0 // 0: Workout, 1: Meal, 2: Plans, 3: History
    
    // MARK: - Strength Training Properties
    @Published var workoutPlans: [WorkoutPlan] = []
    @Published var activeWorkoutPlan: WorkoutPlan?
    @Published var workoutLogs: [WorkoutLog] = []
    @Published var workoutStats = WorkoutStats()
    @Published var personalRecords: [PersonalRecord] = []
    
    // MARK: - Active Workout Session
    @Published var isWorkoutSessionActive = false
    @Published var currentSessionExercises: [LoggedExercise] = []
    @Published var currentSessionPlan: WorkoutPlan?
    @Published var sessionStartTime: Date?
    
    // MARK: - Exercise Form Fields
    @Published var selectedExercise: WorkoutExercise?
    @Published var exerciseSets: [ExerciseSetInput] = []
    @Published var showExercisePicker = false
    @Published var showWorkoutPlanSheet = false
    @Published var showPersonalRecords = false
    @Published var showExerciseGuide = false
    
    // MARK: - Recommendation
    @Published var todayRecommendation: WorkoutRecommendation? = nil
    
    // Workout form fields
    @Published var workoutType: WorkoutType = .running
    @Published var workoutDuration: Int = 30
    @Published var workoutIntensity: WorkoutIntensity = .moderate
    @Published var workoutCalories: String = ""
    @Published var workoutNotes: String = ""
    @Published var showAddWorkoutSheet: Bool = false
    
    // Meal form fields
    @Published var mealType: MealType = .breakfast
    @Published var mealFoods: String = ""
    @Published var mealCalories: String = ""
    @Published var mealProtein: String = ""
    @Published var mealCarbs: String = ""
    @Published var mealFat: String = ""
    @Published var mealNotes: String = ""
    @Published var showAddMealSheet: Bool = false
    
    private let dataService = DataService.shared
    var modelContext: ModelContext?
    
    func setup(context: ModelContext) {
        guard modelContext == nil else { return }
        modelContext = context
        loadData()
        loadWorkoutPlans()
        loadWorkoutLogs()
        loadPersonalRecords()
        initializeDefaultPlans()
    }
    
    // MARK: - Data Loading
    func loadData() {
        if let modelContext {
            let descriptor = FetchDescriptor<WorkoutRecord>(sortBy: [SortDescriptor(\.date, order: .reverse)])
            workouts = (try? modelContext.fetch(descriptor)) ?? []
        }
        meals = (dataService.loadMeals() as? [MealRecord]) ?? []
    }
    
    func loadWorkoutPlans() {
        workoutPlans = dataService.loadWorkoutPlans()
        activeWorkoutPlan = workoutPlans.first { $0.isActive }
    }
    
    func loadWorkoutLogs() {
        workoutLogs = dataService.loadWorkoutLogs()
        calculateStats()
    }
    
    func loadPersonalRecords() {
        personalRecords = dataService.loadPersonalRecords()
    }
    
    func calculateStats() {
        workoutStats.totalWorkouts = workoutLogs.count
        workoutStats.totalDuration = workoutLogs.reduce(0) { $0 + $1.duration } / 60
        // totalPoints is computed property, no assignment needed
        
        // Calculate streak
        let sortedLogs = workoutLogs.sorted { $0.date > $1.date }
        var streak = 0
        var currentDate = Date()
        for log in sortedLogs {
            if Calendar.current.isDate(log.date, inSameDayAs: currentDate) {
                streak += 1
                currentDate = Calendar.current.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
            }
        }
        workoutStats.currentStreak = streak
        workoutStats.longestStreak = max(workoutStats.longestStreak, streak)
    }
    
    // MARK: - Recommendation
    func generateTodayRecommendation() {
        todayRecommendation = WorkoutRecommendationEngine.generate(
            today: selectedDate,
            workoutRecords: workouts,
            workoutLogs: workoutLogs,
            activePlan: activeWorkoutPlan,
            workoutPlans: workoutPlans,
            fitnessProfile: FitnessProfileStore.shared.profile
        )
    }
    
    // MARK: - Default Plans
    func initializeDefaultPlans() {
        if workoutPlans.isEmpty {
            workoutPlans = WorkoutTemplates.allTemplates
            saveWorkoutPlans()
        }
    }
    
    func saveWorkoutPlans() {
        dataService.saveWorkoutPlans(workoutPlans)
    }

    // MARK: - Plan CRUD (Plan Builder用)
    func addWorkoutPlan(_ plan: WorkoutPlan) {
        var newPlan = plan
        // 新規はアクティブ化
        for i in workoutPlans.indices { workoutPlans[i].isActive = false }
        newPlan.isActive = true
        workoutPlans.append(newPlan)
        activeWorkoutPlan = newPlan
        saveWorkoutPlans()
    }

    func updateWorkoutPlan(_ plan: WorkoutPlan) {
        if let idx = workoutPlans.firstIndex(where: { $0.id == plan.id }) {
            var updated = plan
            updated.isActive = workoutPlans[idx].isActive
            workoutPlans[idx] = updated
            if updated.isActive { activeWorkoutPlan = updated }
            saveWorkoutPlans()
        }
    }

    func deleteWorkoutPlan(_ plan: WorkoutPlan) {
        workoutPlans.removeAll { $0.id == plan.id }
        if activeWorkoutPlan?.id == plan.id { activeWorkoutPlan = workoutPlans.first }
        saveWorkoutPlans()
    }

    func activateWorkoutPlan(_ plan: WorkoutPlan) {
        for i in workoutPlans.indices {
            workoutPlans[i].isActive = (workoutPlans[i].id == plan.id)
        }
        activeWorkoutPlan = workoutPlans.first { $0.isActive }
        saveWorkoutPlans()
    }
    
    func saveWorkoutLogs() {
        dataService.saveWorkoutLogs(workoutLogs)
    }
    
    // MARK: - Workout Session Management
    func startWorkoutSession(plan: WorkoutPlan?) {
        isWorkoutSessionActive = true
        currentSessionPlan = plan
        currentSessionExercises = []
        sessionStartTime = Date()
        
        if let plan = plan {
            // Pre-populate exercises from plan
            currentSessionExercises = plan.exercises.map { exercise in
                LoggedExercise(
                    exerciseId: exercise.id,
                    name: exercise.name,
                    sets: (0..<exercise.sets).map { _ in
                        ExerciseSet(reps: exercise.reps, weight: exercise.weight ?? 0)
                    }
                )
            }
        }
    }
    
    func addExerciseToSession(_ exercise: WorkoutExercise) {
        let loggedExercise = LoggedExercise(
            exerciseId: exercise.id,
            name: exercise.name,
            sets: [ExerciseSet(reps: exercise.reps, weight: exercise.weight ?? 0)]
        )
        currentSessionExercises.append(loggedExercise)
    }
    
    func updateSet(exerciseIndex: Int, setIndex: Int, reps: Int, weight: Double) {
        guard exerciseIndex < currentSessionExercises.count else { return }
        if setIndex < currentSessionExercises[exerciseIndex].sets.count {
            currentSessionExercises[exerciseIndex].sets[setIndex].reps = reps
            currentSessionExercises[exerciseIndex].sets[setIndex].weight = weight
        }
    }
    
    func addSet(to exerciseIndex: Int) {
        guard exerciseIndex < currentSessionExercises.count else { return }
        let lastSet = currentSessionExercises[exerciseIndex].sets.last
        let newSet = ExerciseSet(
            reps: lastSet?.reps ?? 10,
            weight: lastSet?.weight ?? 0
        )
        currentSessionExercises[exerciseIndex].sets.append(newSet)
    }
    
    func removeSet(from exerciseIndex: Int, setIndex: Int) {
        guard exerciseIndex < currentSessionExercises.count,
              setIndex < currentSessionExercises[exerciseIndex].sets.count,
              currentSessionExercises[exerciseIndex].sets.count > 1 else { return }
        currentSessionExercises[exerciseIndex].sets.remove(at: setIndex)
    }
    
    func finishWorkoutSession(rating: Int = 3, notes: String = "") {
        guard let startTime = sessionStartTime else { return }
        
        let duration = Int(Date().timeIntervalSince(startTime))
        let _ = currentSessionExercises.reduce(0) { total, exercise in
            total + exercise.sets.reduce(0) { $0 + (Double($1.reps) * $1.weight) }
        }
        
        let log = WorkoutLog(
            planId: currentSessionPlan?.id,
            exercises: currentSessionExercises,
            duration: duration,
            notes: notes,
            rating: rating
        )
        
        workoutLogs.append(log)
        saveWorkoutLogs()
        
        // Check for personal records
        checkForPersonalRecords()
        
        // Reset session
        isWorkoutSessionActive = false
        currentSessionExercises = []
        currentSessionPlan = nil
        sessionStartTime = nil
        
        // Update stats
        calculateStats()
    }
    
    func cancelWorkoutSession() {
        isWorkoutSessionActive = false
        currentSessionExercises = []
        currentSessionPlan = nil
        sessionStartTime = nil
    }
    
    // MARK: - Personal Records
    func checkForPersonalRecords() {
        for exercise in currentSessionExercises {
            let maxWeight = exercise.sets.max(by: { $0.weight < $1.weight })?.weight ?? 0
            let maxReps = exercise.sets.max(by: { $0.reps < $1.reps })?.reps ?? 0
            
            if let existingPR = personalRecords.first(where: { $0.exerciseName == exercise.name }) {
                if maxWeight > existingPR.weight {
                    // Update PR
                    if let index = personalRecords.firstIndex(where: { $0.id == existingPR.id }) {
                        personalRecords[index].weight = maxWeight
                        personalRecords[index].reps = maxReps
                        personalRecords[index].date = Date()
                    }
                }
            } else {
                let newPR = PersonalRecord(
                    id: UUID(),
                    exerciseName: exercise.name,
                    weight: maxWeight,
                    reps: maxReps,
                    date: Date()
                )
                personalRecords.append(newPR)
            }
        }
        
        dataService.savePersonalRecords(personalRecords)
    }
    
    func getPersonalRecord(for exerciseName: String) -> PersonalRecord? {
        personalRecords.first { $0.exerciseName == exerciseName }
    }
    
    // MARK: - Original Functions
    func saveWorkouts() {
        try? modelContext?.save()
        loadData()
    }
    
    func saveMeals() {
        dataService.saveMeals(meals)
    }
    
    func addWorkout() {
        let newWorkout = WorkoutRecord(
            date: selectedDate,
            typeRawValue: workoutType.rawValue,
            duration: workoutDuration,
            intensityRawValue: workoutIntensity.rawValue,
            calories: Int(workoutCalories),
            notes: workoutNotes
        )
        modelContext?.insert(newWorkout)
        saveWorkouts()

        // 連携習慣への自動完了トリガー
        NotificationCenter.default.post(
            name: .workoutLogged,
            object: nil,
            userInfo: ["type": workoutType.rawValue, "date": selectedDate]
        )

        workoutDuration = 30
        workoutCalories = ""
        workoutNotes = ""
        showAddWorkoutSheet = false
        
        let impactMed = UIImpactFeedbackGenerator(style: .medium)
        impactMed.impactOccurred()
    }
    
    func addMeal() {
        let foods = mealFoods.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        
        let newMeal = MealRecord(
            date: selectedDate,
            type: mealType,
            foods: foods,
            calories: Int(mealCalories),
            protein: Int(mealProtein),
            carbs: Int(mealCarbs),
            fat: Int(mealFat),
            notes: mealNotes
        )
        meals.append(newMeal)
        saveMeals()
        
        mealFoods = ""
        mealCalories = ""
        mealProtein = ""
        mealCarbs = ""
        mealFat = ""
        mealNotes = ""
        showAddMealSheet = false
        
        let impactMed = UIImpactFeedbackGenerator(style: .medium)
        impactMed.impactOccurred()
    }
    
    func deleteWorkout(at offsets: IndexSet) {
        workouts.remove(atOffsets: offsets)
        saveWorkouts()
    }
    
    func deleteMeal(at offsets: IndexSet) {
        meals.remove(atOffsets: offsets)
        saveMeals()
    }
    
    var todayWorkouts: [WorkoutRecord] {
        workouts.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
    }
    
    var todayMeals: [MealRecord] {
        meals.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
    }
    
    var todayTotalCalories: Int {
        todayMeals.compactMap { $0.calories }.reduce(0, +)
    }
    
    var todayTotalProtein: Int {
        todayMeals.compactMap { $0.protein }.reduce(0, +)
    }
    
    var todayTotalCarbs: Int {
        todayMeals.compactMap { $0.carbs }.reduce(0, +)
    }
    
    var todayTotalFat: Int {
        todayMeals.compactMap { $0.fat }.reduce(0, +)
    }
    
    var todayWorkoutMinutes: Int {
        todayWorkouts.reduce(0) { $0 + $1.duration }
    }
    
    var todayBurnedCalories: Int {
        todayWorkouts.compactMap { $0.calories }.reduce(0, +)
    }

    // MARK: - Quick Stretch Session
    func addStretchSession(duration: Int, notes: String) {
        let newWorkout = WorkoutRecord(
            date: selectedDate,
            typeRawValue: WorkoutType.stretch.rawValue,
            duration: duration,
            intensityRawValue: WorkoutIntensity.light.rawValue,
            calories: nil,
            notes: notes
        )
        modelContext?.insert(newWorkout)
        saveWorkouts()

        NotificationCenter.default.post(
            name: .workoutLogged,
            object: nil,
            userInfo: ["type": WorkoutType.stretch.rawValue, "date": selectedDate]
        )

        let impactMed = UIImpactFeedbackGenerator(style: .medium)
        impactMed.impactOccurred()
    }
}

