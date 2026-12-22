import SwiftUI

struct HomeView: View {
    @EnvironmentObject var game: GameManager

    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 12)
            VStack(spacing: 10) {
                Text("ZAYPING")
                    .font(.system(size: 56, weight: .black, design: .rounded))
                    .foregroundStyle(LinearGradient(colors: [Color.theme.neonBlue, Color.theme.neonPurple, Color.theme.neonPink], startPoint: .leading, endPoint: .trailing))
                Text("雑学 × ローマ字タイピング")
                    .font(.title3.weight(.semibold))
                Text("10問連続。途中で止まらず、最後にまとめて結果をチェック。")
                    .foregroundColor(Color.theme.textSecondary)
            }

            HStack(spacing: 12) {
                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    Button { game.difficulty = difficulty } label: {
                        VStack(spacing: 6) {
                            Text(difficulty.rawValue).font(.headline)
                            Text(game.practiceMode ? "10問・時間無制限" : "10問・全体\(Int(difficulty.timeLimit))秒")
                                .font(.caption)
                        }
                        .padding(.horizontal, 22).padding(.vertical, 14)
                        .background(game.difficulty == difficulty ? Color.theme.neonPurple.opacity(0.3) : Color.theme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12)
                            .stroke(game.difficulty == difficulty ? Color.theme.neonPurple : .clear, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                }
            }

            VStack(spacing: 12) {
                Toggle("じっくり練習（時間無制限）", isOn: $game.practiceMode)
                HStack(spacing: 30) {
                    Toggle("効果音", isOn: $game.soundEnabled)
                    Toggle("キーボードガイド", isOn: $game.keyboardVisible)
                    Toggle("プレイ中の解説", isOn: $game.detailsVisible)
                }
            }
            .toggleStyle(.switch)
            .frame(maxWidth: 560)

            Button { game.startGame(difficulty: game.difficulty) } label: {
                Label("10問スタート", systemImage: "keyboard.fill")
                    .font(.title3.bold()).padding(.horizontal, 40).padding(.vertical, 16)
                    .background(LinearGradient(colors: [Color.theme.neonBlue, Color.theme.neonPurple], startPoint: .leading, endPoint: .trailing))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.space, modifiers: [])

            Text("この難易度・モードのベスト：\(game.highScore) pt")
                .font(.subheadline.monospacedDigit()).foregroundColor(Color.theme.neonYellow)

            if !game.lifetimeWeakKeys.isEmpty {
                Button {
                    game.startWeakKeyPractice()
                } label: {
                    Label("苦手キーを重点練習", systemImage: "scope")
                }
                .buttonStyle(.bordered)
                Text("過去のミスをもとに、苦手なキーを多く含む10問を選びます。")
                    .font(.caption).foregroundColor(Color.theme.textSecondary)
            }

            VStack(spacing: 6) {
                Text("Space：スタート   /   Esc：一時停止・再開")
                Text("し = shi / si　ち = chi / ti　ん = nn　長音 = -")
                Text("英字キーをそのまま入力。ミスしたら同じ位置から打ち直せます。")
            }
            .font(.caption).foregroundColor(Color.theme.textSecondary)
            Spacer(minLength: 12)
        }
        .foregroundColor(Color.theme.textPrimary)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
