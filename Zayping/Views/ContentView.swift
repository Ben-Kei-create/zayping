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
                        insertion: .opacity.combined(with: .scale(scale: 0.95)),
                        removal: .opacity
                    ))

            case .collection:
                CollectionView()
                    .transition(.opacity)

            case .countdown(let count):
                CountdownOverlay(count: count)
                    .transition(.opacity)

            case .playing, .paused:
                GamePlayView()
                    .transition(.opacity)

            case .gameOver:
                GameOverView()
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.8).combined(with: .opacity),
                        removal: .opacity
                    ))
            }
        }
        .accessibilityHidden(game.phase == .paused)
        .animation(.easeInOut(duration: 0.2), value: game.phase)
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
            Color.theme.background.opacity(0.97)
            VStack(spacing: 24) {
                Image(systemName: "pause.circle.fill")
                    .font(.system(size: 48)).foregroundColor(Color.theme.neonBlue)
                Text("一時停止").font(.largeTitle.bold())
                Text("計測は停止中です。再開すると続きから入力できます。")
                    .foregroundColor(Color.theme.textSecondary)
                Button("続ける（Esc）") { game.resume() }
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut(.escape, modifiers: [])
                Button("同じ10問でやり直す") { game.retrySameQuestions() }
                    .keyboardShortcut("r", modifiers: .command)
                Button("メニューに戻る") { game.returnToMenu() }
            }
            .foregroundColor(Color.theme.textPrimary)
        }
    }
}

struct CountdownOverlay: View {
    let count: Int
    @State private var scale: CGFloat = 2.0
    @State private var opacity: Double = 0.0

    var body: some View {
        Text("\(count)")
            .font(.system(size: 120, weight: .black, design: .rounded))
            .foregroundStyle(
                LinearGradient(
                    colors: [Color.theme.neonBlue, Color.theme.neonPurple],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .shadow(color: Color.theme.neonBlue.opacity(0.5), radius: 20)
            .scaleEffect(scale)
            .opacity(opacity)
            .onAppear {
                scale = 2.0
                opacity = 0
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                    scale = 1.0
                    opacity = 1.0
                }
            }
            .onChange(of: count) { _, _ in
                scale = 2.0
                opacity = 0
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                    scale = 1.0
                    opacity = 1.0
                }
            }
    }
}
