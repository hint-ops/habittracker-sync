import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - App Icon Generator
struct AppIconGenerator {
    
    // Modern HabitTracker Icon Design
    struct IconView: View {
        let size: CGFloat
        
        var body: some View {
            ZStack {
                // Gradient background
                LinearGradient(
                    colors: [
                        Color(red: 0.35, green: 0.78, blue: 0.98), // Turquoise
                        Color(red: 0.20, green: 0.60, blue: 0.86)  // Darker blue
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                // Decorative circles
                Circle()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: size * 0.7)
                    .offset(x: size * 0.15, y: -size * 0.1)
                
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: size * 0.4)
                    .offset(x: -size * 0.2, y: size * 0.2)
                
                // Main icon - Checkmark circle with ring
                ZStack {
                    // Outer ring
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: size * 0.03)
                        .frame(width: size * 0.55, height: size * 0.55)
                    
                    // Inner circle background
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: size * 0.5, height: size * 0.5)
                    
                    // Checkmark
                    CheckmarkShape()
                        .stroke(Color.white, style: StrokeStyle(lineWidth: size * 0.06, lineCap: .round, lineJoin: .round))
                        .frame(width: size * 0.25, height: size * 0.25)
                }
            }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.22))
        }
    }
    
    // Alternative design with calendar/checkmark
    struct IconViewAlt: View {
        let size: CGFloat
        
        var body: some View {
            ZStack {
                // Solid gradient background
                LinearGradient(
                    colors: [
                        Color(red: 0.56, green: 0.93, blue: 0.56), // Light green
                        Color(red: 0.20, green: 0.78, blue: 0.54)  // Progress green
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                
                // Calendar icon shape
                RoundedRectangle(cornerRadius: size * 0.18)
                    .fill(Color.white)
                    .frame(width: size * 0.5, height: size * 0.5)
                    .shadow(color: Color.black.opacity(0.1), radius: size * 0.02, x: 0, y: size * 0.02)
                
                // Calendar top bar
                RoundedRectangle(cornerRadius: size * 0.05)
                    .fill(Color(red: 0.20, green: 0.78, blue: 0.54))
                    .frame(width: size * 0.5, height: size * 0.12)
                    .offset(y: -size * 0.19)
                
                // Checkmark on calendar
                CheckmarkShape()
                    .fill(Color(red: 0.20, green: 0.78, blue: 0.54))
                    .frame(width: size * 0.22, height: size * 0.22)
                    .offset(y: size * 0.03)
            }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.22))
        }
    }
    
    // Simple clean design - final choice
    struct IconViewClean: View {
        let size: CGFloat
        
        var body: some View {
            ZStack {
                // Beautiful gradient background
                LinearGradient(
                    colors: [
                        Color(red: 0.0, green: 0.75, blue: 0.85),   // Cyan
                        Color(red: 0.0, green: 0.55, blue: 0.75)    // Deep blue
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                // Subtle pattern overlay
                VStack(spacing: size * 0.04) {
                    ForEach(0..<5) { _ in
                        HStack(spacing: size * 0.04) {
                            ForEach(0..<5) { _ in
                                Circle()
                                    .fill(Color.white.opacity(0.08))
                                    .frame(width: size * 0.08)
                            }
                        }
                    }
                }
                
                // Main symbol - Progress ring with checkmark
                ZStack {
                    // Background circle
                    Circle()
                        .fill(Color.white.opacity(0.95))
                        .frame(width: size * 0.52, height: size * 0.52)
                        .shadow(color: Color.black.opacity(0.15), radius: size * 0.03, x: 0, y: size * 0.03)
                    
                    // Progress arc (75% complete)
                    Circle()
                        .trim(from: 0, to: 0.75)
                        .stroke(
                            Color(red: 0.0, green: 0.75, blue: 0.85),
                            style: StrokeStyle(lineWidth: size * 0.04, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .frame(width: size * 0.44, height: size * 0.44)
                    
                    // Checkmark
                    Image(systemName: "checkmark")
                        .font(.system(size: size * 0.22, weight: .bold))
                        .foregroundColor(Color(red: 0.0, green: 0.75, blue: 0.85))
                }
            }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
        }
    }
    
    // MARK: - Export Function (for preview)
    static func generateIconPreview(size: CGFloat = 1024) -> some View {
        IconViewClean(size: size)
    }
}

// MARK: - Checkmark Shape
struct CheckmarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // Checkmark points
        let startPoint = CGPoint(x: width * 0.2, y: height * 0.5)
        let midPoint = CGPoint(x: width * 0.4, y: height * 0.75)
        let endPoint = CGPoint(x: width * 0.8, y: height * 0.25)
        
        path.move(to: startPoint)
        path.addLine(to: midPoint)
        path.addLine(to: endPoint)
        
        return path
    }
}

// MARK: - Icon Preview View (for Xcode Canvas)
struct AppIconPreview: View {
    var body: some View {
        VStack(spacing: 40) {
            Text("HabitTracker App Icon")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            HStack(spacing: 30) {
                VStack {
                    AppIconGenerator.IconViewClean(size: 180)
                        .shadow(radius: 10)
                    Text("180pt (60pt@3x)")
                        .font(.caption)
                }
                
                VStack {
                    AppIconGenerator.IconViewClean(size: 120)
                        .shadow(radius: 8)
                    Text("120pt (60pt@2x)")
                        .font(.caption)
                }
                
                VStack {
                    AppIconGenerator.IconViewClean(size: 87)
                        .shadow(radius: 6)
                    Text("87pt (29pt@3x)")
                        .font(.caption)
                }
                
                VStack {
                    AppIconGenerator.IconViewClean(size: 60)
                        .shadow(radius: 4)
                    Text("60pt (@1x)")
                        .font(.caption)
                }
            }
            
            // App Store size
            VStack {
                AppIconGenerator.IconViewClean(size: 1024)
                    .cornerRadius(224) // 1024 * 0.22
                    .shadow(radius: 20)
                Text("1024pt (App Store)")
                    .font(.caption)
            }
            .padding(.top, 20)
            
            Text("Design: Gradient background with progress checkmark")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.top, 10)
        }
        .padding()
    }
}

#Preview {
    AppIconPreview()
}
