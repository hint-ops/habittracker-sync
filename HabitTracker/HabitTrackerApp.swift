import SwiftUI
import SwiftData
import WidgetKit

@main
struct HabitTrackerApp: App {
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                // アプリがアクティブになったら設定済みの自動通知を再スケジュールし、Widgetも更新
                NotificationSettings.shared.reapplyScheduledNotifications()
                // モデルコンテキストは別途アクセスできないため、Widget側の再読み込みだけ促す
                #if canImport(WidgetKit)
                WidgetCenter.shared.reloadAllTimelines()
                #endif
                // 横断パーソナライズ再分析は ContentView の onAppear / task で実行
            }
        }
        .modelContainer(for: [
            Habit.self,
            HabitRecord.self,
            Todo.self,
            Subtask.self,
            WorkoutRecord.self,
            RunSession.self,
            NeuralSkill.self,
            DiaryEntry.self,
            DiaryStamp.self,
            Badge.self,
            Achievement.self,
            UserStats.self,
            UserProfile.self,
            DailyLoginBonus.self,
            DailyMission.self,
            WeeklyChallenge.self,
            HeatmapData.self,
            PackingList.self,
            PackingItem.self,
            DailyReflection.self,
            BucketListItem.self,
            Course.self,
            CourseSchedule.self,
            RunningTrainingPlan.self,
            RoadmapPhaseConfig.self,
            ScholarshipTodo.self,
            PianoPracticePlan.self,
            PianoTargetPiece.self,
            PianoBasicExercise.self,
            PianoPracticeStep.self,
            PianoDailyLog.self,
            MangaReadingPlan.self,
            MangaVolume.self,
            MangaReadingLog.self,
            MovieRecord.self,
            WatchlistItem.self,
            LiquidSelfCoreValue.self,
            LiquidSelfContext.self,
            LiquidSelfEntry.self,
            SecretZoneEntry.self,
            SecretZoneNote.self,
            LifeTreeNodeModel.self,
            RelationshipNode.self
        ])
    }
}

struct ContentView: View {
    @State private var selectedTab = 0
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        Group {
            if !hasSeenOnboarding {
                OnboardingView(hasSeenOnboarding: $hasSeenOnboarding)
            } else {
                MainTabView(selectedTab: $selectedTab)
            }
        }
        .onAppear {
            MigrationService.shared.migrateIfNeeded(modelContext: modelContext)
            MigrationService.shared.migrateJournalToDiaryIfNeeded(modelContext: modelContext)
            MigrationService.shared.insertDefaultCoursesIfNeeded(modelContext: modelContext)
            LiquidSelfContext.seedDefaults(context: modelContext)
            LiquidSelfContext.seedCoreValuesIfNeeded(context: modelContext)
            // 横断パーソナライズ分析を起動時に実行
            PersonalizationEngine.shared.analyzeAllFeatures(modelContext: modelContext)
        }
        .task {
            let _ = await NotificationService.shared.requestPermission()
            SmartNotificationManager.shared.requestAuthorization()
            let _ = await CalendarService.shared.requestCalendarAccess()
            // アクティブ時に再分析
            PersonalizationEngine.shared.analyzeAllFeatures(modelContext: modelContext)
        }
    }
}

struct MainTabView: View {
    @Binding var selectedTab: Int
    @State private var animateTab = false
    @State private var lifeDestination: LifeDestination? = nil

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem {
                    TabBarIcon(icon: "house.fill", title: "ホーム", isSelected: selectedTab == 0)
                }
                .tag(0)

            HabitsView()
                .tabItem {
                    TabBarIcon(icon: "checkmark.circle.fill", title: "習慣", isSelected: selectedTab == 1)
                }
                .tag(1)

            TodosView()
                .tabItem {
                    TabBarIcon(icon: "list.bullet.clipboard.fill", title: "TODO", isSelected: selectedTab == 2)
                }
                .tag(2)

            LifeView(presentedDestination: $lifeDestination)
                .tabItem {
                    TabBarIcon(icon: "heart.circle.fill", title: "ライフ", isSelected: selectedTab == 3)
                }
                .tag(3)

            MoreView()
                .tabItem {
                    TabBarIcon(icon: "ellipsis.circle.fill", title: "その他", isSelected: selectedTab == 4)
                }
                .tag(4)
        }
        .tint(.turquoise)
        .onReceive(NotificationCenter.default.publisher(for: .navigateFromNotification)) { notification in
            guard let userInfo = notification.userInfo,
                  let targetView = userInfo["targetView"] as? String else { return }
            
            switch targetView {
            case "sleepRecord", "bathRecord", "bathRoutine":
                selectedTab = 3
                if targetView == "sleepRecord" {
                    lifeDestination = .sleep
                } else if targetView == "bathRecord" {
                    lifeDestination = .bath
                } else if targetView == "bathRoutine" {
                    lifeDestination = .bathRoutine
                }
            case "habit":
                selectedTab = 1
            case "workout":
                selectedTab = 3
                lifeDestination = .workout
            default:
                break
            }
        }
    }
}

struct TabBarIcon: View {
    let icon: String
    let title: String
    let isSelected: Bool
    @State private var animate = false

    var body: some View {
        VStack(spacing: 2) {
            ZStack {
                if isSelected {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.turquoise.opacity(0.2), .orange.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 30)
                        .scaleEffect(animate ? 1.1 : 1.0)
                }

                Image(systemName: icon)
                    .font(.system(size: 22, weight: isSelected ? .bold : .medium))
                    .foregroundStyle(
                        isSelected
                            ? LinearGradient(colors: [.turquoise, .orange], startPoint: .topLeading, endPoint: .bottomTrailing)
                            : LinearGradient(colors: [.gray], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .scaleEffect(isSelected && animate ? 1.15 : 1.0)
            }
            .onAppear {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6).repeatForever(autoreverses: true)) {
                    animate = true
                }
            }

            Text(title)
                .font(.system(size: 9, weight: isSelected ? .bold : .medium))
                .foregroundStyle(
                    isSelected
                        ? LinearGradient(colors: [.turquoise, .orange], startPoint: .leading, endPoint: .trailing)
                        : LinearGradient(colors: [.gray], startPoint: .leading, endPoint: .trailing)
                )
        }
    }
}

extension Color {
    static let turquoise = Color(red: 69/255, green: 183/255, blue: 209/255)
    static let progressGreen = Color(red: 76/255, green: 175/255, blue: 80/255)
    static let warmGray = Color(red: 245/255, green: 245/255, blue: 245/255)
    
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Onboarding View
struct OnboardingView: View {
    @Binding var hasSeenOnboarding: Bool
    @State private var currentPage = 0
    
    let pages = [
        OnboardingPage(
            image: "checkmark.circle.fill",
            title: "習慣を作ろう",
            description: "毎日の小さな習慣が、大きな変化を生み出します"
        ),
        OnboardingPage(
            image: "flame.fill",
            title: "連続記録を目指そう",
            description: "継続は力なり。記録を重ねてレベルアップ！"
        ),
        OnboardingPage(
            image: "trophy.fill",
            title: "報酬をゲット",
            description: "達成するとバッジがもらえます。コンプリートを目指そう！"
        ),
        OnboardingPage(
            image: "figure.run",
            title: "トレーニング＆日記",
            description: "運動記録と日記で、自分自身を管理しよう"
        )
    ]
    
    var body: some View {
        ZStack {
            AdaptiveGradientBackground()
            
            VStack(spacing: 30) {
                Spacer()
                
                // Page content
                VStack(spacing: 30) {
                    Image(systemName: pages[currentPage].image)
                        .font(.system(size: 120))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.turquoise, .orange],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .floating(delay: 0)
                    
                    Text(pages[currentPage].title)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center)
                    
                    Text(pages[currentPage].description)
                        .font(.system(size: 18))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .padding()
                .background(
                    GlassCard {
                        EmptyView()
                    }
                )
                .padding(.horizontal, 20)
                
                Spacer()
                
                // Page indicators
                HStack(spacing: 12) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Capsule()
                            .fill(currentPage == index ? Color.turquoise : Color.gray.opacity(0.3))
                            .frame(width: currentPage == index ? 30 : 10, height: 10)
                            .animation(.spring(), value: currentPage)
                    }
                }
                
                // Buttons
                HStack(spacing: 20) {
                    if currentPage > 0 {
                        Button(action: { currentPage -= 1 }) {
                            Image(systemName: "arrow.left.circle.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Button(action: {
                        if currentPage < pages.count - 1 {
                            currentPage += 1
                        } else {
                            hasSeenOnboarding = true
                        }
                    }) {
                        Text(currentPage == pages.count - 1 ? "始める！" : "次へ")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 200, height: 56)
                            .background(
                                LinearGradient(
                                    colors: [.turquoise, .orange],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(28)
                            .shadow(color: .turquoise.opacity(0.4), radius: 10, x: 0, y: 5)
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .ignoresSafeArea()
    }
}

struct OnboardingPage {
    let image: String
    let title: String
    let description: String
}

// MARK: - Profile View
struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @StateObject private var wifiSync = WiFiSyncService.shared
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var selectedBadgeType: BadgeType? = nil
    @State private var showDocumentPicker = false
    @State private var showShareSheet = false
    @State private var showImportAlert = false
    @State private var showWiFiAlert = false
    @State private var wifiAlertMessage = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header with gradient
                    ProfileHeaderView(
                        stats: viewModel.userStats,
                        userProfile: viewModel.userProfile,
                        emojiCategories: viewModel.emojiCategories,
                        onNameChange: { name in viewModel.updateProfileName(name) },
                        onEmojiChange: { emoji in viewModel.updateProfileEmoji(emoji) },
                        onTaglineChange: { text in viewModel.updateProfileTagline(text) }
                    )
                    
                    // Stats grid
                    StatsGridView(stats: viewModel.userStats)
                        .padding(.horizontal)
                    
                    // Motivational quote
                    QuoteCardView()
                        .padding(.horizontal)
                    
                    // Badges section
                    BadgesSectionView(badges: viewModel.badges, onBadgeTap: { type in
                        selectedBadgeType = type
                    })
                    .padding(.horizontal)
                    
                    // Achievements
                    AchievementsSectionView(achievements: viewModel.achievements)
                        .padding(.horizontal)
                    
                    // Data Sync section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("データ同期")
                            .font(.title2.bold())
                            .padding(.horizontal)
                        
                        HStack(spacing: 12) {
                            Button {
                                viewModel.exportData()
                                showShareSheet = true
                            } label: {
                                HStack {
                                    Image(systemName: "square.and.arrow.up")
                                    Text("エクスポート")
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.turquoise.opacity(0.15))
                                .foregroundColor(.turquoise)
                                .cornerRadius(12)
                            }
                            
                            Button {
                                showDocumentPicker = true
                            } label: {
                                HStack {
                                    Image(systemName: "square.and.arrow.down")
                                    Text("インポート")
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.orange.opacity(0.15))
                                .foregroundColor(.orange)
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                        
                        if let error = viewModel.importError {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                                .padding(.horizontal)
                        }
                        
                        Text("Web版と同じJSON形式でデータをやり取りできます")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                    }
                    
                    // WiFi Sync section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("WiFi自動同期")
                            .font(.title2.bold())
                            .padding(.horizontal)
                        
                        HStack(spacing: 8) {
                            Image(systemName: "wifi")
                                .foregroundColor(.green)
                            TextField("サーバーURL", text: $wifiSync.serverURL)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .keyboardType(.URL)
                                .autocapitalization(.none)
                        }
                        .padding(.horizontal)
                        
                        HStack(spacing: 12) {
                            Button {
                                Task {
                                    await wifiSync.pull(context: modelContext)
                                    if let err = wifiSync.lastError {
                                        wifiAlertMessage = err
                                        showWiFiAlert = true
                                    } else {
                                        wifiAlertMessage = "WiFi同期: ダウンロード完了"
                                        showWiFiAlert = true
                                        viewModel.loadAll()
                                    }
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "arrow.down.circle")
                                    Text("受信")
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.green.opacity(0.15))
                                .foregroundColor(.green)
                                .cornerRadius(12)
                            }
                            
                            Button {
                                Task {
                                    await wifiSync.push(context: modelContext)
                                    if let err = wifiSync.lastError {
                                        wifiAlertMessage = err
                                        showWiFiAlert = true
                                    } else {
                                        wifiAlertMessage = "WiFi同期: アップロード完了"
                                        showWiFiAlert = true
                                    }
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "arrow.up.circle")
                                    Text("送信")
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.blue.opacity(0.15))
                                .foregroundColor(.blue)
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                        
                        if wifiSync.isSyncing {
                            ProgressView()
                                .padding(.horizontal)
                        }
                        
                        Text("MacのIPアドレスを確認して http://IP:8766 を入力")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 40)
                }
                .padding(.vertical)
            }
            .background(Color(.systemBackground).ignoresSafeArea())
            .navigationTitle("プロフィール")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                }
            }
            .onAppear { viewModel.setup(context: modelContext) }
            .sheet(item: $selectedBadgeType) { type in
                BadgeDetailView(badgeType: type)
            }
            .sheet(isPresented: $showDocumentPicker) {
                DocumentPicker { url in
                    viewModel.importData(from: url)
                    showImportAlert = true
                }
            }
            .sheet(isPresented: $showShareSheet) {
                if let url = viewModel.exportURL {
                    ActivityView(activityItems: [url])
                }
            }
            .alert("インポート完了", isPresented: $showImportAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.importError ?? "データを復元しました")
            }
            .alert("WiFi同期", isPresented: $showWiFiAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(wifiAlertMessage)
            }
        }
    }
}

struct ProfileHeaderView: View {
    let stats: UserStats
    let userProfile: UserProfile
    let emojiCategories: [(title: String, emojis: [String])]
    let onNameChange: (String) -> Void
    let onEmojiChange: (String) -> Void
    let onTaglineChange: (String) -> Void

    @State private var isEditingName = false
    @State private var editedName = ""
    @State private var isEditingTagline = false
    @State private var editedTagline = ""
    @State private var showEmojiPicker = false

    private var displayTagline: String {
        (userProfile.tagline ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var memberSinceText: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateStyle = .medium
        return f.string(from: userProfile.createdAt)
    }

    var body: some View {
        VStack(spacing: 12) {
                // Avatar with tap to change
                Button {
                    showEmojiPicker = true
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 90, height: 90)

                        Text(userProfile.emojiAvatar)
                            .font(.system(size: 50))
                            .accessibilityLabel("プロフィールアイコン \(userProfile.emojiAvatar)")

                        // Edit indicator
                        Circle()
                            .fill(Color.white)
                            .frame(width: 28, height: 28)
                            .overlay(
                                Image(systemName: "face.smiling")
                                    .font(.system(size: 12))
                                    .foregroundColor(.turquoise)
                            )
                            .offset(x: 30, y: 30)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityHint("タップして絵文字アイコンを変更")
                
                // Name with tap to edit
                if isEditingName {
                    HStack {
                        TextField("名前", text: $editedName)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .frame(width: 200)
                        
                        Button {
                            onNameChange(editedName)
                            isEditingName = false
                        } label: {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.white)
                        }
                    }
                } else {
                    Button {
                        editedName = userProfile.name
                        isEditingName = true
                    } label: {
                        HStack(spacing: 4) {
                            Text(userProfile.name)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                            Image(systemName: "pencil")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    .buttonStyle(.plain)
                }

                // ひとこと（短い自己紹介）
                if isEditingTagline {
                    HStack(alignment: .top, spacing: 8) {
                        TextField("ひとこと（任意・60文字まで）", text: $editedTagline, axis: .vertical)
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                            .lineLimit(2...3)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 260)

                        Button {
                            onTaglineChange(editedTagline)
                            isEditingTagline = false
                        } label: {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal, 12)
                } else {
                    Button {
                        editedTagline = displayTagline
                        isEditingTagline = true
                    } label: {
                        HStack(spacing: 6) {
                            if displayTagline.isEmpty {
                                Text("ひとことを追加（任意）")
                                    .font(.system(size: 13))
                                    .foregroundColor(.white.opacity(0.85))
                            } else {
                                Text(displayTagline)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                            }
                            Image(systemName: "pencil")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.65))
                        }
                        .frame(maxWidth: 280)
                    }
                    .buttonStyle(.plain)
                }

                Text("利用開始 \(memberSinceText)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.white.opacity(0.72))

                // Level indicator
                HStack(spacing: 8) {
                    Text("レベル \(stats.totalPoints / 100 + 1)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("•")
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text("\(stats.totalPoints) XP")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.8))
                }
                
                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.3))
                            .frame(height: 8)
                        
                        Capsule()
                            .fill(Color.white)
                            .frame(width: geo.size.width * CGFloat(stats.totalPoints % 100) / 100, height: 8)
                    }
                }
                .frame(width: 200, height: 8)
        }
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.turquoise,
                            Color.orange.opacity(0.8)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .padding(.horizontal)
        .shadow(color: .turquoise.opacity(0.3), radius: 20, x: 0, y: 10)
        .sheet(isPresented: $showEmojiPicker) {
            EmojiPickerSheet(
                selectedEmoji: userProfile.emojiAvatar,
                categories: emojiCategories,
                onSelect: { emoji in
                    onEmojiChange(emoji)
                    showEmojiPicker = false
                }
            )
        }
    }
}

struct StatsGridView: View {
    let stats: UserStats
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            StatCard(
                value: stats.totalHabitsCompleted,
                label: "達成習慣",
                icon: "checkmark.circle.fill",
                color: .progressGreen
            )
            
            StatCard(
                value: stats.currentStreak,
                label: "連続日数",
                icon: "flame.fill",
                color: .orange
            )
            
            StatCard(
                value: stats.longestStreak,
                label: "最高記録",
                icon: "trophy.fill",
                color: .yellow
            )
            
            StatCard(
                value: stats.perfectWeeks,
                label: "パーフェクト週",
                icon: "star.fill",
                color: .purple
            )
        }
    }
}

struct StatCard: View {
    let value: Int
    let label: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(color)
            
            AnimatedNumber(value: value, suffix: "")
                .foregroundColor(.primary)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: Color.black.opacity(0.1).opacity(0.2), radius: 10, x: 0, y: 5)
        )
    }
}

struct QuoteCardView: View {
    @State private var quote = MotivationalData.randomQuote()
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "quote.opening")
                    .font(.title2)
                    .foregroundColor(.turquoise)
                
                Spacer()
                
                Button(action: {
                    withAnimation {
                        quote = MotivationalData.randomQuote()
                    }
                }) {
                    Image(systemName: "arrow.clockwise.circle.fill")
                        .font(.title3)
                        .foregroundColor(.turquoise)
                }
            }
            
            Text(quote.text)
                .font(.system(size: 16, weight: .medium))
                .multilineTextAlignment(.center)
                .foregroundColor(.primary)
            
            Text("— \(quote.author)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.1).opacity(0.2), radius: 10, x: 0, y: 5)
    }
}

struct BadgesSectionView: View {
    let badges: [Badge]
    let onBadgeTap: (BadgeType) -> Void
    
    var unlockedBadges: [Badge] {
        badges.filter { $0.isUnlocked }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("バッジ")
                    .font(.title2.bold())
                
                Spacer()
                
                Text("\(unlockedBadges.count)/\(BadgeType.allCases.count)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(badges) { badge in
                        BadgeView(badge: badge)
                            .onTapGesture {
                                onBadgeTap(badge.type)
                            }
                    }
                }
                .padding(.horizontal, 4)
            }
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.1).opacity(0.2), radius: 10, x: 0, y: 5)
    }
}

struct BadgeView: View {
    let badge: Badge
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                if badge.isUnlocked {
                    // Gradient background for unlocked
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: badge.type.gradientColors.map { Color(hex: $0) }),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 70, height: 70)
                        .shadow(color: Color(hex: badge.type.gradientColors[0]).opacity(0.4), radius: 8, x: 0, y: 4)
                } else {
                    // Gray for locked
                    Circle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 70, height: 70)
                }
                
                Text(badge.type.emoji)
                    .font(.system(size: 32))
                    .grayscale(badge.isUnlocked ? 0 : 1)
                    .opacity(badge.isUnlocked ? 1 : 0.5)
            }
            
            Text(badge.type.title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(badge.isUnlocked ? .primary : .secondary)
        }
        .frame(width: 80)
    }
}

struct BadgeDetailView: View {
    let badgeType: BadgeType
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: badgeType.gradientColors.map { Color(hex: $0) }),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 150, height: 150)
                        .shadow(color: Color(hex: badgeType.gradientColors[0]).opacity(0.5), radius: 20, x: 0, y: 10)
                    
                    Text(badgeType.emoji)
                        .font(.system(size: 80))
                }
                .padding(.top, 40)
                
                Text(badgeType.title)
                    .font(.system(size: 28, weight: .bold))
                
                Text(badgeType.description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                Spacer()
            }
            .navigationTitle("バッジ詳細")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct AchievementsSectionView: View {
    let achievements: [Achievement]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("最近の達成")
                .font(.title2.bold())
            
            if achievements.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.gray.opacity(0.3))
                        Text("まだ達成がありません")
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding(.vertical, 40)
            } else {
                ForEach(achievements.prefix(3)) { achievement in
                    AchievementRow(achievement: achievement)
                }
            }
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.1).opacity(0.2), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Emoji Picker Sheet
struct EmojiPickerSheet: View {
    let selectedEmoji: String
    let categories: [(title: String, emojis: [String])]
    let onSelect: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    private let columns = [GridItem(.adaptive(minimum: 56), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 22) {
                    ForEach(Array(categories.enumerated()), id: \.offset) { _, section in
                        VStack(alignment: .leading, spacing: 10) {
                            Text(section.title)
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 4)

                            LazyVGrid(columns: columns, spacing: 12) {
                                ForEach(section.emojis, id: \.self) { emoji in
                                    Button {
                                        onSelect(emoji)
                                    } label: {
                                        Text(emoji)
                                            .font(.system(size: 36))
                                            .frame(width: 58, height: 58)
                                            .background(
                                                Circle()
                                                    .fill(selectedEmoji == emoji ? Color.blue.opacity(0.18) : Color(.secondarySystemGroupedBackground))
                                            )
                                            .overlay(
                                                Circle()
                                                    .stroke(selectedEmoji == emoji ? Color.blue : Color.clear, lineWidth: 2)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("絵文字アイコン")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Dark Mode Toggle

struct AchievementRow: View {
    let achievement: Achievement
    
    var body: some View {
        HStack(spacing: 16) {
            Text(achievement.emoji)
                .font(.system(size: 32))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.system(size: 16, weight: .semibold))
                
                Text(achievement.detailDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text("+\(achievement.points) XP")
                .font(.caption.bold())
                .foregroundColor(.turquoise)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.turquoise.opacity(0.1))
                .cornerRadius(8)
        }
        .padding(.vertical, 8)
    }
}
