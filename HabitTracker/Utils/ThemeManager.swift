import SwiftUI

// MARK: - Theme Manager
class ThemeManager: ObservableObject {
    @AppStorage("isDarkMode") var isDarkMode: Bool = false
    
    static let shared = ThemeManager()
    
    var colorScheme: ColorScheme? {
        isDarkMode ? .dark : .light
    }
}

// MARK: - Adaptive Colors
extension Color {
    // Background colors
    static var adaptiveBackground: Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 1.0)
                : UIColor(red: 0.97, green: 0.97, blue: 0.98, alpha: 1.0)
        })
    }
    
    static var adaptiveCardBackground: Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(red: 0.18, green: 0.18, blue: 0.20, alpha: 1.0)
                : UIColor.white
        })
    }
    
    static var adaptiveSecondaryBackground: Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(red: 0.22, green: 0.22, blue: 0.24, alpha: 1.0)
                : UIColor(red: 0.95, green: 0.95, blue: 0.97, alpha: 1.0)
        })
    }
    
    // Text colors
    static var adaptivePrimary: Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor.white
                : UIColor.black
        })
    }
    
    static var adaptiveSecondary: Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(red: 0.6, green: 0.6, blue: 0.65, alpha: 1.0)
                : UIColor(red: 0.4, green: 0.4, blue: 0.45, alpha: 1.0)
        })
    }
    
    static var adaptiveTertiary: Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(red: 0.45, green: 0.45, blue: 0.5, alpha: 1.0)
                : UIColor(red: 0.55, green: 0.55, blue: 0.6, alpha: 1.0)
        })
    }
    
    // Accent colors (brighter in dark mode for visibility)
    static var adaptiveTurquoise: Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(red: 0.4, green: 0.85, blue: 0.9, alpha: 1.0)
                : UIColor(red: 0.27, green: 0.72, blue: 0.82, alpha: 1.0)
        })
    }
    
    static var adaptiveOrange: Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(red: 1.0, green: 0.65, blue: 0.4, alpha: 1.0)
                : UIColor(red: 0.9, green: 0.49, blue: 0.13, alpha: 1.0)
        })
    }
    
    static var adaptivePink: Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(red: 1.0, green: 0.55, blue: 0.55, alpha: 1.0)
                : UIColor(red: 1.0, green: 0.42, blue: 0.42, alpha: 1.0)
        })
    }
    
    // Glass effect adjustment
    static var adaptiveGlass: Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(white: 0.25, alpha: 0.4)
                : UIColor(white: 1.0, alpha: 0.3)
        })
    }
    
    // Shadow adjustment for dark mode
    static var adaptiveShadow: Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor.black.withAlphaComponent(0.5)
                : UIColor.black.withAlphaComponent(0.1)
        })
    }
}
