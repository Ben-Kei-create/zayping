import SwiftUI

/// 問題文の1単位。漢字の上にはふりがなを付ける。
struct CharacterCell: View {
    let segment: TextSegment
    let status: SegmentStatus

    var body: some View {
        VStack(spacing: 2) {
            Text(segment.ruby ?? " ")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .opacity(0.85)

            Text(segment.text)
                .font(.system(size: 34, weight: .bold, design: .rounded))

            Capsule()
                .fill(isActive ? color : Color.clear)
                .frame(height: 3)
        }
        .foregroundColor(color)
        .fixedSize()
        .animation(.easeOut(duration: 0.12), value: status)
    }

    private var isActive: Bool {
        status == .current || status == .incorrect
    }

    private var color: Color {
        switch status {
        case .pending: return Color.theme.textPrimary
        case .current: return Color.theme.currentHighlight
        case .correct: return Color.theme.correct.opacity(0.7)
        case .incorrect: return Color.theme.incorrect
        }
    }
}

/// ふりがな付きの問題文と、打つローマ字の案内
struct TypingPrompt: View {
    let segments: [TextSegment]
    let typer: RomajiTyper
    let isMissing: Bool

    var body: some View {
        VStack(spacing: 28) {
            FlowLayout(spacing: 2) {
                ForEach(Array(segments.enumerated()), id: \.offset) { index, segment in
                    CharacterCell(segment: segment, status: status(at: index))
                }
            }
            .frame(maxWidth: 760)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(segments.map(\.text).joined())

            (Text(typer.typed).foregroundColor(Color.theme.correct.opacity(0.6))
                + Text(String(typer.guide.prefix(1)))
                    .foregroundColor(isMissing ? Color.theme.incorrect : Color.theme.currentHighlight)
                    .underline()
                + Text(String(typer.guide.dropFirst())).foregroundColor(Color.theme.textSecondary))
                .font(.system(size: 22, weight: .semibold, design: .monospaced))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 760)
                .accessibilityLabel("次に打つキー")
                .accessibilityValue(String(typer.guide.prefix(1)))
        }
    }

    private func status(at index: Int) -> SegmentStatus {
        let start = segments[..<index].reduce(0) { $0 + $1.reading.count }
        let end = start + segments[index].reading.count
        let completed = typer.completedKana
        if completed >= end { return .correct }
        if completed < start { return .pending }
        return isMissing ? .incorrect : .current
    }
}
