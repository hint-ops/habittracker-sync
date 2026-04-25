import SwiftUI
import SwiftData
import Charts
import EventKit

// MARK: - Home Dashboard View
struct HomeView: View {
    @Binding var selectedTab: Int
    @StateObject private var habitsVM = HabitsViewModel()
    @StateObject private var todosVM = TodosViewModel()
    @StateObject private var calendarService = CalendarService.shared
    @StateObject private var workoutVM = WorkoutViewModel()
    @StateObject private var bathVM = BathViewModel()
    @StateObject private var personalization = PersonalizationEngine.shared
    @Environment(\.modelContext) private var modelContext
    @State private var selectedDate: Date = Date()
    @State private var showWorkoutSheet = false
    @State private var showBathSheet = false
    @State private var showBathRoutineSheet = false
    @State private var quickStartPlan: WorkoutPlan? = nil
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "おはよう"
        case 12..<17: return "こんにちは"
        case 17..<22: return "お疲れさま"
        default: return "こんばんは"
        }
    }
    
    private var todayFormatted: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M月d日 (EEEE)"
        return f.string(from: Date())
    }
    
    private var todayHabits: [Habit] {
        habitsVM.habits.filter { $0.isTargetDay(on: Date()) && !$0.isPaused }
    }
    
    private var completedHabitCount: Int { todayHabits.filter { $0.isCompletedToday() }.count }
    private var totalHabitCount: Int { todayHabits.count }
    private var habitRate: Double {
        guard totalHabitCount > 0 else { return 0 }
        return Double(completedHabitCount) / Double(totalHabitCount)
    }
    
    private var pendingTodos: [Todo] {
        todosVM.activeTodos.prefix(5).map { $0 }
    }
    
    private var overdueTodos: [Todo] { todosVM.overdueTodos }
    private var maxStreak: Int { habitsVM.habits.map { $0.streak }.max() ?? 0 }
    
    @State private var selectedEvent: EKEvent? = nil
    @State private var weekEventCounts: [Date: Int] = [:]
    @State private var weatherCondition: String = "sun.max.fill"
    @State private var weatherTemp: Int = 22
    @State private var weatherDescription: String = "晴れ"
    @State private var packingListItems: [String] = []
    @State private var packingListChecked: [String: Bool] = [:]
    @State private var activePacking: [PackingList] = []
    @State private var showPackingSheet = false

    // MARK: - Quick Links & News
    @State private var newsItems: [NewsItem] = []
    @State private var showNewsSheet = false
    @State private var isLoadingNews = false

    private var quickLinks: [QuickLink] {
        [
            QuickLink(name: "LINE", icon: "message.fill", color: .green, urlScheme: "line://"),
            QuickLink(name: "Instagram", icon: "camera.fill", color: .purple, urlScheme: "instagram://"),
            QuickLink(name: "メール", icon: "envelope.fill", color: .blue, urlScheme: "mailto:"),
            QuickLink(name: "Safari", icon: "safari.fill", color: .cyan, urlScheme: nil),
            QuickLink(name: "電話", icon: "phone.fill", color: .green, urlScheme: "tel:"),
            QuickLink(name: "マップ", icon: "map.fill", color: .orange, urlScheme: "maps://"),
        ]
    }

    private var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }
    
    private var selectedDayTodos: [Todo] {
        todosVM.activeTodos.filter { todo in
            guard let due = todo.dueDate else { return false }
            return Calendar.current.isDate(due, inSameDayAs: selectedDate)
        }
    }
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                headerSection
                
                // Quick Links (クイックリンク)
                quickLinksSection

                // Morning Briefing Card (朝のまとめ)
                morningBriefingCard

                // Unified Wellness Score Ring
                if let score = personalization.wellnessScore {
                    WellnessScoreRingView(score: score)
                }

                // Cross-Feature Insights (統合インサイト)
                if isToday && !personalization.insights.isEmpty {
                    insightsSection
                }

                // Personalized Suggestions (パーソナライズド提案)
                if isToday && !personalization.suggestions.isEmpty {
                    suggestionsSection
                }

                // Calendar date strip
                calendarStrip
                
                // Today's Bath Record
                if isToday { bathCard }
                
                // Today's Workout Recommendation
                if isToday { workoutRecommendationCard }
                
                // Stats (only for today)
                if isToday { todayOverview }
                
                // Calendar events for selected date
                calendarSection
                
                // Habits (only for today)
                if isToday { habitsSection }
                
                // Packing lists
                if isToday && !activePacking.isEmpty { packingListsSection }
                
                // TODOs for selected date
                todosSection
                
                // Weekly chart (only for today)
                if isToday { weeklyChart }

                // Unified Activity Timeline (横断タイムライン)
                if isToday {
                    UnifiedActivityTimelineView(
                        events: personalization.todayEvents,
                        onEventTap: { event in handleTimelineEventTap(event) }
                    )
                }

                Spacer(minLength: 30)
            }
        }
        .background(Color(.systemBackground).ignoresSafeArea())
        .onAppear {
            habitsVM.setup(context: modelContext)
            todosVM.setup(context: modelContext)
            workoutVM.setup(context: modelContext)
            workoutVM.loadData()
            workoutVM.loadWorkoutPlans()
            workoutVM.loadWorkoutLogs()
            workoutVM.generateTodayRecommendation()
            habitsVM.loadHabits()
            todosVM.loadTodos()
            bathVM.loadRecords()
            Task { let _ = await calendarService.requestCalendarAccess() }
            refreshCalendar()
            loadPackingItems()
            loadPackingLists()
            loadNews()
            personalization.analyzeAllFeatures(modelContext: modelContext)
        }
        .onChange(of: selectedDate) { _, _ in refreshCalendar() }
        .sheet(isPresented: Binding(
            get: { selectedEvent != nil },
            set: { if !$0 { selectedEvent = nil } }
        )) {
            if let event = selectedEvent {
                EventToTodoSheet(event: event, todosVM: todosVM, isPresented: Binding(
                    get: { selectedEvent != nil },
                    set: { if !$0 { selectedEvent = nil } }
                ))
            }
        }
        .sheet(isPresented: $showWorkoutSheet) {
            WorkoutView()
        }
        .sheet(isPresented: $showBathSheet, onDismiss: { bathVM.loadRecords() }) {
            BathView()
        }
        .sheet(isPresented: $showBathRoutineSheet) {
            BathRoutineView()
        }
        .fullScreenCover(item: $quickStartPlan) { plan in
            GuidedWorkoutSessionView(plan: plan, viewModel: workoutVM)
        }
        .task {
            // Continuous WiFi sync loop: pull then push every 8 seconds
            while !Task.isCancelled {
                await WiFiSyncService.shared.autoSync(context: modelContext)
                // Reload ViewModels so UI reflects any synced changes
                habitsVM.loadHabits()
                todosVM.loadTodos()
                try? await Task.sleep(for: .seconds(8))
            }
        }
    }
    
    private func refreshCalendar() {
        calendarService.loadEvents(for: selectedDate)
        weekEventCounts = calendarService.loadWeekEvents(around: selectedDate)
    }
    
    private func loadPackingItems() {
        let descriptor = FetchDescriptor<PackingList>()
        if let lists = try? modelContext.fetch(descriptor) {
            let todayItems = lists
                .filter { list in
                    guard let eventDate = list.eventDate else { return false }
                    return Calendar.current.isDateInToday(eventDate) && !list.isComplete
                }
                .flatMap { $0.items }
                .prefix(5)
            packingListItems = todayItems.map { $0.name }
            for item in packingListItems {
                packingListChecked[item] = false
            }
        }
    }

    private func loadPackingLists() {
        let descriptor = FetchDescriptor<PackingList>()
        guard let all = try? modelContext.fetch(descriptor) else { return }
        let today = Date()
        activePacking = all.filter { list in
            guard !list.isComplete else { return false }
            if let date = list.eventDate {
                let days = Calendar.current.dateComponents([.day], from: today, to: date).day ?? 0
                return days >= 0 && days <= 7
            }
            return list.totalCount > 0
        }.sorted {
            let d0 = $0.eventDate ?? Date.distantFuture
            let d1 = $1.eventDate ?? Date.distantFuture
            return d0 < d1
        }
    }

    private func loadNews() {
        isLoadingNews = true
        Task {
            do {
                newsItems = try await NewsService.shared.fetchNews()
            } catch {
                print("Failed to fetch news: \(error)")
            }
            isLoadingNews = false
        }
    }

    // MARK: - Morning Briefing Card
    private var morningBriefingCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("🌅 今朝のまとめ")
                    .font(.system(size: 17, weight: .bold))
                Spacer()
                Text(todayFormatted)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            
            // News Headlines
            if !newsItems.isEmpty {
                newsHeadlinesSection
            }

            HStack(spacing: 12) {
                // Weather
                VStack(spacing: 4) {
                    Image(systemName: weatherCondition)
                        .font(.system(size: 28))
                        .foregroundColor(.orange)
                    Text("\(weatherTemp)°")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                    Text(weatherDescription)
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.secondarySystemGroupedBackground))
                )
                
                // Quick check items
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(packingListItems.prefix(3), id: \.self) { item in
                        HStack(spacing: 8) {
                            Button {
                                withAnimation(.spring(response: 0.2)) {
                                    packingListChecked[item]?.toggle()
                                }
                            } label: {
                                Image(systemName: packingListChecked[item] == true ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 14))
                                    .foregroundColor(packingListChecked[item] == true ? .progressGreen : .secondary)
                            }
                            .buttonStyle(.plain)
                            
                            Text(item)
                                .font(.system(size: 13))
                                .foregroundColor(packingListChecked[item] == true ? .secondary : .primary)
                                .strikethrough(packingListChecked[item] == true)
                                .lineLimit(1)
                        }
                    }
                    if packingListItems.isEmpty {
                        Text("持ち物リストなし")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 10)
                .padding(.horizontal, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.secondarySystemGroupedBackground))
                )
            }
            
            // Today's agenda preview
            HStack(spacing: 10) {
                briefingItem(icon: "calendar", count: calendarService.todayEvents.count, label: "予定", color: .purple)
                briefingItem(icon: "checkmark.circle", count: completedHabitCount, label: "習慣", color: .progressGreen)
                briefingItem(icon: "list.bullet", count: todosVM.activeTodos.count, label: "TODO", color: .turquoise)
                briefingItem(icon: "flame.fill", count: maxStreak, label: "連続", color: .orange)
                briefingItem(icon: "drop.fill", count: bathVM.records.filter { Calendar.current.isDate($0.endTime, inSameDayAs: Date()) }.count, label: "お風呂", color: .blue)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(
                            LinearGradient(colors: [.orange.opacity(0.3), .pink.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing),
                            lineWidth: 1
                        )
                )
        )
        .padding(.horizontal, 16)
    }

    private func briefingItem(icon: String, count: Int, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color)
            Text("\(count)")
                .font(.system(size: 16, weight: .bold, design: .rounded))
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(color.opacity(0.1))
        )
    }

    // MARK: - News Headlines Section
    private var newsHeadlinesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "newspaper.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.turquoise)
                Text("主要ニュース")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.turquoise)
                Spacer()
                Button {
                    showNewsSheet = true
                } label: {
                    Text("もっと見る")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                ForEach(newsItems.prefix(2)) { item in
                    HStack(spacing: 8) {
                        Text(item.source)
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.turquoise)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(
                                Capsule()
                                    .fill(Color.turquoise.opacity(0.12))
                            )

                        Text(item.title)
                            .font(.system(size: 12))
                            .foregroundColor(.primary)
                            .lineLimit(1)

                        Spacer()
                    }
                }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.turquoise.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.turquoise.opacity(0.15), lineWidth: 1)
                )
        )
    }

    // MARK: - Quick Links Section
    private var quickLinksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("📱 クイックアクセス")
                    .font(.system(size: 17, weight: .bold))
                Spacer()

                Button { showNewsSheet = true } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "newspaper.fill")
                            .font(.caption)
                        Text("ニュース")
                            .font(.caption)
                    }
                    .foregroundColor(.turquoise)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.turquoise.opacity(0.12))
                    )
                }
            }
            .padding(.horizontal, 16)

            // Quick Links Scroll
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(quickLinks) { link in
                        Button {
                            openLink(link)
                        } label: {
                            VStack(spacing: 8) {
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [link.color.opacity(0.2), link.color.opacity(0.1)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 56, height: 56)
                                        .shadow(color: link.color.opacity(0.2), radius: 8, x: 0, y: 4)

                                    Image(systemName: link.icon)
                                        .font(.system(size: 24))
                                        .foregroundColor(link.color)
                                }

                                Text(link.name)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.primary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 4)
            }
        }
        .padding(.vertical, 8)
        .sheet(isPresented: $showNewsSheet) {
            NewsSheet(newsItems: $newsItems, isLoading: $isLoadingNews)
        }
    }

    private func openLink(_ link: QuickLink) {
        guard let scheme = link.urlScheme else {
            showNewsSheet = true
            return
        }
        guard let url = URL(string: scheme) else { return }
        UIApplication.shared.open(url, options: [:]) { success in
            if !success {
                // アプリ未インストールの場合はニュースシートを代替表示
                DispatchQueue.main.async { showNewsSheet = true }
            }
        }
    }


    // MARK: - Header
    private var headerSection: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(greeting + " 👋")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                    Text(todayFormatted)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 56)
            .padding(.bottom, 12)
        }
    }
    
    // MARK: - Today Overview (combined stats)
    private var todayOverview: some View {
        HStack(spacing: 0) {
            overviewStat(
                value: "\(completedHabitCount)/\(totalHabitCount)",
                label: "習慣",
                icon: "checkmark.circle.fill",
                color: .progressGreen
            )
            Divider().frame(height: 36)
            overviewStat(
                value: "\(todosVM.activeTodos.count)",
                label: "TODO残り",
                icon: "list.bullet",
                color: .turquoise
            )
            Divider().frame(height: 36)
            overviewStat(
                value: "\(calendarService.todayEvents.count)",
                label: "予定",
                icon: "calendar",
                color: .purple
            )
            Divider().frame(height: 36)
            overviewStat(
                value: "\(maxStreak)日",
                label: "連続",
                icon: "flame.fill",
                color: .orange
            )
        }
        .padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemGroupedBackground)))
        .padding(.horizontal, 16)
    }
    
    private func overviewStat(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Bath Card
    private var bathCard: some View {
        let cal = Calendar.current
        let todayRecord = bathVM.records.filter { cal.isDate($0.endTime, inSameDayAs: Date()) }.sorted { $0.endTime > $1.endTime }.first
        
        return Button {
            showBathSheet = true
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 44, height: 44)
                    Image(systemName: "drop.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    if let record = todayRecord {
                        Text("今日はお風呂済み ✅")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.primary)
                        Text("\(record.durationMinutes)分・\(record.satisfaction.displayName)")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    } else {
                        Text("お風呂に入ろう 🛁")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.primary)
                        Text("タップして入浴を記録")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                Button {
                    showBathRoutineSheet = true
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: "list.bullet.rectangle")
                            .font(.system(size: 14))
                            .foregroundColor(.cyan)
                        Text("ルーチン")
                            .font(.system(size: 9))
                            .foregroundColor(.cyan)
                    }
                }
                .buttonStyle(.plain)
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.blue)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(LinearGradient(colors: [.blue.opacity(0.3), .cyan.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
    }
    
    // MARK: - Calendar Strip
    private var calendarStrip: some View {
        let cal = Calendar.current
        let dayFormatter = DateFormatter()
        let _ = { dayFormatter.locale = Locale(identifier: "ja_JP"); dayFormatter.dateFormat = "E" }()
        let numFormatter = DateFormatter()
        let _ = { numFormatter.dateFormat = "d" }()
        
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(-3...3, id: \.self) { offset in
                    let date = cal.date(byAdding: .day, value: offset, to: Date())!
                    let isSelected = cal.isDate(date, inSameDayAs: selectedDate)
                    let isTodayDate = cal.isDateInToday(date)
                    let dayStart = cal.startOfDay(for: date)
                    let eventCount = weekEventCounts[dayStart] ?? 0
                    
                    Button {
                        withAnimation(.spring(response: 0.25)) { selectedDate = date }
                    } label: {
                        VStack(spacing: 6) {
                            Text(dayFormatter.string(from: date))
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(isSelected ? .white : .secondary)
                            
                            Text(numFormatter.string(from: date))
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(isSelected ? .white : .primary)
                            
                            // Event dots
                            HStack(spacing: 2) {
                                ForEach(0..<min(eventCount, 3), id: \.self) { _ in
                                    Circle()
                                        .fill(isSelected ? Color.white : Color.purple)
                                        .frame(width: 4, height: 4)
                                }
                            }
                            .frame(height: 4)
                        }
                        .frame(width: 48, height: 72)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(isSelected ? Color.turquoise : (isTodayDate ? Color.turquoise.opacity(0.1) : Color(.secondarySystemGroupedBackground)))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .strokeBorder(isTodayDate && !isSelected ? Color.turquoise.opacity(0.5) : .clear, lineWidth: 1.5)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }
    
    // MARK: - Calendar Section
    private var calendarSection: some View {
        let events = calendarService.events
        let dateLabel = isToday ? "今日の予定" : dateLabelFor(selectedDate)
        
        return VStack(alignment: .leading, spacing: 10) {
            sectionHeader("📅 \(dateLabel)", count: events.count)
            
            if events.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "calendar")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                    Text("予定なし")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemGroupedBackground)))
            } else {
                ForEach(events.prefix(6), id: \.eventIdentifier) { event in
                    Button {
                        selectedEvent = event
                    } label: {
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color(cgColor: event.calendar.cgColor))
                                .frame(width: 4, height: 40)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(event.title ?? "予定")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.primary)
                                    .lineLimit(1)
                                if let start = event.startDate, let end = event.endDate {
                                    Text("\(eventTimeString(start)) - \(eventTimeString(end))")
                                        .font(.system(size: 11))
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            Spacer()
                            
                            Image(systemName: "plus.circle")
                                .font(.system(size: 16))
                                .foregroundColor(.turquoise)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemGroupedBackground)))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 16)
    }
    
    private func dateLabelFor(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M/d の予定"
        return f.string(from: date)
    }
    
    // MARK: - Habits Section
    private var habitsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                sectionHeader("✅ 今日の習慣", count: totalHabitCount)
                Spacer()
                // Progress pill
                Text("\(Int(habitRate * 100))%")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(habitRate >= 1.0 ? .white : .turquoise)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        Capsule().fill(habitRate >= 1.0 ? Color.progressGreen : Color.turquoise.opacity(0.15))
                    )
                    .padding(.trailing, 16)
            }
            
            if todayHabits.isEmpty {
                Button { selectedTab = 1 } label: {
                    emptyCard("タップして習慣を追加しよう →", icon: "plus.circle.dashed")
                }
                .buttonStyle(.plain)
            } else {
                ForEach(todayHabits.prefix(5)) { habit in
                    habitRow(habit)
                }
                if todayHabits.count > 5 {
                    moreLink("他 \(todayHabits.count - 5) 件")
                }
            }
        }
        .padding(.horizontal, 16)
    }
    
    private func habitRow(_ habit: Habit) -> some View {
        let done = habit.isCompletedToday()
        return HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: done
                                ? [Color.progressGreen.opacity(0.2), Color.progressGreen.opacity(0.1)]
                                : [Color.turquoise.opacity(0.2), Color.turquoise.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)

                Text(habit.emoji)
                    .font(.system(size: 22))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(habit.name)
                    .font(.system(size: 15, weight: .medium))
                    .strikethrough(done, color: .secondary)
                    .foregroundColor(done ? .secondary : .primary)
                if habit.streak > 0 {
                    Text("\(habit.streak)日連続 🔥")
                        .font(.system(size: 11))
                        .foregroundColor(.orange)
                }
            }

            Spacer()

            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    habitsVM.toggleHabitCompletion(habit)
                }
            } label: {
                ZStack {
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: done
                                    ? [Color.progressGreen, Color(red: 0.1, green: 0.7, blue: 0.4)]
                                    : [Color.turquoise, Color.turquoise.opacity(0.6)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                        .frame(width: 30, height: 30)

                    if done {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.progressGreen, Color(red: 0.1, green: 0.7, blue: 0.4)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 22, height: 22)
                            .shadow(color: Color.progressGreen.opacity(0.4), radius: 4, x: 0, y: 2)

                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.2), radius: 1, x: 0, y: 1)
                    }
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(
                            done
                                ? LinearGradient(colors: [Color.progressGreen.opacity(0.4), Color.progressGreen.opacity(0.1)], startPoint: .leading, endPoint: .trailing)
                                : LinearGradient(colors: [Color.turquoise.opacity(0.2), Color.turquoise.opacity(0.05)], startPoint: .leading, endPoint: .trailing),
                            lineWidth: 1
                        )
                )
        )
        .opacity(done ? 0.8 : 1)
    }
    
    // MARK: - TODOs Section
    private var todosSection: some View {
        let dayTodos = selectedDayTodos
        let dateLabel = isToday ? "TODO" : "\(dateLabelForTodo(selectedDate))のTODO"
        
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                sectionHeader("📋 \(dateLabel)", count: dayTodos.count)
                Spacer()
                if !overdueTodos.isEmpty && isToday {
                    Text("⚠️ \(overdueTodos.count)件 期限切れ")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.red)
                        .padding(.trailing, 16)
                }
            }
            
            if dayTodos.isEmpty {
                Button { selectedTab = 2 } label: {
                    emptyCard("タップしてTODOを追加しよう →", icon: "tray")
                }
                .buttonStyle(.plain)
            } else {
                ForEach(dayTodos.prefix(5)) { todo in
                    todoRow(todo)
                }
                if dayTodos.count > 5 {
                    moreLink("他 \(dayTodos.count - 5) 件")
                }
            }
        }
        .padding(.horizontal, 16)
    }
    
    private func dateLabelForTodo(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M/d"
        return f.string(from: date)
    }
    
    private func todoRow(_ todo: Todo) -> some View {
        HStack(spacing: 12) {
            // Tap-to-complete checkbox
            Button {
                withAnimation(.spring(response: 0.3)) {
                    todosVM.toggleTodoCompletion(todo)
                }
            } label: {
                ZStack {
                    Circle()
                        .stroke(todoPriorityColor(todo), lineWidth: 2)
                        .frame(width: 24, height: 24)
                }
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(todo.title)
                    .font(.system(size: 14, weight: .medium))
                    .lineLimit(1)
                
                HStack(spacing: 6) {
                    Text("\(todo.category.emoji) \(todo.category.displayName)")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                    
                    if let due = todo.dueDate {
                        Text("•").font(.caption2).foregroundColor(.secondary)
                        Text(dueDateText(due))
                            .font(.system(size: 10, weight: todo.isOverdue ? .bold : .regular))
                            .foregroundColor(todo.isOverdue ? .red : (todo.isDueToday ? .orange : .secondary))
                    }
                }
            }
            
            Spacer()
            
            // Priority dot
            Circle()
                .fill(todoPriorityColor(todo))
                .frame(width: 7, height: 7)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(todo.isOverdue ? Color.red.opacity(0.4) : .clear, lineWidth: 1)
                )
        )
    }

    // MARK: - Packing Lists Section
    private var packingListsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                sectionHeader("🎒 持ち物リスト", count: activePacking.count)
                Spacer()
                Button {
                    showPackingSheet = true
                } label: {
                    Text("すべて見る")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.turquoise)
                }
                .padding(.trailing, 16)
            }

            ForEach(activePacking.prefix(2)) { list in
                packingListHomeCard(list)
            }
        }
        .padding(.horizontal, 16)
        .sheet(isPresented: $showPackingSheet) {
            PackingListsView()
                .environment(\.modelContext, modelContext)
        }
    }

    private func packingListHomeCard(_ list: PackingList) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack(spacing: 10) {
                Text(list.emoji)
                    .font(.system(size: 24))
                VStack(alignment: .leading, spacing: 2) {
                    Text(list.title)
                        .font(.system(size: 15, weight: .semibold))
                    if let date = list.eventDate {
                        let days = Calendar.current.dateComponents([.day], from: Date(), to: date).day ?? 0
                        Text(days == 0 ? "今日" : "\(days)日後")
                            .font(.system(size: 11))
                            .foregroundColor(days <= 1 ? .orange : .secondary)
                    }
                }
                Spacer()
                // Progress ring
                ZStack {
                    Circle().stroke(Color(.systemGray5), lineWidth: 3).frame(width: 36, height: 36)
                    Circle()
                        .trim(from: 0, to: list.progress)
                        .stroke(list.isComplete ? Color.progressGreen : Color.turquoise,
                                style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .frame(width: 36, height: 36)
                        .rotationEffect(.degrees(-90))
                    Text("\(Int(list.progress * 100))%")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(.secondary)
                }
            }

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(.systemGray5)).frame(height: 4)
                    Capsule()
                        .fill(list.isComplete ? Color.progressGreen : Color.turquoise)
                        .frame(width: geo.size.width * list.progress, height: 4)
                }
            }
            .frame(height: 4)

            // Top unchecked items
            let unchecked = list.items.filter { !$0.isChecked }.prefix(3)
            if unchecked.isEmpty {
                Text("✅ すべて準備完了！")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.progressGreen)
            } else {
                ForEach(Array(unchecked), id: \.id) { item in
                    HStack(spacing: 8) {
                        Button {
                            withAnimation(.spring(response: 0.25)) {
                                item.isChecked = true
                                try? modelContext.save()
                                loadPackingLists()
                            }
                        } label: {
                            Image(systemName: "circle")
                                .font(.system(size: 16))
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(.plain)
                        Text(item.name)
                            .font(.system(size: 13))
                            .foregroundColor(.primary)
                        Spacer()
                    }
                }
                if list.items.filter({ !$0.isChecked }).count > 3 {
                    Text("他 \(list.items.filter({ !$0.isChecked }).count - 3) 件…")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    // MARK: - Weekly Chart
    private var weeklyChart: some View {

        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("📊 週間サマリー", count: nil)
            
            Chart(weeklyData, id: \.day) { item in
                BarMark(
                    x: .value("曜日", item.day),
                    y: .value("達成率", item.rate)
                )
                .foregroundStyle(
                    LinearGradient(colors: [.turquoise, .progressGreen], startPoint: .bottom, endPoint: .top)
                )
                .cornerRadius(5)
            }
            .frame(height: 120)
            .chartYScale(domain: 0...1)
            .chartYAxis {
                AxisMarks(values: [0, 0.5, 1.0]) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.3))
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text("\(Int(v * 100))%").font(.system(size: 9))
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks { _ in AxisValueLabel().font(.system(size: 10)) }
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemGroupedBackground)))
        }
        .padding(.horizontal, 16)
    }
    
    private var weeklyData: [WeeklyDataPoint] {
        let cal = Calendar.current
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "E"
        
        return (-6...0).map { offset in
            let date = cal.date(byAdding: .day, value: offset, to: Date())!
            let dayHabits = habitsVM.habits.filter { $0.isTargetDay(on: date) && !$0.isPaused }
            let completed = dayHabits.filter { habit in
                habit.records.contains { record in
                    cal.isDate(record.date, inSameDayAs: date) && record.completed
                }
            }.count
            let rate = dayHabits.isEmpty ? 0 : Double(completed) / Double(dayHabits.count)
            return WeeklyDataPoint(day: f.string(from: date), rate: rate)
        }
    }
    
    // MARK: - Helpers
    private func sectionHeader(_ title: String, count: Int?) -> some View {
        HStack(spacing: 4) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
            if let count {
                Text("\(count)")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private func emptyCard(_ text: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.turquoise)
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.secondary)
            Spacer()
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemGroupedBackground)))
    }
    
    private func moreLink(_ text: String) -> some View {
        HStack {
            Spacer()
            Text(text)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.turquoise)
            Image(systemName: "chevron.right")
                .font(.system(size: 10))
                .foregroundColor(.turquoise)
            Spacer()
        }
        .padding(.top, 2)
    }
    
    private func todoPriorityColor(_ todo: Todo) -> Color {
        switch todo.priority {
        case .high: return .red
        case .medium: return .orange
        case .low: return .gray
        }
    }
    
    private func dueDateText(_ date: Date) -> String {
        let cal = Calendar.current
        if cal.isDateInToday(date) { return "今日" }
        if cal.isDateInTomorrow(date) { return "明日" }
        if cal.isDateInYesterday(date) { return "昨日" }
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M/d"
        return f.string(from: date)
    }
    
    private func eventTimeString(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "H:mm"
        return f.string(from: date)
    }


// MARK: - Supporting Types
struct WeeklyDataPoint {
    let day: String
    let rate: Double
}

struct StatBadge: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(color)
                Text(value)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
            }
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

    // MARK: - Workout Recommendation Card
    private var workoutRecommendationCard: some View {
        Group {
            if let rec = workoutVM.todayRecommendation {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(rec.color.opacity(0.18))
                                .frame(width: 40, height: 40)
                            Image(systemName: rec.icon)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(rec.color)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(rec.title)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.primary)
                            Text(rec.subtitle)
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                        
                        Spacer()
                        
                        if rec.alreadyWorkedOutToday {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(.progressGreen)
                        } else if rec.isRestDay {
                            Image(systemName: "leaf.fill")
                                .font(.system(size: 18))
                                .foregroundColor(.green)
                        }
                    }
                    
                    // Exercise chips
                    if !rec.suggestedExercises.isEmpty && !rec.alreadyWorkedOutToday {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(rec.suggestedExercises.prefix(4)) { exercise in
                                    Button {
                                        let we: WorkoutExercise = WorkoutExercise(
                                            name: exercise.name,
                                            category: exercise.category,
                                            sets: exercise.defaultSets,
                                            reps: exercise.defaultReps,
                                            duration: exercise.defaultDurationSeconds,
                                            restSeconds: exercise.defaultRestSeconds
                                        )
                                        let plan: WorkoutPlan = WorkoutPlan(
                                            name: exercise.name,
                                            description: "クイックスタート",
                                            exercises: [we],
                                            difficulty: exercise.difficulty
                                        )
                                        quickStartPlan = plan
                                    } label: {
                                        let labelColor: Color = exercise.category.color
                                        HStack(spacing: 4) {
                                            Image(systemName: exercise.icon)
                                                .font(.system(size: 10))
                                                .foregroundColor(labelColor)
                                            Text(exercise.name)
                                                .font(.system(size: 11, weight: .medium))
                                        }
                                        .foregroundColor(.primary)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(
                                            Capsule()
                                                .fill(labelColor.opacity(0.12))
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    
                    // Tip
                    if !rec.tip.isEmpty {
                        HStack(spacing: 6) {
                            Image(systemName: "lightbulb.fill")
                                .font(.system(size: 11))
                                .foregroundColor(.yellow)
                            Text(rec.tip)
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                        .padding(8)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.yellow.opacity(0.08))
                        )
                    }
                    
                    // Action button
                    if !rec.alreadyWorkedOutToday {
                        Button {
                            showWorkoutSheet = true
                        } label: {
                            HStack {
                                Image(systemName: "play.fill")
                                    .font(.system(size: 12, weight: .bold))
                                Text("トレーニングを開始")
                                    .font(.system(size: 13, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [rec.color, rec.color.opacity(0.75)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.secondarySystemGroupedBackground))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [rec.color.opacity(0.4), rec.color.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1.5
                                )
                        )
                )
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - Cross-Feature Integration Sections
    private var insightsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "sparkles")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(LinearGradient(colors: [.purple, .turquoise], startPoint: .leading, endPoint: .trailing))
                Text("統合インサイト")
                    .font(.system(size: 18, weight: .bold))
                Spacer()
                Text("\(personalization.insights.count)件")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 16)

            VStack(spacing: 10) {
                ForEach(personalization.insights.prefix(3)) { insight in
                    InsightCardView(insight: insight) {
                        handleInsightAction(destination: insight.actionDestination)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var suggestionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing))
                Text("パーソナライズド提案")
                    .font(.system(size: 18, weight: .bold))
                Spacer()
            }
            .padding(.horizontal, 16)

            VStack(spacing: 8) {
                ForEach(personalization.suggestions.prefix(3)) { suggestion in
                    SuggestionPillView(suggestion: suggestion) {
                        handleInsightAction(destination: suggestion.targetFeature == .habitCompleted ? nil : suggestion.targetFeature.rawValue)
                        if suggestion.targetFeature == .habitCompleted {
                            selectedTab = 1
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func handleInsightAction(destination: String?) {
        guard let dest = destination else { return }
        switch dest {
        case "sleep": selectedTab = 3; NotificationCenter.default.post(name: .navigateFromNotification, object: nil, userInfo: ["targetView": "sleepRecord"])
        case "workout": selectedTab = 3; NotificationCenter.default.post(name: .navigateFromNotification, object: nil, userInfo: ["targetView": "workout"])
        case "bath": selectedTab = 3; NotificationCenter.default.post(name: .navigateFromNotification, object: nil, userInfo: ["targetView": "bathRecord"])
        case "habits": selectedTab = 1
        default: break
        }
    }

    private func handleTimelineEventTap(_ event: UnifiedActivityEvent) {
        switch event.type {
        case .habitCompleted, .habitSkipped:
            selectedTab = 1
        case .workoutLogged, .runSession:
            selectedTab = 3
        case .sleepRecorded:
            selectedTab = 3
            NotificationCenter.default.post(name: .navigateFromNotification, object: nil, userInfo: ["targetView": "sleepRecord"])
        case .bathRecorded:
            selectedTab = 3
            NotificationCenter.default.post(name: .navigateFromNotification, object: nil, userInfo: ["targetView": "bathRecord"])
        case .todoCompleted:
            selectedTab = 2
        default:
            break
        }
    }
}

// MARK: - Event to TODO Sheet
struct EventToTodoSheet: View {
    let event: EKEvent
    @ObservedObject var todosVM: TodosViewModel
    @Binding var isPresented: Bool
    @Environment(\.modelContext) private var modelContext
    
    @State private var title: String = ""
    @State private var notes: String = ""
    @State private var priority: TodoPriority = .medium
    @State private var category: TodoCategory = .other
    @State private var belongings: [String] = []
    @State private var newBelonging: String = ""
    @State private var includeBelongings: Bool = true
    
    private var suggestedTitle: String {
        event.title ?? ""
    }
    
    private var suggestedCategory: TodoCategory {
        let eventTitle = (event.title ?? "").lowercased()
        if eventTitle.contains("mtg") || eventTitle.contains("会議") || eventTitle.contains("meeting") {
            return .work
        } else if eventTitle.contains("買い物") || eventTitle.contains("買う") || eventTitle.contains("shop") {
            return .shopping
        } else if eventTitle.contains("医者") || eventTitle.contains("病院") || eventTitle.contains("歯医者") {
            return .health
        } else if eventTitle.contains("勉強") || eventTitle.contains("学習") || eventTitle.contains("study") {
            return .study
        } else if eventTitle.contains("家事") || eventTitle.contains("掃除") || eventTitle.contains("clean") {
            return .personal
        } else if eventTitle.contains("旅行") || eventTitle.contains("trip") || eventTitle.contains("出張") {
            return .other
        } else if eventTitle.contains("ジム") || eventTitle.contains("運動") || eventTitle.contains("gym") {
            return .health
        }
        return .other
    }
    
    private var defaultBelongings: [String] {
        switch category {
        case .work:
            return ["ノートPC", "充電器", "名刺", "メモ帳", "筆記用具"]
        case .shopping:
            return ["財布", "エコバッグ", "買い物リスト", "ポイントカード"]
        case .health:
            return ["保険証", "診察券", "お薬手帳", "マスク", "現金"]
        case .study:
            return ["ノート", "筆記用具", "教科書", "パソコン", "充電器"]
        case .personal:
            return ["ゴミ袋", "掃除用具", "洗剤"]
        default:
            if let eventTitle = event.title?.lowercased() {
                if eventTitle.contains("旅行") || eventTitle.contains("出張") {
                    return ["パスポート/身分証", "充電器", "着替え", "化粧品", "現金/カード"]
                } else if eventTitle.contains("ジム") || eventTitle.contains("運動") {
                    return ["タオル", "水", "運動着", "シューズ"]
                } else if eventTitle.contains("面接") || eventTitle.contains("面談") {
                    return ["履歴書", "名刺", "筆記用具", "身分証明書"]
                } else if eventTitle.contains("パーティ") || eventTitle.contains("飲み会") {
                    return ["プレゼント", "現金", "充電器"]
                }
            }
            return []
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("予定情報")) {
                    HStack {
                        Text("📅")
                        Text(event.title ?? "予定")
                            .font(.system(size: 16, weight: .medium))
                    }
                    if let start = event.startDate {
                        HStack {
                            Text("🕐")
                            Text(formatDate(start))
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                    }
                    if let location = event.location, !location.isEmpty {
                        HStack {
                            Text("📍")
                            Text(location)
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Section(header: Text("TODO内容")) {
                    TextField("タイトル", text: $title)
                    TextEditor(text: $notes)
                        .frame(minHeight: 60)
                        .overlay(
                            Text("メモ（任意）")
                                .foregroundColor(.secondary.opacity(0.5))
                                .opacity(notes.isEmpty ? 1 : 0)
                        )
                }
                
                Section(header: Text("設定")) {
                    Picker("優先度", selection: $priority) {
                        ForEach(TodoPriority.allCases, id: \.self) { p in
                            Label(p.displayName, systemImage: p == .high ? "exclamationmark.circle.fill" : (p == .medium ? "exclamationmark.circle" : "checkmark.circle"))
                                .foregroundColor(p == .high ? .red : (p == .medium ? .orange : .gray))
                                .tag(p)
                        }
                    }
                    
                    Picker("カテゴリ", selection: $category) {
                        ForEach(TodoCategory.allCases, id: \.self) { c in
                            Text("\(c.emoji) \(c.displayName)").tag(c)
                        }
                    }
                    .onChange(of: category) { _, _ in
                        belongings = defaultBelongings
                    }
                }
                
                // Belongings Section
                Section(header: 
                    HStack {
                        Text("🎒 持ち物チェックリスト")
                        Spacer()
                        Toggle("", isOn: $includeBelongings)
                    }
                ) {
                    if includeBelongings {
                        if belongings.isEmpty {
                            Text("カテゴリを選択すると持ち物が提案されます")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(belongings, id: \.self) { item in
                                HStack {
                                    Image(systemName: "checkmark.square")
                                        .foregroundColor(.turquoise)
                                    Text(item)
                                    Spacer()
                                    Button {
                                        withAnimation {
                                            belongings.removeAll { $0 == item }
                                        }
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .foregroundColor(.red.opacity(0.7))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        
                        HStack {
                            Image(systemName: "plus.circle")
                                .foregroundColor(.turquoise)
                            TextField("持ち物を追加", text: $newBelonging)
                            Button {
                                addBelonging()
                            } label: {
                                Text("追加")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.turquoise)
                            }
                            .disabled(newBelonging.isEmpty)
                        }
                    } else {
                        Text("持ち物チェックリストを追加しない")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("予定からTODO作成")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("作成") {
                        createTodo()
                    }
                    .disabled(title.isEmpty)
                }
            }
            .onAppear {
                todosVM.setup(context: modelContext)
                title = suggestedTitle
                category = suggestedCategory
                belongings = defaultBelongings
            }
        }
    }
    
    private func addBelonging() {
        guard !newBelonging.isEmpty else { return }
        withAnimation {
            belongings.append(newBelonging)
            newBelonging = ""
        }
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
    }
    
    private func createTodo() {
        let todo = Todo(
            title: title.isEmpty ? (event.title ?? "予定") : title,
            memo: notes.isEmpty ? (event.notes ?? "") : notes,
            priorityRawValue: priority.rawValue,
            categoryRawValue: category.rawValue,
            dueDate: event.startDate
        )
        
        // Add belongings as subtasks if enabled
        if includeBelongings && !belongings.isEmpty {
            for item in belongings {
                let subtask = Subtask(title: "\(item)")
                todo.subtasks.append(subtask)
            }
        }
        
        todosVM.addTodo(todo)
        isPresented = false
    }
    
    private func formatDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M/d H:mm"
        return f.string(from: date)
    }
}
