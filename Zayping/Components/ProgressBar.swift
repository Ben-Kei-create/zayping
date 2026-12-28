import SwiftUI

struct TimerBar: View {
    let timeRemaining: TimeInterval
    let totalTime: TimeInterval
    @State private var pulse = false

    private var progress: Double {
        guard totalTime > 0 else { return 0 }
        return timeRemaining / totalTime
    }

    private var barColor: Color {
        if progress > 0.5 { return Color.theme.neonGreen }
        if progress > 0.25 { return Color.theme.neonYellow }
        return Color.theme.incorrect
    }

    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.theme.cardBackground)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [barColor, barColor.opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(0, geo.size.width * progress))
                        .shadow(color: barColor.opacity(progress <= 0.25 ? 0.8 : 0.5), radius: progress <= 0.25 ? 7 : 4)
                }
            }
            .frame(height: 8)
            .scaleEffect(y: pulse && progress <= 0.25 ? 1.25 : 1.0)

            Text(String(format: "%.1f秒", timeRemaining))
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundColor(barColor)
        }
        .animation(.linear(duration: 0.1), value: timeRemaining)
        .onChange(of: progress <= 0.25) { _, isLow in
            if isLow {
                withAnimation(.easeInOut(duration: 0.45).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            } else {
                pulse = false
            }
        }
        .accessibilityLabel(String(format: "残り %.1f秒", timeRemaining))
    }
}
