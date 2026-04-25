import SwiftUI
import SwiftData

// MARK: - Strength Training Tab Views

struct StrengthTrainingTabView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Active workout session or start button
                if viewModel.isWorkoutSessionActive {
                    ActiveWorkoutSessionView(viewModel: viewModel)
                } else {
                    StartWorkoutSection(viewModel: viewModel)
                }
                
                // Today's workout summary
                TodayWorkoutSummary(viewModel: viewModel)
                
                // Quick stats
                WorkoutQuickStats(viewModel: viewModel)
            }
            .padding()
        }
    }
}

struct StartWorkoutSection: View {
    @ObservedObject var viewModel: WorkoutViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text("トレーニングを開始")
                .font(.title2)
                .fontWeight(.bold)
            
            if let activePlan = viewModel.activeWorkoutPlan {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(activePlan.name)
                            .font(.headline)
                        Spacer()
                        Text(activePlan.difficulty.displayName)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.blue.opacity(0.2))
                            .cornerRadius(8)
                    }
                    
                    Text("\(activePlan.exercises.count)種目・目標: \(activePlan.goal.displayName)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Button(action: {
                        viewModel.startWorkoutSession(plan: activePlan)
                    }) {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("プランで開始")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                    }
                }
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
            }
            
            Button(action: {
                viewModel.startWorkoutSession(plan: nil)
            }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("フリートレーニング")
                }
                .font(.headline)
                .foregroundColor(.blue)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
            }
        }
    }
}

struct ActiveWorkoutSessionView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    @State private var sessionNotes = ""
    @State private var sessionRating = 3
    
    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading) {
                    Text("トレーニング中")
                        .font(.headline)
                    if let plan = viewModel.currentSessionPlan {
                        Text(plan.name)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                Spacer()
                Button(action: {
                    viewModel.cancelWorkoutSession()
                }) {
                    Text("キャンセル")
                        .foregroundColor(.red)
                }
            }
            
            // Exercise list
            ForEach(viewModel.currentSessionExercises.indices, id: \.self) { index in
                ExerciseSessionCard(
                    exercise: viewModel.currentSessionExercises[index],
                    exerciseIndex: index,
                    viewModel: viewModel
                )
            }
            
            // Add exercise button
            Button(action: {
                viewModel.showExercisePicker = true
            }) {
                HStack {
                    Image(systemName: "plus")
                    Text("種目を追加")
                }
                .foregroundColor(.blue)
            }
            
            // Finish section
            VStack(spacing: 12) {
                Text("セッション評価")
                    .font(.subheadline)
                HStack {
                    ForEach(1...5, id: \.self) { star in
                        Image(systemName: star <= sessionRating ? "star.fill" : "star")
                            .foregroundColor(.yellow)
                            .onTapGesture {
                                sessionRating = star
                            }
                    }
                }
                
                TextField("メモ（任意）", text: $sessionNotes)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Button(action: {
                    viewModel.finishWorkoutSession(rating: sessionRating, notes: sessionNotes)
                    sessionNotes = ""
                    sessionRating = 3
                }) {
                    Text("トレーニング完了")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(12)
                }
            }
            .padding()
            .background(Color(.tertiarySystemGroupedBackground))
            .cornerRadius(12)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

struct ExerciseSessionCard: View {
    let exercise: LoggedExercise
    let exerciseIndex: Int
    @ObservedObject var viewModel: WorkoutViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(exercise.name)
                    .font(.headline)
                Spacer()
                if let pr = viewModel.getPersonalRecord(for: exercise.name) {
                    HStack(spacing: 4) {
                        Image(systemName: "crown.fill")
                            .foregroundColor(.yellow)
                            .font(.caption)
                        Text("PR: \(pr.displayText)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            // Sets
            VStack(spacing: 8) {
                ForEach(exercise.sets.indices, id: \.self) { setIndex in
                    HStack {
                        Text("セット \(setIndex + 1)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .frame(width: 60)
                        
                        HStack(spacing: 12) {
                            // Weight input
                            HStack(spacing: 4) {
                                TextField("重量", value: $viewModel.currentSessionExercises[exerciseIndex].sets[setIndex].weight, format: .number)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .frame(width: 60)
                                    .keyboardType(.decimalPad)
                                Text("kg")
                                    .font(.caption)
                            }
                            
                            // Reps input
                            HStack(spacing: 4) {
                                TextField("回数", value: $viewModel.currentSessionExercises[exerciseIndex].sets[setIndex].reps, format: .number)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .frame(width: 50)
                                    .keyboardType(.numberPad)
                                Text("回")
                                    .font(.caption)
                            }
                            
                            // Complete toggle
                            Button(action: {
                                viewModel.currentSessionExercises[exerciseIndex].sets[setIndex].isCompleted.toggle()
                            }) {
                                Image(systemName: exercise.sets[setIndex].isCompleted ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(exercise.sets[setIndex].isCompleted ? .green : .gray)
                                    .font(.title3)
                            }
                            
                            // Remove set button
                            if exercise.sets.count > 1 {
                                Button(action: {
                                    viewModel.removeSet(from: exerciseIndex, setIndex: setIndex)
                                }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red)
                                }
                            }
                        }
                    }
                }
            }
            
            // Add set button
            Button(action: {
                viewModel.addSet(to: exerciseIndex)
            }) {
                HStack {
                    Image(systemName: "plus.circle")
                    Text("セット追加")
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color(.tertiarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

struct WorkoutPlansTabView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    var onStartPlan: (WorkoutPlan) -> Void = { _ in }
    @State private var showBuilder = false
    @State private var editingPlan: WorkoutPlan? = nil
    @State private var detailPlan: WorkoutPlan? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Create new plan CTA
                Button {
                    showBuilder = true
                } label: {
                    HStack {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 18, weight: .bold))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("新規プランを作成")
                                .font(.system(size: 15, weight: .bold))
                            Text("エクササイズ図鑑から組み立てる")
                                .font(.system(size: 11))
                                .opacity(0.85)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .background(
                        LinearGradient(colors: [.orange, .pink],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(14)
                    .shadow(color: .orange.opacity(0.3), radius: 8, y: 4)
                }
                .buttonStyle(.plain)
                .padding(.horizontal)

                // Active plan section
                if let activePlan = viewModel.activeWorkoutPlan {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("現在アクティブ", systemImage: "star.circle.fill")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.yellow)
                            Spacer()
                            Button {
                                onStartPlan(activePlan)
                            } label: {
                                Label("開始", systemImage: "play.fill")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12).padding(.vertical, 6)
                                    .background(Color.green)
                                    .cornerRadius(8)
                            }
                        }
                        ActivePlanCard(plan: activePlan)
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(16)
                    .padding(.horizontal)
                }

                // All plans
                if !viewModel.workoutPlans.isEmpty {
                    HStack {
                        Text("プラン一覧")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(viewModel.workoutPlans.count)個")
                            .font(.caption).foregroundColor(.secondary)
                    }
                    .padding(.horizontal)

                    VStack(spacing: 10) {
                        ForEach(viewModel.workoutPlans) { plan in
                            Button {
                                detailPlan = plan
                            } label: {
                                WorkoutPlanCard(plan: plan, isActive: plan.id == viewModel.activeWorkoutPlan?.id)
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button {
                                    viewModel.activateWorkoutPlan(plan)
                                } label: { Label("アクティブにする", systemImage: "star") }
                                Button {
                                    editingPlan = plan
                                } label: { Label("編集", systemImage: "pencil") }
                                Button(role: .destructive) {
                                    viewModel.deleteWorkoutPlan(plan)
                                } label: { Label("削除", systemImage: "trash") }
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                Spacer(minLength: 40)
            }
            .padding(.vertical, 12)
        }
        .sheet(isPresented: $showBuilder) {
            WorkoutPlanBuilderView(viewModel: viewModel)
        }
        .sheet(item: $editingPlan) { plan in
            WorkoutPlanBuilderView(viewModel: viewModel, editing: plan)
        }
        .sheet(item: $detailPlan) { plan in
            PlanDetailSheet(plan: plan, viewModel: viewModel, onStart: onStartPlan)
        }
    }
}

struct ActivePlanCard: View {
    let plan: WorkoutPlan
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(plan.name)
                .font(.title3)
                .fontWeight(.bold)
            
            Text(plan.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            HStack(spacing: 12) {
                Label("\(plan.exercises.count)種目", systemImage: "dumbbell.fill")
                Label(plan.difficulty.displayName, systemImage: "chart.bar.fill")
                Label(plan.goal.displayName, systemImage: "target")
            }
            .font(.caption)
            .foregroundColor(.secondary)
            
            // Schedule
            HStack(spacing: 4) {
                ForEach(plan.schedule, id: \.self) { day in
                    Text(day.shortName)
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(4)
                }
            }
        }
    }
}

struct WorkoutPlanCard: View {
    let plan: WorkoutPlan
    let isActive: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(plan.name)
                    .font(.headline)
                Text(plan.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                HStack(spacing: 8) {
                    Text(plan.difficulty.displayName)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(difficultyColor.opacity(0.2))
                        .cornerRadius(4)
                    Text("\(plan.exercises.count)種目")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            if isActive {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .font(.title3)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isActive ? Color.green : Color.clear, lineWidth: 2)
        )
    }
    
    var difficultyColor: Color {
        switch plan.difficulty {
        case .beginner: return .green
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }
}

// MARK: - Unified History Types

enum HistoryItem: Identifiable {
    case workout(WorkoutLog)
    case run(RunSession)
    case skill(SkillHistoryEntry)

    var id: UUID {
        switch self {
        case .workout(let log): return log.id
        case .run(let run): return run.id
        case .skill(let entry): return entry.id
        }
    }

    var date: Date {
        switch self {
        case .workout(let log): return log.date
        case .run(let run): return run.startDate
        case .skill(let entry): return entry.date
        }
    }
}

struct SkillHistoryEntry: Identifiable {
    let id: UUID
    let skillName: String
    let skillCategory: SkillCategory
    let date: Date
    let durationMin: Int
    let xpEarned: Int
    let quality: Int
    let notes: String
}

struct WorkoutHistoryTabView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    @Query(sort: [SortDescriptor(\RunSession.startDate, order: .reverse)])
    private var runs: [RunSession]
    @Query(sort: [SortDescriptor(\NeuralSkill.categoryRaw), SortDescriptor(\NeuralSkill.posY)])
    private var allSkills: [NeuralSkill]

    private var skillEntries: [SkillHistoryEntry] {
        allSkills.flatMap { skill in
            skill.practiceLog.map { entry in
                SkillHistoryEntry(
                    id: entry.id,
                    skillName: skill.name,
                    skillCategory: skill.category,
                    date: entry.date,
                    durationMin: entry.durationMin,
                    xpEarned: entry.xpEarned,
                    quality: entry.quality,
                    notes: entry.notes
                )
            }
        }.sorted { $0.date > $1.date }
    }

    private var allHistoryItems: [HistoryItem] {
        var items: [HistoryItem] = []
        items.append(contentsOf: viewModel.workoutLogs.map { .workout($0) })
        items.append(contentsOf: runs.map { .run($0) })
        items.append(contentsOf: skillEntries.map { .skill($0) })
        return items.sorted { $0.date > $1.date }
    }

    private var combinedTotalCount: Int {
        viewModel.workoutLogs.count + runs.count + skillEntries.count
    }

    private var combinedTotalDurationMin: Int {
        let workoutMin = viewModel.workoutLogs.reduce(0) { $0 + $1.duration / 60 }
        let runMin = runs.reduce(0) { $0 + Int($1.duration / 60.0) }
        let skillMin = skillEntries.reduce(0) { $0 + $1.durationMin }
        return workoutMin + runMin + skillMin
    }

    private var combinedStreak: Int {
        let cal = Calendar.current
        let allDates = (
            viewModel.workoutLogs.map(\.date) +
            runs.map(\.startDate) +
            skillEntries.map(\.date)
        ).map { cal.startOfDay(for: $0) }
        let uniqueDates = Set(allDates).sorted { $0 > $1 }

        var streak = 0
        var cursor = cal.startOfDay(for: Date())
        for date in uniqueDates {
            if cal.isDate(date, inSameDayAs: cursor) {
                streak += 1
                cursor = cal.date(byAdding: .day, value: -1, to: cursor) ?? cursor
            } else {
                break
            }
        }
        return streak
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Stats summary
                CombinedWorkoutStatsCard(
                    totalCount: combinedTotalCount,
                    totalDuration: combinedTotalDurationMin,
                    currentStreak: combinedStreak
                )

                // Recent PRs
                if !viewModel.personalRecords.isEmpty {
                    PersonalRecordsSection(records: viewModel.personalRecords)
                }

                // History title
                Text("トレーニング履歴")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if allHistoryItems.isEmpty {
                    Text("まだ記録がありません")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                } else {
                    ForEach(allHistoryItems) { item in
                        switch item {
                        case .workout(let log):
                            WorkoutLogCard(log: log)
                        case .run(let run):
                            RunHistoryCard(run: run)
                        case .skill(let entry):
                            SkillHistoryCard(entry: entry)
                        }
                    }
                }
            }
            .padding()
        }
    }
}

struct CombinedWorkoutStatsCard: View {
    let totalCount: Int
    let totalDuration: Int
    let currentStreak: Int

    var body: some View {
        VStack(spacing: 16) {
            Text("トレーニング統計")
                .font(.headline)

            HStack(spacing: 20) {
                StatItem(title: "総回数", value: "\(totalCount)", icon: "figure.mixed.cardio")
                StatItem(title: "総時間", value: "\(totalDuration)分", icon: "clock.fill")
                StatItem(title: "連続日数", value: "\(currentStreak)", icon: "flame.fill")
            }

            if currentStreak > 0 {
                HStack {
                    Image(systemName: "trophy.fill")
                        .foregroundColor(.yellow)
                    Text("現在の連続記録: \(currentStreak)日")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
    }
}

struct StatItem: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct PersonalRecordsSection: View {
    let records: [PersonalRecord]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "crown.fill")
                    .foregroundColor(.yellow)
                Text("パーソナルレコード")
                    .font(.headline)
            }
            
            ForEach(records.prefix(5)) { record in
                HStack {
                    Text(record.exerciseName)
                        .font(.subheadline)
                    Spacer()
                    Text(record.displayText)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
    }
}

struct WorkoutLogCard: View {
    let log: WorkoutLog
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(log.date, style: .date)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Spacer()
                HStack(spacing: 2) {
                    ForEach(0..<log.rating, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundColor(.yellow)
                    }
                }
            }
            
            Text("\(log.exercises.count)種目・\(log.duration / 60)分")
                .font(.caption)
                .foregroundColor(.secondary)
            
            if !log.notes.isEmpty {
                Text(log.notes)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            // Exercise summary
            FlowLayout(spacing: 4) {
                ForEach(log.exercises.prefix(3)) { exercise in
                    Text(exercise.name)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(4)
                }
                if log.exercises.count > 3 {
                    Text("+\(log.exercises.count - 3)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

struct TodayWorkoutSummary: View {
    @ObservedObject var viewModel: WorkoutViewModel
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("今日のサマリー")
                    .font(.headline)
                Spacer()
            }
            
            HStack(spacing: 20) {
                SummaryItem(title: "トレーニング", value: "\(viewModel.todayWorkoutMinutes)分", icon: "figure.run")
                SummaryItem(title: "消費カロリー", value: "\(viewModel.todayBurnedCalories)kcal", icon: "flame.fill")
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
    }
}

struct SummaryItem: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.blue)
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct WorkoutQuickStats: View {
    @ObservedObject var viewModel: WorkoutViewModel
    
    var body: some View {
        HStack(spacing: 12) {
            if viewModel.workoutStats.totalWorkouts > 0 {
                QuickStatBadge(
                    icon: "dumbbell.fill",
                    text: "\(viewModel.workoutStats.totalWorkouts)回"
                )
            }
            
            if viewModel.workoutStats.currentStreak > 0 {
                QuickStatBadge(
                    icon: "flame.fill",
                    text: "\(viewModel.workoutStats.currentStreak)日連続"
                )
            }
            
            if !viewModel.personalRecords.isEmpty {
                QuickStatBadge(
                    icon: "crown.fill",
                    text: "\(viewModel.personalRecords.count)PR"
                )
            }
        }
    }
}

struct QuickStatBadge: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
            Text(text)
                .font(.caption)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.blue.opacity(0.1))
        .foregroundColor(.blue)
        .cornerRadius(8)
    }
}

// MARK: - Run History Card

struct RunHistoryCard: View {
    let run: RunSession

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(run.activityType.displayName, systemImage: run.activityType.icon)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(run.activityType.color)
                Spacer()
                Text(run.startDate, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Image(systemName: "ruler")
                        .font(.caption)
                        .foregroundColor(.orange)
                    Text("\(run.distanceKmDisplay) km")
                        .font(.caption)
                        .fontWeight(.semibold)
                }
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(run.durationDisplay)
                        .font(.caption)
                        .fontWeight(.semibold)
                }
                HStack(spacing: 4) {
                    Image(systemName: "speedometer")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(run.avgPaceDisplay)
                        .font(.caption)
                        .fontWeight(.semibold)
                }
                if run.calories > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.caption)
                            .foregroundColor(.red)
                        Text("\(Int(run.calories)) kcal")
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                }
            }

            if !run.notes.isEmpty {
                Text(run.notes)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

// MARK: - Skill History Card

struct SkillHistoryCard: View {
    let entry: SkillHistoryEntry

    var qualityLabel: String {
        switch entry.quality {
        case 1: return "困難"
        case 2: return "苦戦"
        case 3: return "普通"
        case 4: return "良好"
        case 5: return "容易"
        default: return ""
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(entry.skillName, systemImage: entry.skillCategory.icon)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(entry.skillCategory.color)
                Spacer()
                Text(entry.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(entry.durationMin)分")
                        .font(.caption)
                        .fontWeight(.semibold)
                }
                HStack(spacing: 4) {
                    Image(systemName: "sparkles")
                        .font(.caption)
                        .foregroundColor(.purple)
                    Text("\(entry.xpEarned) XP")
                        .font(.caption)
                        .fontWeight(.semibold)
                }
                if !qualityLabel.isEmpty {
                    Text(qualityLabel)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.gray.opacity(0.15), in: Capsule())
                }
            }

            if !entry.notes.isEmpty {
                Text(entry.notes)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

