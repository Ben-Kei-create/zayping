import SwiftUI

struct StreakIndicator: View {
    let streak: Int
    let message: String
    let isVisible: Bool

    var body: some View {
        ZStack {
            if streak >= 5 {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(flameColor)
                        .font(.system(size: 18))
                        .scaleEffect(isVisible ? 1.18 : 1.0)

                    Text("\(streak) コンボ")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundColor(flameColor)
                        .contentTransition(.numericText())
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(flameColor.opacity(0.16))
                        .overlay(
                            Capsule()
                                .stroke(flameColor.opacity(0.55), lineWidth: 1)
                        )
                )
                .opacity(isVisible ? 0.15 : 1)
            }

            if isVisible {
                Text(message)
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.theme.neonYellow, Color.theme.neonPink],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .shadow(color: Color.theme.neonYellow.opacity(0.55), radius: 12)
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.45).combined(with: .opacity),
                        removal: .opacity
                    ))
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.spring(response: 0.28, dampingFraction: 0.62), value: streak)
        .animation(.spring(response: 0.28, dampingFraction: 0.62), value: isVisible)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(streak >= 5 ? "\(streak)コンボ" : "")
    }

    private var flameColor: Color {
        if streak >= 50 { return Color.theme.neonPink }
        if streak >= 25 { return Color.theme.neonYellow }
        if streak >= 10 { return Color.orange }
        return Color.theme.neonBlue
    }
}
