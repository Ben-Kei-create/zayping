import SwiftUI

extension Color {
    static let theme = ThemeColors()
}

struct ThemeColors {
    let background = Color(red: 0.07, green: 0.08, blue: 0.16)
    let cardBackground = Color(red: 0.12, green: 0.13, blue: 0.22)
    let cellPending = Color(red: 0.16, green: 0.17, blue: 0.28)
    let neonBlue = Color(red: 0.25, green: 0.64, blue: 1.0)
    let neonGreen = Color(red: 0.0, green: 1.0, blue: 0.6)
    let neonPink = Color(red: 1.0, green: 0.3, blue: 0.5)
    let neonPurple = Color(red: 0.7, green: 0.3, blue: 1.0)
    let neonYellow = Color(red: 1.0, green: 0.9, blue: 0.2)
    let textPrimary = Color.white
    let textSecondary = Color(white: 0.72)
    let correct = Color(red: 0.18, green: 0.92, blue: 0.48)
    let incorrect = Color(red: 1.0, green: 0.28, blue: 0.34)
    let pending = Color(white: 0.78)
    let currentHighlight = Color(red: 0.35, green: 0.74, blue: 1.0)
}
