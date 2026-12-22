import AppKit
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

            case .countdown(let count):
                CountdownOverlay(count: count)
                    .transition(.opacity)

            case .playing:
                GamePlayView()
                    .transition(.opacity)

            case .paused:
                PauseView()
                    .transition(.opacity)

            case .roundResult:
                RoundResultView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .opacity
                    ))

            case .gameOver:
                GameOverView()
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.8).combined(with: .opacity),
                        removal: .opacity
                    ))
            }
        }
        .animation(.easeInOut(duration: 0.4), value: game.phase)
        .background(KeyMonitor(onKey: game.handleKey))
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification)) { _ in
            game.pause()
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

/// 一時停止中は問題文を隠し、止めて先読みできないようにする。
struct PauseView: View {
    @EnvironmentObject var game: GameManager

    var body: some View {
        VStack(spacing: 24) {
            Text("一時停止中")
                .font(.system(size: 36, weight: .black, design: .rounded))
                .foregroundColor(Color.theme.textPrimary)

            Button {
                game.resume()
            } label: {
                Text("再開する(Enter)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 36)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color.theme.neonBlue, Color.theme.neonPurple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
            }
            .buttonStyle(.plain)

            Button {
                game.returnToMenu()
            } label: {
                Text("やめてメニューに戻る")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color.theme.textSecondary)
                    .padding(8)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// ウインドウへのキー入力を、日本語入力に渡る前に直接受け取る。
struct KeyMonitor: NSViewRepresentable {
    let onKey: (GameKey) -> Bool

    func makeNSView(context: Context) -> MonitorView {
        let view = MonitorView()
        view.onKey = onKey
        return view
    }

    func updateNSView(_ view: MonitorView, context: Context) {
        view.onKey = onKey
    }

    static func dismantleNSView(_ view: MonitorView, coordinator: ()) {
        view.stop()
    }

    final class MonitorView: NSView {
        var onKey: ((GameKey) -> Bool)?
        private var monitor: Any?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            stop()
            guard window != nil else { return }
            monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                guard let self = self, event.window === self.window,
                      event.modifierFlags.isDisjoint(with: [.command, .control, .option]),
                      let key = Self.gameKey(for: event) else {
                    return event
                }
                // 押しっぱなしの連続入力は無視する
                if event.isARepeat { return nil }
                return self.onKey?(key) == true ? nil : event
            }
        }

        func stop() {
            if let monitor = monitor {
                NSEvent.removeMonitor(monitor)
            }
            monitor = nil
        }

        private static func gameKey(for event: NSEvent) -> GameKey? {
            switch event.keyCode {
            case 36, 76: return .enter
            case 53: return .escape
            case 123: return .left
            case 124: return .right
            default: break
            }
            if let character = event.characters?.first, character.isASCII {
                let isPrintable = (0x20...0x7E).contains(character.asciiValue ?? 0)
                return isPrintable ? .character(character) : nil
            }
            // かな入力などで英字が得られないときは、キーの位置から判断する
            return keyPositions[event.keyCode].map(GameKey.character)
        }

        private static let keyPositions: [UInt16: Character] = [
            0: "a", 1: "s", 2: "d", 3: "f", 4: "h", 5: "g", 6: "z", 7: "x", 8: "c", 9: "v",
            11: "b", 12: "q", 13: "w", 14: "e", 15: "r", 16: "y", 17: "t", 27: "-", 31: "o",
            32: "u", 34: "i", 35: "p", 37: "l", 38: "j", 40: "k", 45: "n", 46: "m",
        ]
    }
}
