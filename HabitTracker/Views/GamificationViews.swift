import SwiftUI

// MARK: - Daily Login Bonus View
struct DailyLoginBonusView: View {
    @ObservedObject var viewModel: ProfileViewModel
    
    private var bonuses: [DailyLoginBonus] { viewModel.loginBonuses }
    private var todayBonus: DailyLoginBonus? { viewModel.todayBonus }
    
    var body: some View {
        NavigationView {
            ZStack {
                AdaptiveGradientBackground().opacity(0.1)
                
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("🎁 デイリーボーナス")
                            .font(.system(size: 28, weight: .bold))
                        
                        Text("毎日ログインして報酬をゲット！")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    
                    // Weekly streak
                    HStack(spacing: 8) {
                        ForEach(bonuses) { bonus in
                            BonusDayCell(bonus: bonus)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Today's bonus
                    if let todayBonus = todayBonus {
                        GlassCard {
                            VStack(spacing: 16) {
                                Text("今日のボーナス")
                                    .font(.headline)
                                
                                Text("Day \(todayBonus.day)")
                                    .font(.system(size: 48, weight: .bold, design: .rounded))
                                    .foregroundColor(.turquoise)
                                
                                HStack(spacing: 8) {
                                    Image(systemName: "star.fill")
                                        .foregroundColor(.yellow)
                                    Text("\(todayBonus.reward) XP")
                                        .font(.title2)
                                        .fontWeight(.semibold)
                                }
                                
                                Button(action: {
                                    viewModel.claimLoginBonus()
                                    SuccessHaptics.shared.playSuccess()
                                }) {
                                    HStack {
                                        Image(systemName: "gift.fill")
                                        Text("受け取る")
                                    }
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(
                                        LinearGradient(
                                            colors: [.turquoise, .orange],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(16)
                                    .shadow(color: .turquoise.opacity(0.4), radius: 12, x: 0, y: 6)
                                }
                            }
                            .padding()
                        }
                        .padding(.horizontal)
                    } else {
                        GlassCard {
                            VStack(spacing: 12) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.progressGreen)
                                
                                Text("今日のボーナスは受け取り済み！")
                                    .font(.headline)
                                
                                Text("明日もログインして報酬をゲットしよう")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                        }
                        .padding(.horizontal)
                    }
                    
                    Spacer()
                }
            }
            .navigationTitle("デイリーボーナス")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct BonusDayCell: View {
    let bonus: DailyLoginBonus
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(bonus.isClaimed ? Color.green.opacity(0.2) : Color.gray.opacity(0.1))
                    .frame(width: 44, height: 44)
                
                if bonus.isClaimed {
                    Image(systemName: "checkmark")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.progressGreen)
                } else {
                    Text("\(bonus.day)")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                }
            }
            
            Text("\(bonus.reward)")
                .font(.caption)
                .foregroundColor(bonus.isClaimed ? .progressGreen : .secondary)
        }
        .frame(width: 44)
    }
}

// MARK: - Missions View
struct MissionsView: View {
    @ObservedObject var viewModel: ProfileViewModel
    
    private var missions: [DailyMission] { viewModel.missions }
    
    var body: some View {
        NavigationView {
            ZStack {
                AdaptiveGradientBackground().opacity(0.1)
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header stats
                        HStack(spacing: 12) {
                            MissionStatCard(
                                value: "\(missions.filter { $0.isCompleted }.count)",
                                label: "完了",
                                color: .progressGreen
                            )
                            MissionStatCard(
                                value: "\(missions.filter { !$0.isCompleted }.count)",
                                label: "進行中",
                                color: .orange
                            )
                            MissionStatCard(
                                value: "\(missions.filter { $0.isCompleted }.reduce(0) { $0 + $1.reward })",
                                label: "獲得XP",
                                color: .turquoise
                            )
                        }
                        .padding(.horizontal)
                        
                        // Missions list
                        LazyVStack(spacing: 12) {
                            ForEach(missions) { mission in
                                MissionRow(mission: mission)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                    }
                    .padding(.vertical, 20)
                }
            }
            .navigationTitle("デイリーミッション")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct MissionStatCard: View {
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(color)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: color.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

struct MissionRow: View {
    let mission: DailyMission
    
    var body: some View {
        HStack(spacing: 16) {
            // Emoji
            Text(mission.emoji)
                .font(.system(size: 40))
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(mission.title)
                        .font(.system(size: 17, weight: .semibold))
                    
                    if mission.isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.progressGreen)
                    }
                }
                
                Text(mission.detailDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 6)
                        
                        Capsule()
                            .fill(mission.isCompleted ? Color.progressGreen : Color.turquoise)
                            .frame(width: geo.size.width * CGFloat(mission.progress), height: 6)
                    }
                }
                .frame(height: 6)
                
                Text("\(mission.current)/\(mission.target)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Reward badge
            Text("+\(mission.reward)")
                .font(.caption.bold())
                .foregroundColor(mission.isCompleted ? .progressGreen : .turquoise)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    (mission.isCompleted ? Color.progressGreen : Color.turquoise)
                        .opacity(0.1)
                )
                .cornerRadius(8)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
        .opacity(mission.isCompleted ? 0.7 : 1.0)
    }
}

// MARK: - Heatmap View
struct HeatmapView: View {
    @ObservedObject var viewModel: ProfileViewModel
    
    private var heatmapData: [HeatmapData] { viewModel.heatmapData }
    
    var body: some View {
        NavigationView {
            ZStack {
                AdaptiveGradientBackground().opacity(0.1)
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 8) {
                            Text("活動ヒートマップ")
                                .font(.system(size: 28, weight: .bold))
                            
                            Text("過去4週間の活動記録")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 20)
                        
                        // Legend
                        HStack(spacing: 16) {
                            ForEach(0..<5) { level in
                                HStack(spacing: 4) {
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(heatmapColor(for: level))
                                        .frame(width: 16, height: 16)
                                    
                                    Text(legendLabel(for: level))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        
                        // Heatmap grid
                        GlassCard {
                            VStack(spacing: 12) {
                                // Weekday labels
                                HStack(spacing: 4) {
                                    ForEach(["日", "月", "火", "水", "木", "金", "土"], id: \.self) { day in
                                        Text(day)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                            .frame(width: 36)
                                    }
                                }
                                
                                // Calendar grid (4 weeks)
                                ForEach(0..<4, id: \.self) { weekOffset in
                                    HStack(spacing: 4) {
                                        ForEach(0..<7, id: \.self) { dayOffset in
                                            let date = dateForCell(weekOffset: 3 - weekOffset, dayOffset: dayOffset)
                                            HeatmapCell(data: heatmapDataFor(date: date))
                                        }
                                    }
                                }
                            }
                            .padding()
                        }
                        .padding(.horizontal)
                        
                        // Stats
                        HStack(spacing: 12) {
                            HeatmapStatCard(
                                title: "総活動日数",
                                value: "\(heatmapData.filter { $0.intensity > 0 }.count)"
                            )
                            HeatmapStatCard(
                                title: "パーフェクトデイ",
                                value: "\(heatmapData.filter { $0.intensity == 4 }.count)"
                            )
                        }
                        .padding(.horizontal)
                        
                        Spacer(minLength: 40)
                    }
                }
            }
            .navigationTitle("活動記録")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private func dateForCell(weekOffset: Int, dayOffset: Int) -> Date {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let daysToSubtract = (weekOffset * 7) + (6 - dayOffset)
        return calendar.date(byAdding: .day, value: -daysToSubtract, to: today)!
    }
    
    private func heatmapDataFor(date: Date) -> HeatmapData {
        let calendar = Calendar.current
        let data = heatmapData
        return data.first(where: { calendar.isDate($0.date, inSameDayAs: date) })
            ?? HeatmapData(id: UUID(), date: date, intensity: 0, completedHabits: 0, totalHabits: 0)
    }
    
    private func heatmapColor(for intensity: Int) -> Color {
        switch intensity {
        case 0: return Color(hex: "E0E0E0")
        case 1: return Color(hex: "9BE9A8")
        case 2: return Color(hex: "40C463")
        case 3: return Color(hex: "30A14E")
        case 4: return Color(hex: "216E39")
        default: return Color(hex: "E0E0E0")
        }
    }
    
    private func legendLabel(for level: Int) -> String {
        switch level {
        case 0: return "なし"
        case 1: return "少"
        case 2: return "中"
        case 3: return "多"
        case 4: return "MAX"
        default: return ""
        }
    }
}

struct HeatmapCell: View {
    let data: HeatmapData
    
    var body: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(heatmapColor)
            .frame(width: 36, height: 36)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.white.opacity(0.5), lineWidth: 1)
            )
    }
    
    private var heatmapColor: Color {
        switch data.intensity {
        case 0: return Color(hex: "E0E0E0")
        case 1: return Color(hex: "9BE9A8")
        case 2: return Color(hex: "40C463")
        case 3: return Color(hex: "30A14E")
        case 4: return Color(hex: "216E39")
        default: return Color(hex: "E0E0E0")
        }
    }
}

struct HeatmapStatCard: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.turquoise)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Challenges View
struct ChallengesView: View {
    @ObservedObject var viewModel: ProfileViewModel
    
    private var challenges: [WeeklyChallenge] { viewModel.challenges }
    
    var body: some View {
        NavigationView {
            ZStack {
                AdaptiveGradientBackground().opacity(0.1)
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        VStack(spacing: 8) {
                            Text("🏆 ウィークリーチャレンジ")
                                .font(.system(size: 28, weight: .bold))
                            
                            Text("今週の目標に挑戦しよう！")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 20)
                        
                        // Challenges list
                        LazyVStack(spacing: 16) {
                            ForEach(challenges) { challenge in
                                ChallengeCard(challenge: challenge)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("チャレンジ")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct ChallengeCard: View {
    let challenge: WeeklyChallenge
    
    var body: some View {
        GlassCard {
            VStack(spacing: 16) {
                HStack {
                    Text(challenge.emoji)
                        .font(.system(size: 48))
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(challenge.title)
                            .font(.system(size: 20, weight: .bold))
                        
                        Text(challenge.detailDescription)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    if challenge.isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.progressGreen)
                    }
                }
                
                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 12)
                        
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.turquoise, .orange],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * CGFloat(challenge.progress), height: 12)
                    }
                }
                .frame(height: 12)
                
                HStack {
                    Text("\(challenge.current)/\(challenge.target)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("残り \(challenge.daysRemaining)日")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("+\(challenge.reward) XP")
                        .font(.caption.bold())
                        .foregroundColor(challenge.isCompleted ? .progressGreen : .orange)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            (challenge.isCompleted ? Color.progressGreen : Color.orange)
                                .opacity(0.1)
                        )
                        .cornerRadius(8)
                }
            }
            .padding()
        }
    }
}
