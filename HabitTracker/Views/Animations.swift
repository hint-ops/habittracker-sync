import SwiftUI

// MARK: - Confetti Effect
struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []
    let colors: [Color] = [.red, .blue, .green, .yellow, .purple, .orange, .pink]
    
    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                ConfettiPiece(particle: particle)
            }
        }
        .onAppear {
            createParticles()
        }
    }
    
    private func createParticles() {
        for i in 0..<30 {
            let particle = ConfettiParticle(
                id: i,
                color: colors.randomElement()!,
                x: CGFloat.random(in: 0...UIScreen.main.bounds.width),
                delay: Double.random(in: 0...0.5)
            )
            particles.append(particle)
        }
    }
}

struct ConfettiParticle: Identifiable {
    let id: Int
    let color: Color
    let x: CGFloat
    let delay: Double
}

struct ConfettiPiece: View {
    let particle: ConfettiParticle
    @State private var y: CGFloat = -50
    @State private var rotation: Double = 0
    @State private var opacity: Double = 1
    
    var body: some View {
        Circle()
            .fill(particle.color)
            .frame(width: 10, height: 10)
            .position(x: particle.x, y: y)
            .rotationEffect(.degrees(rotation))
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeInOut(duration: 2.0).delay(particle.delay)) {
                    y = UIScreen.main.bounds.height + 50
                    rotation = Double.random(in: 360...720)
                }
                withAnimation(.easeOut(duration: 0.5).delay(1.5 + particle.delay)) {
                    opacity = 0
                }
            }
    }
}

// MARK: - Streak Fire Animation
struct StreakFireView: View {
    @State private var scale: CGFloat = 0
    @State private var opacity: Double = 0
    let streak: Int
    
    var body: some View {
        ZStack {
            // Outer glow
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [.orange.opacity(0.6), .clear]),
                        center: .center,
                        startRadius: 20,
                        endRadius: 60
                    )
                )
                .frame(width: 120, height: 120)
                .scaleEffect(scale)
            
            // Middle ring
            Circle()
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [.orange, .red, .orange]),
                        center: .center
                    ),
                    lineWidth: 3
                )
                .frame(width: 80, height: 80)
                .scaleEffect(scale)
                .rotationEffect(.degrees(scale * 360))
            
            // Center emoji
            Text(streakEmoji)
                .font(.system(size: 50))
                .scaleEffect(scale)
        }
        .opacity(opacity)
        .onAppear {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                scale = 1.0
                opacity = 1.0
            }
            withAnimation(.easeOut(duration: 0.3).delay(1.5)) {
                opacity = 0
            }
        }
    }
    
    private var streakEmoji: String {
        switch streak {
        case 0...6: return "🔥"
        case 7...29: return "⚡️"
        case 30...99: return "🏆"
        default: return "👑"
        }
    }
}

// MARK: - Success Haptic Feedback
class SuccessHaptics {
    static let shared = SuccessHaptics()
    
    func playSuccess() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    func playAchievement() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
        }
    }
    
    func playStreak(streak: Int) {
        let generator = UINotificationFeedbackGenerator()
        
        if streak >= 30 {
            // Triple pulse for 30+ streak
            for i in 0..<3 {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.15) {
                    let impact = UIImpactFeedbackGenerator(style: .heavy)
                    impact.impactOccurred()
                }
            }
        } else if streak >= 7 {
            // Double pulse for 7+ streak
            generator.notificationOccurred(.success)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                let impact = UIImpactFeedbackGenerator(style: .medium)
                impact.impactOccurred()
            }
        } else {
            generator.notificationOccurred(.success)
        }
    }
}

// MARK: - Progress Ring Animation
struct AnimatedProgressRing: View {
    let progress: Double
    let lineWidth: CGFloat
    let color: Color
    
    @State private var animatedProgress: Double = 0
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: lineWidth)
            
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [color, color.opacity(0.8), color]),
                        center: .center,
                        startAngle: .degrees(0),
                        endAngle: .degrees(360)
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: color.opacity(0.4), radius: 8, x: 0, y: 0)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                animatedProgress = progress
            }
        }
        .onChange(of: progress) { oldValue, newValue in
            withAnimation(.easeOut(duration: 0.5)) {
                animatedProgress = newValue
            }
        }
    }
}

// MARK: - Bounce Animation Modifier
struct BounceAnimation: ViewModifier {
    @State private var scale: CGFloat = 1.0
    let trigger: Bool
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .onChange(of: trigger) { _, _ in
                withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) {
                    scale = 1.2
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) {
                        scale = 1.0
                    }
                }
            }
    }
}

extension View {
    func bounce(trigger: Bool) -> some View {
        modifier(BounceAnimation(trigger: trigger))
    }
}

// MARK: - Shake Animation
struct ShakeAnimation: ViewModifier {
    @State private var shake: CGFloat = 0
    let trigger: Bool
    
    func body(content: Content) -> some View {
        content
            .offset(x: shake)
            .onChange(of: trigger) { _, _ in
                withAnimation(.spring(response: 0.2, dampingFraction: 0.1)) {
                    shake = 10
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.1)) {
                        shake = -10
                    }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.1)) {
                        shake = 0
                    }
                }
            }
    }
}

extension View {
    func shake(trigger: Bool) -> some View {
        modifier(ShakeAnimation(trigger: trigger))
    }
}

// MARK: - Gradient Background

struct AdaptiveGradientBackground: View {
    @State private var rotation: Double = 0
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        LinearGradient(
            gradient: Gradient(colors: colorScheme == .dark ? [
                Color(red: 0.1, green: 0.1, blue: 0.15),
                Color(red: 0.15, green: 0.2, blue: 0.25),
                Color(red: 0.1, green: 0.1, blue: 0.1)
            ] : [
                Color(red: 0.42, green: 0.93, blue: 0.98),
                Color(red: 0.27, green: 0.72, blue: 0.82),
                Color(red: 0.98, green: 0.61, blue: 0.42)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .hueRotation(.degrees(rotation))
        .onAppear {
            withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Glass Card
struct GlassCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            )
            .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 10)
    }
}

// MARK: - Floating Animation
struct FloatingAnimation: ViewModifier {
    @State private var y: CGFloat = 0
    let delay: Double
    
    func body(content: Content) -> some View {
        content
            .offset(y: y)
            .onAppear {
                withAnimation(.easeInOut(duration: 2.0).delay(delay).repeatForever(autoreverses: true)) {
                    y = -10
                }
            }
    }
}

extension View {
    func floating(delay: Double = 0) -> some View {
        modifier(FloatingAnimation(delay: delay))
    }
}

// MARK: - Pulse Animation
struct PulseAnimation: ViewModifier {
    @State private var scale: CGFloat = 1.0
    @State private var opacity: Double = 0.6
    
    func body(content: Content) -> some View {
        ZStack {
            content
                .scaleEffect(scale)
                .opacity(opacity)
            content
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                scale = 1.3
                opacity = 0
            }
        }
    }
}

extension View {
    func pulse() -> some View {
        modifier(PulseAnimation())
    }
}

// MARK: - Number Counter Animation
struct AnimatedNumber: View {
    let value: Int
    let suffix: String
    @State private var animatedValue: Int = 0
    
    var body: some View {
        Text("\(animatedValue)\(suffix)")
            .font(.system(size: 48, weight: .bold, design: .rounded))
            .onAppear {
                animateValue()
            }
            .onChange(of: value) { _, _ in
                animateValue()
            }
    }
    
    private func animateValue() {
        let diff = value - animatedValue
        guard diff != 0 else { return }
        
        let steps = min(abs(diff), 30)
        guard steps > 0 else { return }
        
        let increment = diff / steps
        
        for i in 0...steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.03) {
                animatedValue += increment
            }
        }
    }
}

// MARK: - Celebration Overlay
struct CelebrationOverlay: View {
    let streak: Int
    @Binding var isShowing: Bool
    
    var body: some View {
        if isShowing {
            ZStack {
                ConfettiView()
                
                VStack(spacing: 20) {
                    StreakFireView(streak: streak)
                    
                    Text("🎉 おめでとう！ 🎉")
                        .font(.system(size: 28, weight: .bold))
                    
                    Text("\(streak)日連続達成！")
                        .font(.system(size: 20, weight: .semibold))
                    
                    Text(MotivationalData.encouragementForStreak(streak))
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(40)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.ultraThinMaterial)
                        .shadow(radius: 20)
                )
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black.opacity(0.4))
            .ignoresSafeArea()
            .onTapGesture {
                withAnimation {
                    isShowing = false
                }
            }
            .onAppear {
                SuccessHaptics.shared.playStreak(streak: streak)
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    withAnimation {
                        isShowing = false
                    }
                }
            }
        }
    }
}
