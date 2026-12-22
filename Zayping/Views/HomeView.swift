import SwiftUI

struct HomeView: View {
    @EnvironmentObject var game: GameManager

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 6) {
                Text("ZAYPING")
                    .font(.system(size: 44, weight: .black, design: .rounded))
                    .foregroundStyle(LinearGradient(colors: [Color.theme.neonBlue, Color.theme.neonPurple, Color.theme.neonPink], startPoint: .leading, endPoint: .trailing))
                Text("打って集める、雑学図鑑。")
                    .font(.title3.weight(.semibold))
            }

            HStack(alignment: .top, spacing: 20) {
                collectionPanel
                playPanel.frame(width: 370)
            }
            .frame(maxWidth: 960)

            Text("Space：スタート   /   Esc：一時停止・再開   /   英字キーをそのまま入力（ん = nn　長音 = -）")
                .font(.caption).foregroundColor(Color.theme.textSecondary)
        }
        .foregroundColor(Color.theme.textPrimary)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var collectionPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Label("わたしの図鑑", systemImage: "books.vertical.fill").font(.headline)
                Spacer()
                Text("\(game.collection.count())")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundColor(Color.theme.neonYellow)
                Text("/ \(TriviaBank.items.count) 枚")
                    .foregroundColor(Color.theme.textSecondary)
            }
            ProgressView(value: Double(game.collection.count()), total: Double(TriviaBank.items.count))
                .tint(Color.theme.neonYellow)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 2), spacing: 10) {
                ForEach(TriviaCategory.allCases) { category in
                    categoryButton(category)
                }
            }

            HStack(spacing: 10) {
                Button { game.openCollection() } label: {
                    Label("図鑑を開く", systemImage: "book.fill").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

                Button { game.startReview() } label: {
                    Label(game.dueCount > 0 ? "復習する（\(game.dueCount)枚）" : "今日の復習はなし", systemImage: "arrow.clockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(game.dueCount == 0)
            }
            .controlSize(.large)
        }
        .padding(18)
        .background(Color.theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func categoryButton(_ category: TriviaCategory) -> some View {
        let total = TriviaBank.items.filter { $0.category == category }.count
        let count = game.collection.count(in: category)
        return Button { game.openCollection(.category(category)) } label: {
            HStack(spacing: 8) {
                Text(category.emoji).font(.title3)
                Text(category.rawValue).font(.subheadline.weight(.semibold))
                Spacer()
                if count == total {
                    Image(systemName: "checkmark.seal.fill").foregroundColor(Color.theme.neonYellow)
                }
                Text("\(count)/\(total)")
                    .font(.caption.monospacedDigit())
                    .foregroundColor(Color.theme.textSecondary)
            }
            .padding(.horizontal, 12).padding(.vertical, 10)
            .background(Color.theme.background)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(category.rawValue)、\(total)枚中\(count)枚")
    }

    private var playPanel: some View {
        VStack(spacing: 14) {
            Button { game.startGame(difficulty: game.difficulty) } label: {
                Label("新しい雑学を集める", systemImage: "keyboard.fill")
                    .font(.title3.bold()).frame(maxWidth: .infinity).padding(.vertical, 16)
                    .background(LinearGradient(colors: [Color.theme.neonBlue, Color.theme.neonPurple], startPoint: .leading, endPoint: .trailing))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.space, modifiers: [])

            HStack(spacing: 8) {
                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    Button { game.difficulty = difficulty } label: {
                        VStack(spacing: 4) {
                            Text(difficulty.rawValue).font(.subheadline.bold())
                            Text(game.practiceMode ? "10問・無制限" : "10問・\(Int(difficulty.timeLimit))秒")
                                .font(.caption2)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 10)
                        .background(game.difficulty == difficulty ? Color.theme.neonPurple.opacity(0.3) : Color.theme.background)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10)
                            .stroke(game.difficulty == difficulty ? Color.theme.neonPurple : .clear, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                }
            }

            Text("この条件のベスト：\(game.highScore) pt")
                .font(.caption.monospacedDigit()).foregroundColor(Color.theme.neonYellow)

            VStack(spacing: 8) {
                settingToggle("じっくり練習（時間無制限）", isOn: $game.practiceMode)
                settingToggle("プレイ中の解説", isOn: $game.detailsVisible)
                settingToggle("キーボードガイド", isOn: $game.keyboardVisible)
                settingToggle("効果音", isOn: $game.soundEnabled)
            }

            if !game.lifetimeWeakKeys.isEmpty {
                Button { game.startWeakKeyPractice() } label: {
                    Label("苦手キーを重点練習", systemImage: "scope").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .help("過去のミスをもとに、苦手なキーを多く含む10問を選びます。")
            }
        }
        .padding(18)
        .background(Color.theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func settingToggle(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(title).font(.subheadline).frame(maxWidth: .infinity, alignment: .leading)
        }
        .toggleStyle(.switch)
        .controlSize(.small)
    }
}
