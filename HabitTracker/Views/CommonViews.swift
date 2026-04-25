import SwiftUI

struct ShimmerEffect: ViewModifier {
    @State private var phase: CGFloat = 0
    
    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    LinearGradient(
                        gradient: Gradient(colors: [
                            .clear,
                            .white.opacity(0.3),
                            .clear
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geometry.size.width * 2)
                    .offset(x: -geometry.size.width + phase * geometry.size.width * 2)
                }
            )
            .mask(content)
            .onAppear {
                withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}

extension View {
    func shimmer() -> some View {
        modifier(ShimmerEffect())
    }
}

// MARK: - Date Selector (Shared Component)
struct DateSelectorView: View {
    @Binding var selectedDate: Date
    let dayRange: ClosedRange<Int>

    init(selectedDate: Binding<Date>, dayRange: ClosedRange<Int> = -3...3) {
        self._selectedDate = selectedDate
        self.dayRange = dayRange
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(dayRange, id: \.self) { offset in
                    let date = Calendar.current.date(byAdding: .day, value: offset, to: Date()) ?? Date()
                    DateCell(
                        date: date,
                        isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate),
                        onTap: { selectedDate = date }
                    )
                }
            }
            .padding(.horizontal, 4)
        }
    }
}

struct DateCell: View {
    let date: Date
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 6) {
                Text(dayOfWeek)
                    .font(.caption)
                    .fontWeight(.medium)

                Text(dayNumber)
                    .font(.system(size: 18, weight: .bold))
            }
            .foregroundColor(isSelected ? .white : .primary)
            .frame(width: 56, height: 56)
            .background(
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                LinearGradient(
                                    colors: [.turquoise, Color(red: 0.2, green: 0.7, blue: 0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .turquoise.opacity(0.4), radius: 8, x: 0, y: 4)
                    } else {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.secondarySystemGroupedBackground))
                            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                    }
                }
            )
        }
    }

    private var dayOfWeek: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "E"
        return formatter.string(from: date)
    }

    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
}

// MARK: - Common Button Styles
struct PrimaryButtonStyle: ButtonStyle {
    let isEnabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                ZStack {
                    LinearGradient(
                        colors: isEnabled ? [.turquoise, .orange] : [.gray.opacity(0.5)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            )
            .shadow(color: isEnabled ? .turquoise.opacity(0.4) : .clear, radius: 12, x: 0, y: 6)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .opacity(isEnabled ? 1.0 : 0.6)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .medium))
            .foregroundColor(.secondary)
            .padding(.vertical, 12)
    }
}

// MARK: - Artistic Card Modifier
struct ArtisticCard: ViewModifier {
    var cornerRadius: CGFloat = 20
    var gradientColors: [Color] = []
    var shadowRadius: CGFloat = 15
    var shadowOpacity: CGFloat = 0.15

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    if !gradientColors.isEmpty {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(
                                LinearGradient(
                                    colors: gradientColors,
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    } else {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(Color(.secondarySystemGroupedBackground))
                    }
                }
            )
            .shadow(color: .black.opacity(shadowOpacity), radius: shadowRadius, x: 0, y: shadowRadius / 2)
    }
}

extension View {
    func artisticCard(
        cornerRadius: CGFloat = 20,
        gradientColors: [Color] = [],
        shadowRadius: CGFloat = 15,
        shadowOpacity: CGFloat = 0.15
    ) -> some View {
        modifier(ArtisticCard(
            cornerRadius: cornerRadius,
            gradientColors: gradientColors,
            shadowRadius: shadowRadius,
            shadowOpacity: shadowOpacity
        ))
    }
}

// MARK: - Animated Gradient Border
struct AnimatedGradientBorder: ViewModifier {
    var colors: [Color]
    var lineWidth: CGFloat = 3
    var cornerRadius: CGFloat = 20
    @State private var animateGradient = false

    func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: colors + colors,
                            startPoint: animateGradient ? .topLeading : .bottomTrailing,
                            endPoint: animateGradient ? .bottomTrailing : .topLeading
                        ),
                        lineWidth: lineWidth
                    )
            )
            .onAppear {
                withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: true)) {
                    animateGradient = true
                }
            }
    }
}

extension View {
    func animatedGradientBorder(colors: [Color], lineWidth: CGFloat = 3, cornerRadius: CGFloat = 20) -> some View {
        modifier(AnimatedGradientBorder(colors: colors, lineWidth: lineWidth, cornerRadius: cornerRadius))
    }
}

// MARK: - Unified Cross-Feature Design Components

/// 横断統合用カード（すべての機能で一貫した視覚言語）
struct UnifiedFeatureCard<Content: View>: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String?
    let badge: String?
    let badgeColor: Color
    let content: Content

    init(
        icon: String,
        iconColor: Color,
        title: String,
        subtitle: String? = nil,
        badge: String? = nil,
        badgeColor: Color = .turquoise,
        @ViewBuilder content: () -> Content
    ) {
        self.icon = icon
        self.iconColor = iconColor
        self.title = title
        self.subtitle = subtitle
        self.badge = badge
        self.badgeColor = badgeColor
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(iconColor.opacity(0.12))
                        .frame(width: 36, height: 36)
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(iconColor)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.primary)
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                }
                Spacer()
                if let badge = badge {
                    Text(badge)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(badgeColor)
                        .clipShape(Capsule())
                }
            }
            content
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(iconColor.opacity(0.12), lineWidth: 1)
                )
        )
        .shadow(color: iconColor.opacity(0.06), radius: 12, x: 0, y: 6)
    }
}

/// 機能間連携バッジ（つながりを可視化）
struct CrossFeatureLinkBadge: View {
    let fromFeature: ActivityEventType
    let toFeature: ActivityEventType
    var body: some View {
        HStack(spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: fromFeature.icon)
                    .font(.system(size: 10))
                Text(fromFeature.displayName)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundColor(fromFeature.defaultColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(fromFeature.defaultColor.opacity(0.1))
            .clipShape(Capsule())

            Image(systemName: "arrow.right")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.secondary)

            HStack(spacing: 4) {
                Image(systemName: toFeature.icon)
                    .font(.system(size: 10))
                Text(toFeature.displayName)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundColor(toFeature.defaultColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(toFeature.defaultColor.opacity(0.1))
            .clipShape(Capsule())
        }
    }
}

/// インパクトバッジ（連鎖効果を数値化）
struct ImpactBadge: View {
    let score: Int
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "bolt.fill")
                .font(.system(size: 10))
            Text("+\(score)")
                .font(.system(size: 11, weight: .bold))
        }
        .foregroundColor(.orange)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.orange.opacity(0.1))
        .clipShape(Capsule())
    }
}

// MARK: - Morphing Shape
struct MorphingShape: Shape {
    var animatableData: CGFloat

    func path(in rect: CGRect) -> Path {
        let midX = rect.midX
        let midY = rect.midY
        let radius = min(rect.width, rect.height) / 2

        return Path { path in
            path.move(to: CGPoint(x: midX, y: midY - radius))

            for i in 0...360 {
                let angle = CGFloat(i) * .pi / 180
                let wobble = sin(angle * 6 + animatableData * .pi * 2) * 5
                let r = radius + wobble
                let x = midX + r * cos(angle)
                let y = midY + r * sin(angle)
                path.addLine(to: CGPoint(x: x, y: y))
            }
            path.closeSubpath()
        }
    }
}
