import SwiftUI

struct UnifiedActivityTimelineView: View {
    let events: [UnifiedActivityEvent]
    let onEventTap: (UnifiedActivityEvent) -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Image(systemName: "timeline.selection")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(LinearGradient(colors: [.turquoise, .orange], startPoint: .leading, endPoint: .trailing))
                Text("今日のタイムライン")
                    .font(.system(size: 18, weight: .bold))
                Spacer()
                Text("\(events.count) イベント")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)

            if events.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "sparkles.rectangle.stack")
                            .font(.system(size: 36))
                            .foregroundColor(.secondary.opacity(0.4))
                        Text("今日の記録がまだありません")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text("活動を記録するとここに表示されます")
                            .font(.caption)
                            .foregroundColor(.secondary.opacity(0.7))
                    }
                    .padding(.vertical, 40)
                    Spacer()
                }
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(events.enumerated()), id: \.element.id) { index, event in
                        TimelineRow(
                            event: event,
                            isLast: index == events.count - 1,
                            onTap: { onEventTap(event) }
                        )
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 6)
        )
        .padding(.horizontal, 16)
    }
}

struct TimelineRow: View {
    let event: UnifiedActivityEvent
    let isLast: Bool
    let onTap: () -> Void
    var body: some View {
        HStack(spacing: 12) {
            VStack(spacing: 0) {
                Circle()
                    .fill(event.featureColor)
                    .frame(width: 12, height: 12)
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: 2)
                    )
                    .shadow(color: event.featureColor.opacity(0.4), radius: 4, x: 0, y: 2)
                if !isLast {
                    Rectangle()
                        .fill(event.featureColor.opacity(0.3))
                        .frame(width: 2)
                }
            }
            .frame(width: 12)

            Button(action: onTap) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: event.type.icon)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(event.featureColor)
                        Text(event.title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.primary)
                        Spacer()
                        Text(timeString(from: event.timestamp))
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    if let subtitle = event.subtitle {
                        Text(subtitle)
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }
                    if !event.relatedFeatureTypes.isEmpty {
                        HStack(spacing: 4) {
                            ForEach(event.relatedFeatureTypes, id: \.self) { rel in
                                Label(rel.displayName, systemImage: rel.icon)
                                    .font(.system(size: 10, weight: .medium))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(rel.defaultColor.opacity(0.12))
                                    .foregroundColor(rel.defaultColor)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    if event.impactScore > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 10))
                                .foregroundColor(.orange)
                            Text("連鎖効果 +\(event.impactScore)")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(.orange)
                        }
                    }
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.tertiarySystemGroupedBackground))
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func timeString(from date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }
}

struct InsightCardView: View {
    let insight: CrossFeatureInsight
    let onAction: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: insight.category.icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(insight.category.color)
                VStack(alignment: .leading, spacing: 2) {
                    Text(insight.category.displayName)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(insight.category.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(insight.category.color.opacity(0.12))
                        .clipShape(Capsule())
                    Text(insight.title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.primary)
                }
                Spacer()
            }
            Text(insight.message)
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .lineLimit(3)
            if let score = insight.correlationScore {
                HStack(spacing: 6) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.gray.opacity(0.15))
                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    score >= 0.5
                                        ? LinearGradient(colors: [.progressGreen, .turquoise], startPoint: .leading, endPoint: .trailing)
                                        : LinearGradient(colors: [.orange, .red.opacity(0.6)], startPoint: .leading, endPoint: .trailing)
                                )
                                .frame(width: geo.size.width * CGFloat(score))
                        }
                    }
                    .frame(height: 8)
                    Text("\(Int(score * 100))%")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(score >= 0.5 ? .progressGreen : .orange)
                }
            }
            if let action = insight.actionLabel {
                Button(action: onAction) {
                    HStack(spacing: 6) {
                        Text(action)
                            .font(.system(size: 14, weight: .semibold))
                        Image(systemName: "arrow.right.circle.fill")
                    }
                    .foregroundColor(insight.category.color)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(insight.category.color.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(insight.category.color.opacity(0.2), lineWidth: 1.5)
                )
        )
        .shadow(color: insight.category.color.opacity(0.08), radius: 12, x: 0, y: 6)
    }
}

struct SuggestionPillView: View {
    let suggestion: PersonalizedSuggestion
    let onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(suggestion.color.opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: suggestion.icon)
                        .font(.system(size: 20))
                        .foregroundColor(suggestion.color)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(suggestion.title)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.primary)
                    Text(suggestion.detail)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.triangle.merge")
                            .font(.system(size: 10))
                            .foregroundColor(.turquoise)
                        Text("\(suggestion.sourceFeature.displayName) → \(suggestion.targetFeature.displayName)")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.turquoise)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.tertiarySystemGroupedBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(suggestion.color.opacity(0.2), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

struct WellnessScoreRingView: View {
    let score: DailyWellnessScore
    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Text("ウェルネススコア")
                    .font(.system(size: 18, weight: .bold))
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: score.trendDirection.icon)
                    Text("\(score.overallScore)")
                }
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(score.trendDirection.color)
            }
            HStack(spacing: 12) {
                WellnessRing(title: "睡眠", score: score.sleepScore, color: .purple, icon: "moon.fill")
                WellnessRing(title: "運動", score: score.activityScore, color: .orange, icon: "figure.run")
                WellnessRing(title: "習慣", score: score.habitScore, color: .progressGreen, icon: "checkmark.circle.fill")
                WellnessRing(title: "精神", score: score.mindScore, color: .pink, icon: "brain.head.profile")
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 6)
        )
    }
}

struct WellnessRing: View {
    let title: String
    let score: Int
    let color: Color
    let icon: String
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.15), lineWidth: 5)
                    .frame(width: 56, height: 56)
                Circle()
                    .trim(from: 0, to: CGFloat(score) / 100)
                    .stroke(
                        LinearGradient(colors: [color, color.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: 5, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 56, height: 56)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(color)
            }
            Text("\(score)")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
            Text(title)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
