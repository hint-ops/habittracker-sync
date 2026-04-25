import Foundation
import SwiftUI
import SwiftData

@MainActor
class ProfileViewModel: ObservableObject {
    @Published var userStats: UserStats = UserStats()
    @Published var badges: [Badge] = []
    @Published var achievements: [Achievement] = []
    @Published var loginBonuses: [DailyLoginBonus] = []
    @Published var missions: [DailyMission] = []
    @Published var challenges: [WeeklyChallenge] = []
    @Published var heatmapData: [HeatmapData] = []
    @Published var showLoginBonusSheet = false
    @Published var todayBonus: DailyLoginBonus?
    @Published var userProfile: UserProfile = UserProfile()
    @Published var exportURL: URL?
    @Published var importError: String?
    
    var modelContext: ModelContext?
    
    /// 絵文字アイコン選択（カテゴリ別）
    let emojiCategories: [(title: String, emojis: [String])] = [
        ("元気・目標", ["🌟", "⭐", "✨", "🔥", "💪", "🚀", "⚡", "🎯", "🏆", "🥇", "📈", "💎"]),
        ("笑顔", ["😀", "😊", "🤩", "😎", "🥳", "😌", "🤗", "🙌", "👋", "🫶"]),
        ("自然", ["🌈", "🌸", "🌺", "🍀", "🌿", "☀️", "🌙", "⛅️", "🌊", "🔮"]),
        ("趣味", ["🎨", "🎸", "🎮", "📚", "💻", "🎬", "🎧", "📷", "✏️", "🧩"]),
        ("体・健康", ["🏃", "🧘", "🍎", "🥗", "💧", "😴", "🚴", "⛹️", "🤸", "🧠"]),
        ("動物", ["🐶", "🐱", "🦊", "🐻", "🐼", "🦁", "🐸", "🐰", "🦉", "🐙"])
    ]

    var availableEmojis: [String] {
        var seen = Set<String>()
        var out: [String] = []
        for (_, list) in emojiCategories {
            for e in list where seen.insert(e).inserted {
                out.append(e)
            }
        }
        return out
    }
    
    func setup(context: ModelContext) {
        guard modelContext == nil else { return }
        modelContext = context
        loadAll()
    }
    
    func loadAll() {
        guard let modelContext else { return }
        
        if let stats = try? modelContext.fetch(FetchDescriptor<UserStats>()).first {
            userStats = stats
        } else {
            let newStats = UserStats()
            modelContext.insert(newStats)
            userStats = newStats
        }
        badges = (try? modelContext.fetch(FetchDescriptor<Badge>())) ?? []
        achievements = (try? modelContext.fetch(FetchDescriptor<Achievement>(sortBy: [SortDescriptor(\.unlockedAt, order: .reverse)]))) ?? []
        loginBonuses = (try? modelContext.fetch(FetchDescriptor<DailyLoginBonus>())) ?? []
        missions = (try? modelContext.fetch(FetchDescriptor<DailyMission>())) ?? []
        challenges = (try? modelContext.fetch(FetchDescriptor<WeeklyChallenge>())) ?? []
        heatmapData = (try? modelContext.fetch(FetchDescriptor<HeatmapData>())) ?? []
        
        // Initialize badges if empty
        if badges.isEmpty {
            let newBadges = BadgeType.allCases.map { Badge(typeRawValue: $0.rawValue) }
            newBadges.forEach { modelContext.insert($0) }
            badges = newBadges
        }
        
        // Load or create user profile
        if let profile = try? modelContext.fetch(FetchDescriptor<UserProfile>()).first {
            userProfile = profile
        } else {
            let newProfile = UserProfile()
            modelContext.insert(newProfile)
            userProfile = newProfile
        }
        
        // Initialize challenges if empty
        if challenges.isEmpty {
            generateWeeklyChallenges()
        }
        
        // Check for daily login bonus
        checkDailyLoginBonus()
        
        try? modelContext.save()
    }
    
    func checkDailyLoginBonus() {
        // Find first unclaimed bonus
        if let bonus = loginBonuses.first(where: { !$0.isClaimed }) {
            todayBonus = bonus
            showLoginBonusSheet = true
        }
    }
    
    func claimLoginBonus() {
        guard let bonus = todayBonus,
              let index = loginBonuses.firstIndex(where: { $0.id == bonus.id }) else { return }
        
        loginBonuses[index].isClaimed = true
        loginBonuses[index].claimDate = Date()
        userStats.totalPoints += bonus.reward
        
        // Add achievement
        let achievement = Achievement(
            id: UUID(),
            title: "デイリーボーナス \(bonus.day)日目",
            detailDescription: "\(bonus.reward) XP獲得",
            emoji: "🎁",
            unlockedAt: Date(),
            points: bonus.reward
        )
        modelContext?.insert(achievement)
        achievements.insert(achievement, at: 0)
        
        saveLoginBonuses()
        saveStats()
        saveAchievements()
        
        showLoginBonusSheet = false
        todayBonus = nil
    }
    
    func generateWeeklyChallenges() {
        let calendar = Calendar.current
        let endOfWeek = calendar.date(byAdding: .day, value: 7, to: Date())!
        
        let newChallenges = [
            WeeklyChallenge(
                id: UUID(),
                title: "週間チャレンジ",
                detailDescription: "今週中に20個の習慣を達成する",
                typeRawValue: ChallengeType.totalHabits.rawValue,
                target: 20,
                current: 0,
                reward: 100,
                isCompleted: false,
                endDate: endOfWeek,
                emoji: "🏆"
            ),
            WeeklyChallenge(
                id: UUID(),
                title: "パーフェクトウィーク",
                detailDescription: "7日連続で全ての習慣を達成する",
                typeRawValue: ChallengeType.perfectDays.rawValue,
                target: 7,
                current: 0,
                reward: 150,
                isCompleted: false,
                endDate: endOfWeek,
                emoji: "💎"
            ),
            WeeklyChallenge(
                id: UUID(),
                title: "バランス習慣",
                detailDescription: "5種類以上の異なる習慣を達成する",
                typeRawValue: ChallengeType.varietyHabits.rawValue,
                target: 5,
                current: 0,
                reward: 75,
                isCompleted: false,
                endDate: endOfWeek,
                emoji: "🌈"
            )
        ]
        newChallenges.forEach { modelContext?.insert($0) }
        challenges = newChallenges
        saveChallenges()
    }
    
    func updateMissionProgress(type: MissionType, increment: Int = 1) {
        guard let index = missions.firstIndex(where: { $0.type == type && !$0.isCompleted }) else { return }
        
        missions[index].current += increment
        
        if missions[index].current >= missions[index].target {
            completeMission(at: index)
        }
        
        saveMissions()
    }
    
    func completeMission(at index: Int) {
        guard !missions[index].isCompleted else { return }
        
        missions[index].isCompleted = true
        missions[index].completedAt = Date()
        userStats.totalPoints += missions[index].reward
        
        let achievement = Achievement(
            id: UUID(),
            title: missions[index].title,
            detailDescription: "ミッション達成: +\(missions[index].reward) XP",
            emoji: missions[index].emoji,
            unlockedAt: Date(),
            points: missions[index].reward
        )
        modelContext?.insert(achievement)
        achievements.insert(achievement, at: 0)
        
        saveMissions()
        saveStats()
        saveAchievements()
    }
    
    func updateChallengeProgress(type: ChallengeType, increment: Int = 1) {
        guard let index = challenges.firstIndex(where: { $0.type == type && !$0.isCompleted }) else { return }
        
        challenges[index].current += increment
        
        if challenges[index].current >= challenges[index].target {
            completeChallenge(at: index)
        }
        
        saveChallenges()
    }
    
    func completeChallenge(at index: Int) {
        guard !challenges[index].isCompleted else { return }
        
        challenges[index].isCompleted = true
        userStats.totalPoints += challenges[index].reward
        
        let achievement = Achievement(
            id: UUID(),
            title: challenges[index].title,
            detailDescription: "チャレンジ達成: +\(challenges[index].reward) XP",
            emoji: challenges[index].emoji,
            unlockedAt: Date(),
            points: challenges[index].reward
        )
        modelContext?.insert(achievement)
        achievements.insert(achievement, at: 0)
        
        saveChallenges()
        saveStats()
        saveAchievements()
    }
    
    func updateHeatmap(date: Date, completedHabits: Int, totalHabits: Int) {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        
        let intensity: Int
        if completedHabits == 0 {
            intensity = 0
        } else if completedHabits < totalHabits / 2 {
            intensity = 1
        } else if completedHabits < totalHabits {
            intensity = 2
        } else if completedHabits == totalHabits && totalHabits > 0 {
            intensity = 4
        } else {
            intensity = 3
        }
        
        if let index = heatmapData.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: dayStart) }) {
            heatmapData[index].completedHabits = completedHabits
            heatmapData[index].totalHabits = totalHabits
            heatmapData[index].intensity = intensity
        } else {
            let newData = HeatmapData(
                id: UUID(),
                date: dayStart,
                intensity: intensity,
                completedHabits: completedHabits,
                totalHabits: totalHabits
            )
            modelContext?.insert(newData)
            heatmapData.append(newData)
        }
        
        saveHeatmapData()
    }
    
    // MARK: - Save Methods
    private func saveContext() {
        try? modelContext?.save()
    }
    
    func saveStats() { saveContext() }
    func saveBadges() { saveContext() }
    func saveAchievements() { saveContext() }
    func saveLoginBonuses() { saveContext() }
    func saveMissions() { saveContext() }
    func saveChallenges() { saveContext() }
    func saveHeatmapData() { saveContext() }
    
    // MARK: - Badge Methods
    func checkAndUnlockBadges(habits: [Habit]) {
        // Check streak badges
        let maxStreak = habits.map { $0.streak }.max() ?? 0
        
        if maxStreak >= 7 {
            unlockBadge(.streak7)
        }
        if maxStreak >= 30 {
            unlockBadge(.streak30)
        }
        if maxStreak >= 100 {
            unlockBadge(.streak100)
        }
        
        // Check first step
        if userStats.totalHabitsCompleted >= 1 {
            unlockBadge(.firstStep)
        }
        
        // Check habit master (10 habits completed)
        if userStats.totalHabitsCompleted >= 10 {
            unlockBadge(.habitMaster)
        }
        
        saveBadges()
    }
    
    private func unlockBadge(_ type: BadgeType) {
        if let index = badges.firstIndex(where: { $0.type == type && !$0.isUnlocked }) {
            badges[index].unlockedAt = Date()
            badges[index].progress = 1.0
            
            // Add achievement notification
            let achievement = Achievement(
                id: UUID(),
                title: type.title,
                detailDescription: type.description,
                emoji: type.emoji,
                unlockedAt: Date(),
                points: 50
            )
            modelContext?.insert(achievement)
            achievements.insert(achievement, at: 0)
            
            // Add XP
            userStats.totalPoints += 50
            saveAchievements()
            saveStats()
        }
    }
    
    func addXP(_ points: Int) {
        userStats.totalPoints += points
        saveStats()
    }
    
    func updateProfileName(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        userProfile.name = trimmed.isEmpty ? "ユーザー" : trimmed
        touchProfile()
    }

    func updateProfileEmoji(_ emoji: String) {
        let trimmed = emoji.trimmingCharacters(in: .whitespacesAndNewlines)
        userProfile.emojiAvatar = trimmed.isEmpty ? "🌟" : String(trimmed.prefix(8))
        touchProfile()
    }

    func updateProfileTagline(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            userProfile.tagline = nil
        } else {
            userProfile.tagline = String(trimmed.prefix(60))
        }
        touchProfile()
    }

    private func touchProfile() {
        userProfile.updatedAt = Date()
        saveProfile()
    }

    func saveProfile() {
        saveContext()
    }
    
    // MARK: - Server Sync (WiFi / Remote)
    func uploadToServer(url: String, userId: String) async {
        guard let modelContext else {
            importError = "モデルコンテキストが見つかりません"
            return
        }
        do {
            try await SyncService.shared.uploadPayload(to: url, userId: userId, modelContext: modelContext)
            importError = nil
        } catch {
            importError = "サーバーへの送信に失敗しました: \(error.localizedDescription)"
        }
    }

    func downloadFromServer(url: String, userId: String) async {
        guard let modelContext else {
            importError = "モデルコンテキストが見つかりません"
            return
        }
        guard let endpoint = URL(string: "\(url)/sync/\(userId)") else {
            importError = "無効なURLです"
            return
        }
        do {
            let (data, response) = try await URLSession.shared.data(from: endpoint)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                importError = "サーバーからの応答が不正です"
                return
            }
            let tempFile = FileManager.default.temporaryDirectory.appendingPathComponent("sync_download.json")
            try data.write(to: tempFile)
            try SyncService.shared.importFromURL(tempFile, modelContext: modelContext)
            loadAll()
            importError = nil
        } catch {
            importError = "サーバーからの取得に失敗しました: \(error.localizedDescription)"
        }
    }

    // MARK: - Data Sync (Export / Import)
    func exportData() {
        guard let modelContext else { return }
        do {
            let url = try SyncService.shared.exportToURL(modelContext: modelContext)
            exportURL = url
        } catch {
            importError = "エクスポートに失敗しました"
        }
    }
    
    func importData(from url: URL) {
        guard let modelContext else { return }
        do {
            try SyncService.shared.importFromURL(url, modelContext: modelContext)
            loadAll()
            importError = nil
        } catch {
            importError = "インポートに失敗しました: \(error.localizedDescription)"
        }
    }
}
