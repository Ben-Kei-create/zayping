import SwiftUI

struct CharacterCell: View {
    let state: CharacterState
    @State private var scale: CGFloat = 1.0
    @State private var shakeOffset: CGFloat = 0
    @State private var pulse = false

    var body: some View {
        Text(String(state.character).uppercased())
            .font(.system(size: 20, weight: .bold, design: .monospaced))
            .foregroundColor(foregroundColor)
            .frame(width: 28, height: 38)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(backgroundColor)
                    .shadow(color: glowColor.opacity(0.55), radius: glowRadius)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
            .scaleEffect(scale * (state.status == .current && pulse ? 1.06 : 1.0))
            .offset(x: shakeOffset)
            .onAppear { apply(state.status, animated: false) }
            .onChange(of: state.status) { _, newStatus in
                apply(newStatus, animated: true)
            }
            .accessibilityLabel(accessibilityText)
    }

    private func apply(_ status: CharacterStatus, animated: Bool) {
        switch status {
        case .correct:
            withAnimation(.none) { pulse = false }
            shakeOffset = 0
            if animated {
                withAnimation(.spring(response: 0.18, dampingFraction: 0.48)) {
                    scale = 1.18
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                    withAnimation(.spring(response: 0.22, dampingFraction: 0.78)) {
                        scale = 1.0
                    }
                }
            } else {
                scale = 1.0
            }
        case .incorrect:
            withAnimation(.none) { pulse = false }
            scale = 1.0
            withAnimation(.easeOut(duration: 0.05)) { shakeOffset = 9 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.06) {
                withAnimation(.easeInOut(duration: 0.05)) { shakeOffset = -7 }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                withAnimation(.easeInOut(duration: 0.05)) { shakeOffset = 4 }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                withAnimation(.easeOut(duration: 0.06)) { shakeOffset = 0 }
            }
        case .current:
            shakeOffset = 0
            scale = 1.0
            pulse = false
            withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                pulse = true
            }
        case .pending:
            withAnimation(.none) { pulse = false }
            shakeOffset = 0
            scale = 1.0
        }
    }

    private var foregroundColor: Color {
        switch state.status {
        case .pending: return Color.theme.pending
        case .current: return Color.white
        case .correct: return Color.theme.correct
        case .incorrect: return Color.white
        }
    }

    private var backgroundColor: Color {
        switch state.status {
        case .pending: return Color.theme.cellPending
        case .current: return Color.theme.currentHighlight.opacity(0.38)
        case .correct: return Color.theme.correct.opacity(0.22)
        case .incorrect: return Color.theme.incorrect.opacity(0.55)
        }
    }

    private var borderColor: Color {
        switch state.status {
        case .pending: return Color.theme.pending.opacity(0.28)
        case .current: return Color.theme.currentHighlight
        case .correct: return Color.theme.correct.opacity(0.9)
        case .incorrect: return Color.theme.incorrect
        }
    }

    private var borderWidth: CGFloat {
        state.status == .pending ? 1 : 2
    }

    private var glowColor: Color {
        switch state.status {
        case .correct: return Color.theme.correct
        case .incorrect: return Color.theme.incorrect
        case .current: return Color.theme.currentHighlight
        default: return .clear
        }
    }

    private var glowRadius: CGFloat {
        switch state.status {
        case .correct, .incorrect: return 7
        case .current: return 10
        default: return 0
        }
    }

    private var accessibilityText: String {
        let key = String(state.character).uppercased()
        switch state.status {
        case .pending: return "未入力 \(key)"
        case .current: return "次のキー \(key)"
        case .correct: return "正解 \(key)"
        case .incorrect: return "ミス \(key)"
        }
    }
}
