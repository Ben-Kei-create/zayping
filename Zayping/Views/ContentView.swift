import SwiftUI

struct ContentView: View {
    @EnvironmentObject var game: GameManager

    var body: some View {
        ZStack {
            AnimatedBackground()

            switch game.phase {
            case .menu:
                HomeView()
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.96)).combined(with: .offset(y: 8)),
                        removal: .opacity.combined(with: .scale(scale: 1.02))
                    ))

            case .collection:
                CollectionView()
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .trailing)),
                        removal: .opacity.combined(with: .move(edge: .leading))
                    ))

            case .countdown(let count):
                CountdownOverlay(count: count)
                    .transition(.opacity)

            case .playing, .paused:
                GamePlayView()
                    .transition(.opacity.combined(with: .scale(scale: 0.985)))

            case .gameOver:
                GameOverView()
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.86).combined(with: .opacity),
                        removal: .opacity
                    ))
            }
        }
        .preferredColorScheme(.dark)
        .accessibilityHidden(game.phase == .paused)
        .animation(.spring(response: 0.38, dampingFraction: 0.86), value: game.phase)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification)) { _ in
            game.pause()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didResignKeyNotification)) { _ in
            game.pause()
        }
        .onExitCommand { game.togglePause() }
        .overlay {
            if game.phase == .paused { pauseOverlay }
        }
    }

    private var pauseOverlay: some View {
        ZStack {
            Color.theme.background.opacity(0.94)
            VStack(spacing: 22) {
                Image(systemName: "pause.circle.fill")
                    .font(.system(size: 52))
                    .foregroundColor(Color.theme.neonBlue)
                    .shadow(color: Color.theme.neonBlue.opacity(0.45), radius: 16)
                Text("一時停止").font(.largeTitle.bold())
                Text("計測は停止中です。再開すると続きから入力できます。")
                    .foregroundColor(Color.theme.textSecondary)
                Button("続ける（Esc）") { game.resume() }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .keyboardShortcut(.escape, modifiers: [])
                HStack(spacing: 12) {
                    Button("同じ10問でやり直す") { game.retrySameQuestions() }
                        .keyboardShortcut("r", modifiers: .command)
                    Button("メニューに戻る") { game.returnToMenu() }
                }
                .buttonStyle(.bordered)
            }
            .padding(36)
            .background(Color.theme.cardBackground.opacity(0.96))
            .clipShape(RoundedRectangle(cornerRadius: 22))
            .overlay(
                RoundedRectangle(cornerRadius: 22)
                    .stroke(Color.theme.neonBlue.opacity(0.28), lineWidth: 1)
            )
            .foregroundColor(Color.theme.textPrimary)
        }
        .transition(.opacity)
    }
}

struct CountdownOverlay: View {
    let count: Int
    @State private var scale: CGFloat = 2.0
    @State private var opacity: Double = 0.0

    var body: some View {
        VStack(spacing: 10) {
            Text("\(count)")
                .font(.system(size: 128, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.theme.neonBlue, Color.theme.neonYellow],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: Color.theme.neonBlue.opacity(0.55), radius: 22)
            Text("ローマ字で打って、雑学を集めよう")
                .font(.headline)
                .foregroundColor(Color.theme.textSecondary)
        }
        .scaleEffect(scale)
        .opacity(opacity)
        .onAppear { animateIn() }
        .onChange(of: count) { _, _ in animateIn() }
        .accessibilityLabel("開始まで \(count)")
    }

    private func animateIn() {
        scale = 1.8
        opacity = 0
        withAnimation(.spring(response: 0.38, dampingFraction: 0.58)) {
            scale = 1.0
            opacity = 1.0
        }
    }
}
