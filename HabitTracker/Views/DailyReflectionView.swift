import SwiftUI
import SwiftData

// MARK: - Daily Reflection View
/// 1日の終わりの振り返りシート. 画像化 + 共有が可能.
struct DailyReflectionView: View {
    let habits: [Habit]
    private let reflectionCutoffHour = 3

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var reflection: DailyReflection? = nil
    @State private var mood: Mood = .good
    @State private var highlights: String = ""
    @State private var improvements: String = ""
    @State private var tomorrowGoal: String = ""
    @State private var gratitude: String = ""

    @State private var showShareSheet = false
    @State private var renderedImage: UIImage? = nil
    @State private var targetDate: Date = Date()
    @State private var didRunInitialLoad = false

    private var reflectionDate: Date {
        targetDate
    }

    private var isMidnightWindow: Bool {
        let hour = Calendar.current.component(.hour, from: Date())
        return hour < reflectionCutoffHour
    }

    private var reflectionDayStart: Date {
        Calendar.current.startOfDay(for: reflectionDate)
    }

    private var reflectionDayEnd: Date {
        Calendar.current.date(byAdding: .day, value: 1, to: reflectionDayStart) ?? reflectionDate
    }

    private var todayHabits: [Habit] {
        habits.filter { $0.isTargetDay(on: reflectionDate) && !$0.isPaused }
    }
    private var completedCount: Int {
        todayHabits.filter { habit in
            habit.records.contains { record in
                Calendar.current.isDate(record.date, inSameDayAs: reflectionDayStart) && record.completed
            }
        }.count
    }
    private var totalCount: Int { todayHabits.count }
    private var rate: Double {
        totalCount > 0 ? Double(completedCount) / Double(totalCount) : 0
    }

    private var todayFormatted: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "yyyy年M月d日 (EEEE)"
        return f.string(from: reflectionDate)
    }

    private func formatShortDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M/d"
        return f.string(from: date)
    }

    @Query(sort: [SortDescriptor(\Todo.createdAt, order: .reverse)])
    private var allTodos: [Todo]

    @Query(sort: [SortDescriptor(\WorkoutRecord.date, order: .reverse)])
    private var allWorkouts: [WorkoutRecord]

    private var todayMeals: [MealRecord] {
        return ((DataService.shared.loadMeals() as? [MealRecord]) ?? [])
            .filter { $0.date >= reflectionDayStart && $0.date < reflectionDayEnd }
    }
    private var todayWorkoutsToday: [WorkoutRecord] {
        allWorkouts.filter { $0.date >= reflectionDayStart && $0.date < reflectionDayEnd }
    }
    private var todayTodos: [Todo] {
        return allTodos.filter { todo in
            if todo.isCompleted, let d = todo.completedAt { return d >= reflectionDayStart && d < reflectionDayEnd }
            if let due = todo.dueDate { return due >= reflectionDayStart && due < reflectionDayEnd }
            return false
        }
    }
    private var totalCaloriesBurned: Int {
        todayWorkoutsToday.compactMap { $0.calories }.reduce(0, +)
    }
    private var totalCaloriesEaten: Int {
        todayMeals.compactMap { $0.calories }.reduce(0, +)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    // Summary card
                    summaryCard

                    // Today's activity stats
                    activityStatsCard

                    // Mood picker
                    sectionCard(title: "今日の気分", icon: "face.smiling") {
                        HStack(spacing: 12) {
                            ForEach(Mood.allCases, id: \.self) { m in
                                Button { mood = m } label: {
                                    VStack(spacing: 4) {
                                        Text(m.emoji).font(.system(size: 30))
                                        Text(m.displayName).font(.caption2)
                                            .foregroundColor(mood == m ? m.color : .secondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(mood == m ? m.color.opacity(0.15) : Color.clear)
                                    .cornerRadius(12)
                                }
                            }
                        }
                    }

                    // Prompts
                    promptSection(title: "✨ 今日よかったこと", icon: "star.fill", color: .yellow,
                                  placeholder: "達成できたこと、嬉しかったこと…", text: $highlights)

                    promptSection(title: "🛠 改善したいこと", icon: "wrench.fill", color: .orange,
                                  placeholder: "うまくいかなかったこと、次回の工夫", text: $improvements)

                    promptSection(title: "🎯 明日の目標", icon: "flag.fill", color: .turquoise,
                                  placeholder: "明日チャレンジすること", text: $tomorrowGoal)

                    promptSection(title: "🙏 感謝していること", icon: "heart.fill", color: .pink,
                                  placeholder: "小さなことでもOK", text: $gratitude)

                    // Share + save
                    actionButtons
                        .padding(.top, 4)

                    Spacer(minLength: 40)
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Menu {
                        Button("今日 (\(formatShortDate(Date())))") {
                            targetDate = Date()
                            loadExisting()
                        }
                        Button("昨日 (\(formatShortDate(Calendar.current.date(byAdding: .day, value: -1, to: Date())!)))") {
                            targetDate = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
                            loadExisting()
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(Calendar.current.isDateInToday(targetDate) ? "今日の振り返り" : "昨日の振り返り")
                                .font(.headline)
                                .foregroundColor(.primary)
                            Image(systemName: "chevron.down")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                ToolbarItem(placement: .cancellationAction) { Button("閉じる") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save(dismissAfter: true) }.fontWeight(.bold)
                }
            }
            .onAppear(perform: handleInitialLoad)
            .sheet(isPresented: $showShareSheet) {
                if let image = renderedImage {
                    ShareSheet(activityItems: [image])
                }
            }
        }
    }

    // MARK: - Cards
    private var summaryCard: some View {
        VStack(spacing: 12) {
            Text(todayFormatted)
                .font(.caption).foregroundColor(.white.opacity(0.8))
            Text("習慣達成 \(completedCount)/\(totalCount)")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
            ProgressView(value: rate)
                .progressViewStyle(.linear)
                .tint(.white)
                .padding(.horizontal, 8)
            Text("\(Int(rate * 100))%")
                .font(.system(size: 34, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(
            LinearGradient(colors: [.purple, .pink, .orange], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(20)
    }

    private var activityStatsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今日のアクティビティ")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.secondary)

            HStack(spacing: 10) {
                miniStat(icon: "checkmark.circle.fill", color: .green,
                         value: "\(todayTodos.filter { $0.isCompleted }.count)", label: "TODO")
                miniStat(icon: "figure.run", color: .turquoise,
                         value: "\(todayWorkoutsToday.count)", label: "運動")
                miniStat(icon: "fork.knife", color: .orange,
                         value: "\(todayMeals.count)", label: "食事")
            }

            if totalCaloriesBurned > 0 || totalCaloriesEaten > 0 {
                HStack(spacing: 10) {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill").foregroundColor(.orange)
                        Text("消費 \(totalCaloriesBurned) kcal").font(.caption.bold())
                    }
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "fork.knife.circle.fill").foregroundColor(.green)
                        Text("摂取 \(totalCaloriesEaten) kcal").font(.caption.bold())
                    }
                }
                .padding(10)
                .background(Color(.tertiarySystemGroupedBackground))
                .cornerRadius(10)
            }

            // Workouts
            if !todayWorkoutsToday.isEmpty {
                activityRowSection(title: "運動", icon: "figure.strengthtraining.traditional",
                                   items: todayWorkoutsToday.map { "\($0.type.displayName) \($0.duration)分" })
            }
            // Meals
            if !todayMeals.isEmpty {
                activityRowSection(title: "食事", icon: "fork.knife",
                                   items: todayMeals.map { meal in
                    let foods = meal.foods.isEmpty ? "" : ": \(meal.foods.prefix(2).joined(separator: ", "))"
                    return "\(meal.type.displayName)\(foods)"
                })
            }
            // Todos
            let completedTodos = todayTodos.filter { $0.isCompleted }
            if !completedTodos.isEmpty {
                activityRowSection(title: "完了したTODO", icon: "checkmark.square.fill",
                                   items: completedTodos.prefix(5).map { $0.title })
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(14)
    }

    private func miniStat(icon: String, color: Color, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 15)).foregroundColor(color)
            Text(value).font(.system(size: 20, weight: .heavy, design: .rounded))
            Text(label).font(.system(size: 10)).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.1))
        .cornerRadius(10)
    }

    private func activityRowSection(title: String, icon: String, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(title, systemImage: icon)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
            ForEach(Array(items.prefix(5).enumerated()), id: \.offset) { _, s in
                HStack(alignment: .top, spacing: 6) {
                    Text("•").foregroundColor(.secondary)
                    Text(s).font(.system(size: 12)).foregroundColor(.primary)
                        .lineLimit(1)
                    Spacer()
                }
            }
        }
        .padding(.top, 4)
    }

    @ViewBuilder
    private func sectionCard<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: icon).foregroundColor(.turquoise)
                Text(title).font(.system(size: 15, weight: .bold))
            }
            content()
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(14)
    }

    @ViewBuilder
    private func promptSection(title: String, icon: String, color: Color,
                               placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon).foregroundColor(color)
                Text(title).font(.system(size: 15, weight: .bold))
            }
            ZStack(alignment: .topLeading) {
                if text.wrappedValue.isEmpty {
                    Text(placeholder)
                        .foregroundColor(.secondary)
                        .padding(.top, 8).padding(.leading, 4)
                }
                TextEditor(text: text)
                    .frame(minHeight: 80)
                    .scrollContentBackground(.hidden)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(14)
    }

    private var actionButtons: some View {
        VStack(spacing: 10) {
            Button {
                save(dismissAfter: false)
                renderAndShare()
            } label: {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("画像にして共有")
                }
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(colors: [.purple, .pink], startPoint: .leading, endPoint: .trailing)
                )
                .cornerRadius(14)
            }

            Button {
                saveImageToPhotos()
            } label: {
                HStack {
                    Image(systemName: "photo.on.rectangle.angled")
                    Text("画像として保存")
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.turquoise)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.turquoise.opacity(0.1))
                .cornerRadius(14)
            }
        }
    }

    // MARK: - Persistence
    private func handleInitialLoad() {
        guard !didRunInitialLoad else { return }
        didRunInitialLoad = true

        if isMidnightWindow {
            targetDate = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
        } else {
            targetDate = Date()
        }
        loadExisting()
    }

    private func loadExisting() {
        reflection = nil
        mood = .good
        highlights = ""
        improvements = ""
        tomorrowGoal = ""
        gratitude = ""

        let descriptor = FetchDescriptor<DailyReflection>(
            predicate: #Predicate { $0.date >= reflectionDayStart && $0.date < reflectionDayEnd }
        )
        if let existing = try? modelContext.fetch(descriptor).first {
            reflection = existing
            mood = existing.mood
            highlights = existing.highlights
            improvements = existing.improvements
            tomorrowGoal = existing.tomorrowGoal
            gratitude = existing.gratitude
        }
    }

    private func save(dismissAfter: Bool) {
        let entry: DailyReflection
        if let existing = reflection {
            entry = existing
        } else {
            entry = DailyReflection(date: reflectionDayStart)
            modelContext.insert(entry)
            reflection = entry
        }
        entry.moodRawValue = mood.rawValue
        entry.highlights = highlights
        entry.improvements = improvements
        entry.tomorrowGoal = tomorrowGoal
        entry.gratitude = gratitude
        entry.completedHabits = completedCount
        entry.totalHabits = totalCount

        // Sync reflection content to DiaryEntry so it appears in the diary list
        syncReflectionToDiary()

        try? modelContext.save()
        if dismissAfter { dismiss() }
    }

    private func syncReflectionToDiary() {
        let allDiaries = (try? modelContext.fetch(FetchDescriptor<DiaryEntry>())) ?? []
        let diaryEntry = allDiaries.first {
            Calendar.current.isDate($0.date, inSameDayAs: reflectionDayStart)
                && $0.tags.contains("振り返り")
        }

        let content = buildDiaryContent()
        guard !content.isEmpty else { return }

        if let existingDiary = diaryEntry {
            existingDiary.content = content
            existingDiary.moodRawValue = mood.rawValue
            existingDiary.updatedAt = Date()
        } else {
            let newDiary = DiaryEntry(
                date: reflectionDayStart,
                content: content,
                moodRawValue: mood.rawValue,
                tags: ["振り返り"],
                photoData: []
            )
            modelContext.insert(newDiary)
        }
    }

    private func buildDiaryContent() -> String {
        var lines: [String] = []
        if !highlights.isEmpty {
            lines.append("✨ よかったこと")
            lines.append(highlights)
        }
        if !improvements.isEmpty {
            lines.append("🛠 改善したいこと")
            lines.append(improvements)
        }
        if !tomorrowGoal.isEmpty {
            lines.append("🎯 明日の目標")
            lines.append(tomorrowGoal)
        }
        if !gratitude.isEmpty {
            lines.append("🙏 感謝していること")
            lines.append(gratitude)
        }
        return lines.joined(separator: "\n\n")
    }

    // MARK: - Image rendering & sharing
    @MainActor
    private func renderAndShare() {
        renderedImage = renderShareCard()
        if renderedImage != nil { showShareSheet = true }
    }

    @MainActor
    private func saveImageToPhotos() {
        save(dismissAfter: false)
        if let img = renderShareCard() {
            UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
            let gen = UINotificationFeedbackGenerator()
            gen.notificationOccurred(.success)
        }
    }

    @MainActor
    private func renderShareCard() -> UIImage? {
        let card = ReflectionShareCard(
            date: todayFormatted,
            mood: mood,
            completed: completedCount,
            total: totalCount,
            rate: rate,
            highlights: highlights,
            improvements: improvements,
            tomorrowGoal: tomorrowGoal,
            gratitude: gratitude,
            habitItems: todayHabits.prefix(6).map { ($0.emoji, $0.name, $0.isCompletedToday()) },
            workouts: todayWorkoutsToday.prefix(4).map { ($0.type.displayName, $0.duration, $0.calories ?? 0) },
            meals: todayMeals.prefix(4).map { ($0.type.rawValue, $0.calories ?? 0) },
            todos: todayTodos.prefix(6).map { ($0.title, $0.isCompleted) }
        )
        // Set the frame inside the rendering closure to ensure proper sizing
        let renderer = ImageRenderer(content: card.frame(width: 800))
        renderer.scale = UIScreen.main.scale
        return renderer.uiImage
    }
}

// MARK: - Share Card (rendered to image)
struct ReflectionShareCard: View {
    let date: String
    let mood: Mood
    let completed: Int
    let total: Int
    let rate: Double
    let highlights: String
    let improvements: String
    let tomorrowGoal: String
    let gratitude: String
    let habitItems: [(String, String, Bool)]
    let workouts: [(String, Int, Int)]
    let meals: [(String, Int)]
    let todos: [(String, Bool)]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            VStack(alignment: .leading, spacing: 6) {
                Text("Daily Reflection")
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
                Text(date)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.85))
            }

            HStack(alignment: .center, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("今日の気分")
                        .font(.caption).foregroundColor(.white.opacity(0.8))
                    HStack(spacing: 6) {
                        Text(mood.emoji).font(.system(size: 34))
                        Text(mood.displayName)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("習慣達成").font(.caption).foregroundColor(.white.opacity(0.8))
                    Text("\(completed)/\(total)")
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Text("\(Int(rate * 100))%")
                        .font(.caption.bold())
                        .foregroundColor(.white.opacity(0.9))
                }
            }

            // Progress
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.25)).frame(height: 10)
                    Capsule().fill(Color.white).frame(width: geo.size.width * rate, height: 10)
                }
            }
            .frame(height: 10)

            // Activity grid: Habits, Workouts, Meals, Todos
            HStack(alignment: .top, spacing: 12) {
                if !habitItems.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("習慣").font(.caption.bold()).foregroundColor(.white.opacity(0.85))
                        ForEach(Array(habitItems.enumerated()), id: \.offset) { _, item in
                            HStack(spacing: 6) {
                                Image(systemName: item.2 ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(item.2 ? .green : .white.opacity(0.55))
                                    .font(.caption)
                                Text(item.1).font(.system(size: 13))
                                    .strikethrough(item.2)
                                    .lineLimit(1)
                                Spacer()
                            }
                        }
                    }
                    .padding(10)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                if !workouts.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("トレーニング").font(.caption.bold()).foregroundColor(.white.opacity(0.85))
                        ForEach(Array(workouts.enumerated()), id: \.offset) { _, w in
                            HStack(spacing: 6) {
                                Image(systemName: "dumbbell.fill")
                                    .foregroundColor(.orange)
                                    .font(.caption)
                                Text("\(w.1)分").font(.system(size: 13, weight: .semibold))
                                Text("\(w.2)kcal").font(.system(size: 12)).opacity(0.85)
                                Spacer()
                            }
                        }
                    }
                    .padding(10)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            HStack(alignment: .top, spacing: 12) {
                if !meals.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("食事").font(.caption.bold()).foregroundColor(.white.opacity(0.85))
                        ForEach(Array(meals.enumerated()), id: \.offset) { _, m in
                            HStack(spacing: 6) {
                                Image(systemName: "fork.knife")
                                    .foregroundColor(.yellow)
                                    .font(.caption)
                                Text(m.0).font(.system(size: 13))
                                Text("\(m.1)kcal").font(.system(size: 12)).opacity(0.85)
                                Spacer()
                            }
                        }
                    }
                    .padding(10)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                if !todos.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("TODO").font(.caption.bold()).foregroundColor(.white.opacity(0.85))
                        ForEach(Array(todos.enumerated()), id: \.offset) { _, t in
                            HStack(spacing: 6) {
                                Image(systemName: t.1 ? "checkmark.square.fill" : "square")
                                    .foregroundColor(t.1 ? .blue : .white.opacity(0.55))
                                    .font(.caption)
                                Text(t.0).font(.system(size: 13))
                                    .strikethrough(t.1)
                                    .lineLimit(1)
                                Spacer()
                            }
                        }
                    }
                    .padding(10)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            // Reflection contents
            reflectionBlock(title: "✨ よかったこと", text: highlights)
            reflectionBlock(title: "🛠 改善点", text: improvements)
            reflectionBlock(title: "🎯 明日の目標", text: tomorrowGoal)
            reflectionBlock(title: "🙏 感謝", text: gratitude)

            HStack {
                Spacer()
                Text("HabitTracker")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .padding(28)
        .background(
            LinearGradient(colors: [
                Color(red: 0.35, green: 0.2, blue: 0.6),
                Color(red: 0.85, green: 0.3, blue: 0.5),
                Color(red: 0.95, green: 0.55, blue: 0.25)
            ], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
    }

    @ViewBuilder
    private func reflectionBlock(title: String, text: String) -> some View {
        if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.caption.bold()).foregroundColor(.white.opacity(0.85))
                Text(text)
                    .font(.system(size: 15))
                    .foregroundColor(.white)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(Color.white.opacity(0.12))
            .cornerRadius(10)
        }
    }
}

// Note: `ShareSheet` は ReportView.swift で定義済みの物を利用.
