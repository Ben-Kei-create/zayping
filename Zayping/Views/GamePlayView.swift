import SwiftUI

struct GamePlayView: View {
    @EnvironmentObject var game: GameManager

    var body: some View {
        VStack(spacing: 0) {
            topBar
                .padding(.horizontal, 30)
                .padding(.top, 20)

            Spacer().frame(height: 16)

            HStack {
                ProgressView(value: Double(game.completedQuestions), total: Double(game.totalQuestions))
                    .tint(Color.theme.neonBlue)
                Text("完了 \(game.completedQuestions)/10")
                    .font(.caption.monospacedDigit()).foregroundColor(Color.theme.textSecondary)
            }
            .padding(.horizontal, 30)
            if !game.isPracticeSession {
                TimerBar(timeRemaining: game.timeRemaining, totalTime: game.difficulty.timeLimit)
                    .padding(.horizontal, 30).padding(.top, 10)
            }

            Spacer().frame(height: 12)

            categoryBadge

            if let trivia = game.currentTrivia {
                RubyText(segments: trivia.segments, completedKana: game.completedKana)
                    .padding(.horizontal, 30)
                    .padding(.top, 12)

                if game.detailsVisible {
                    // 2行分の高さを常に確保し、問題が変わっても下の入力位置を動かさない
                    Label(trivia.explanation, systemImage: "lightbulb.fill")
                        .font(.system(size: 13))
                        .foregroundColor(Color.theme.textSecondary)
                        .lineLimit(2, reservesSpace: true)
                        .minimumScaleFactor(0.85)
                        .frame(maxWidth: 700)
                        .padding(.horizontal, 30)
                        .padding(.top, 8)
                }
            }

            Spacer().frame(height: 12)

            ScrollViewReader { proxy in
                ScrollView {
                    characterGrid.frame(maxWidth: .infinity)
                }
                .onChange(of: game.currentIndex) { _, index in
                    proxy.scrollTo(index, anchor: .center)
                }
            }
            .frame(minHeight: 80, maxHeight: 165)
            .padding(.horizontal, 30)

            Spacer().frame(height: 8)

            StreakIndicator(
                streak: game.streak,
                message: game.comboMessage,
                isVisible: game.showStreakEffect
            )
            .frame(height: 28)

            Spacer().frame(height: 10)

            inputField
                .padding(.horizontal, 100)

            if game.keyboardVisible {
                keyboardGuide.padding(.top, 14)
            }
            Spacer(minLength: 12)

            statsBar
                .padding(.horizontal, 30)
                .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var topBar: some View {
        HStack {
            HStack(spacing: 6) {
                Image(systemName: "number")
                    .foregroundColor(Color.theme.neonBlue)
                Text("第\(game.currentQuestion)問 / 10問")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(Color.theme.textPrimary)
            }

            Spacer()
            Text(String(format: "経過 %.1f秒", game.elapsed))
                .font(.caption.monospacedDigit()).foregroundColor(Color.theme.textSecondary)
            Button { game.soundEnabled.toggle() } label: {
                Image(systemName: game.soundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
            }
            .help("効果音の切替").accessibilityLabel("効果音の切替")
            Button { game.pause() } label: {
                Label("一時停止", systemImage: "pause.fill")
            }
            .help("Escで一時停止")

            HStack(spacing: 6) {
                Image(systemName: "star.fill")
                    .foregroundColor(Color.theme.neonYellow)
                Text("\(game.score)")
                    .font(.system(size: 20, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.theme.neonYellow)
            }
        }
    }

    private var categoryBadge: some View {
        Group {
            if let trivia = game.currentTrivia {
                HStack(spacing: 6) {
                    Text(trivia.category.emoji)
                    Text(trivia.category.rawValue)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.theme.neonPurple)
                    if game.isNewCard {
                        Text("NEW")
                            .font(.system(size: 11, weight: .black))
                            .foregroundColor(Color.theme.neonYellow)
                            .accessibilityLabel("図鑑に未収集")
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(Color.theme.neonPurple.opacity(0.15))
                        .overlay(
                            Capsule()
                                .stroke(Color.theme.neonPurple.opacity(0.3), lineWidth: 1)
                        )
                )
            }
        }
    }

    private var characterGrid: some View {
        FlowLayout(spacing: 4) {
            ForEach(Array(game.characters.enumerated()), id: \.offset) { index, charState in
                CharacterCell(state: charState)
                    .id(index)
            }
        }
        .frame(maxWidth: 700)
    }

    private var inputField: some View {
        Text(game.inputText.isEmpty ? "ローマ字でタイピング（日本語入力の切替は不要）" : String(game.inputText.suffix(50)))
        .font(.system(size: 16, design: .monospaced))
        .foregroundColor(Color.theme.textPrimary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.theme.neonBlue.opacity(0.3), lineWidth: 1)
                )
        )
        .overlay(RomajiKeyboardInput(isEnabled: game.phase == .playing,
            onKey: game.processKey, onPause: game.togglePause))
    }

    private var keyboardGuide: some View {
        VStack(spacing: 4) {
            ForEach(["qwertyuiop-", "asdfghjkl'", "zxcvbnm"], id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(Array(row), id: \.self) { key in
                        Text(String(key).uppercased())
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .frame(width: 28, height: 25)
                            .background(game.expectedKey == String(key) ? Color.theme.neonBlue : Color.theme.cardBackground)
                            .foregroundColor(game.expectedKey == String(key) ? .white : Color.theme.textSecondary)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("次のキー：\(game.expectedKey)")
    }

    private var statsBar: some View {
        HStack(spacing: 28) {
            StatItem(icon: "speedometer", label: "WPM", value: String(format: "%.1f", game.wpm), color: Color.theme.neonBlue)
            StatItem(icon: "target", label: "正確率", value: String(format: "%.1f%%", game.totalAccuracy), color: Color.theme.correct)
            StatItem(icon: "xmark.circle", label: "ミス", value: "\(game.mistakes)", color: Color.theme.incorrect)
            StatItem(icon: "flame.fill", label: "コンボ", value: "\(game.streak)", color: .orange)
            StatItem(icon: "trophy.fill", label: "最高コンボ", value: "\(game.bestStreak)", color: Color.theme.neonYellow)
        }
    }

}

/// ふりがな付きの問題文。打ち終えた部分は色が変わる。
struct RubyText: View {
    let segments: [TextSegment]
    let completedKana: Int

    var body: some View {
        FlowLayout(spacing: 1) {
            ForEach(Array(segments.enumerated()), id: \.offset) { index, segment in
                VStack(spacing: 1) {
                    Text(segment.ruby ?? " ")
                        .font(.system(size: 11, weight: .medium))
                    Text(segment.text)
                        .font(.system(size: 22, weight: .semibold))
                }
                .fixedSize()
                .foregroundColor(isDone(index) ? Color.theme.correct : Color.theme.textPrimary)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(segments.map(\.text).joined())
    }

    private func isDone(_ index: Int) -> Bool {
        segments[...index].reduce(0) { $0 + $1.reading.count } <= completedKana
    }
}

struct StatItem: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.system(size: 14))
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.system(size: 10))
                    .foregroundColor(Color.theme.textSecondary)
                Text(value)
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.theme.textPrimary)
            }
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxX = max(maxX, x)
        }

        return (CGSize(width: maxX, height: y + rowHeight), positions)
    }
}
