import SwiftUI
import AppKit

struct GameOverView: View {
    @EnvironmentObject var game: GameManager
    @State private var copied = false
    @State private var rankScale: CGFloat = 0.6
    @State private var appeared = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                HStack(spacing: 30) {
                    Text(game.finalRank.rawValue)
                        .font(.system(size: 76, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(colors: [Color.theme.neonBlue, Color.theme.neonYellow], startPoint: .top, endPoint: .bottom))
                        .scaleEffect(rankScale)
                        .shadow(color: Color.theme.neonBlue.opacity(0.45), radius: 16)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(game.timedOut ? "タイムアップ" : "10問クリア！")
                            .font(.largeTitle.bold())
                        Text("\(game.difficulty.rawValue)・\(game.isPracticeSession ? "時間無制限" : "タイムアタック")・完了 \(game.completedQuestions)/10問")
                            .foregroundColor(Color.theme.textSecondary)
                        Text("\(game.score) pt")
                            .font(.system(size: 34, weight: .black, design: .monospaced))
                            .foregroundColor(Color.theme.neonYellow)
                        Text(game.isNewRecord ? "自己ベスト更新！" : "この条件のベスト：\(game.sessionHighScore) pt")
                            .font(.caption.bold()).foregroundColor(Color.theme.neonPink)
                    }
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 12)

                HStack(spacing: 12) {
                    Button("同じ10問でリトライ") { game.retrySameQuestions() }
                        .buttonStyle(.borderedProminent)
                        .keyboardShortcut(.return, modifiers: [])
                    Button("新しい10問") { game.startGame(difficulty: game.difficulty) }
                        .buttonStyle(.bordered)
                    if !game.lifetimeWeakKeys.isEmpty {
                        Button("苦手キーを練習") { game.startWeakKeyPractice() }
                            .buttonStyle(.bordered)
                    }
                    Button("メニュー") { game.returnToMenu() }
                        .buttonStyle(.bordered)
                    Button(copied ? "コピー済み" : "結果をコピー") { copyResult() }
                        .buttonStyle(.bordered)
                }

                HStack(spacing: 14) {
                    Image(systemName: "books.vertical.fill")
                        .font(.title2).foregroundColor(Color.theme.neonYellow)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(game.newCards.isEmpty ? "今回の新しいカードはありません" : "図鑑に新しいカードが\(game.newCards.count)枚入りました")
                            .font(.headline)
                        Text("これまでに \(game.collection.count()) / \(TriviaBank.items.count) 枚")
                            .font(.caption.monospacedDigit()).foregroundColor(Color.theme.textSecondary)
                    }
                    Spacer()
                    Button("図鑑を見る") { game.openCollection() }
                        .buttonStyle(.borderedProminent)
                    if game.dueCount > 0 {
                        Button("復習する") { game.startReview() }
                            .buttonStyle(.bordered)
                    }
                }
                .padding(18).background(Color.theme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                if !game.newCards.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(game.newCards) { card in
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("NEW")
                                        .font(.system(size: 10, weight: .black))
                                        .foregroundColor(Color.theme.neonYellow)
                                    Text("\(card.category.emoji) \(card.displayText)")
                                        .font(.caption.weight(.semibold))
                                        .lineLimit(2)
                                }
                                .padding(12)
                                .frame(width: 180, alignment: .leading)
                                .background(Color.theme.cardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.theme.neonYellow.opacity(0.45), lineWidth: 1)
                                )
                            }
                        }
                    }
                }

                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 22) {
                    FinalStat(icon: "speedometer", title: "WPM", value: String(format: "%.1f", game.wpm), color: Color.theme.neonBlue)
                    FinalStat(icon: "keyboard", title: "正解キー / 分", value: String(format: "%.0f", game.cpm), color: Color.theme.neonPurple)
                    FinalStat(icon: "target", title: "正確率", value: String(format: "%.1f%%", game.totalAccuracy), color: Color.theme.correct)
                    FinalStat(icon: "xmark.circle", title: "ミス数", value: "\(game.mistakes)", color: Color.theme.incorrect)
                    FinalStat(icon: "clock", title: "入力時間", value: String(format: "%.1f秒", game.elapsed), color: Color.theme.neonBlue)
                    FinalStat(icon: "flame", title: "最高コンボ", value: "\(game.bestStreak)", color: Color.theme.neonPink)
                }
                .padding(22).background(Color.theme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                Text("WPMは正解5キーを1語として計算。一時停止・開始前の待ち時間は含みません。")
                    .font(.caption).foregroundColor(Color.theme.textSecondary)

                VStack(alignment: .leading, spacing: 10) {
                    Text("苦手キー（入力すべきキー別のミス数）").font(.headline)
                    if game.weakKeys.isEmpty {
                        Text("ミスなし！その調子です。")
                            .foregroundColor(Color.theme.correct)
                    } else {
                        HStack(spacing: 12) {
                            ForEach(Array(game.weakKeys.prefix(8)), id: \.key) { item in
                                Text("\(item.key.uppercased())：\(item.count)")
                                    .font(.system(.subheadline, design: .monospaced))
                                    .padding(10).background(Color.theme.cardBackground)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 12) {
                    Text("10問のふり返り").font(.headline)
                    Text("問題を開くと、解説を読んで「へぇ」を付けられます。")
                        .font(.caption).foregroundColor(Color.theme.textSecondary)
                    ForEach(Array(game.results.enumerated()), id: \.element.id) { index, result in
                        DisclosureGroup {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(result.trivia.explanation).font(.subheadline)
                                if game.collection.contains(result.trivia) {
                                    CardReactions(item: result.trivia)
                                }
                                Text(String(format: "%.1f秒 / %.1f WPM / ミス %d / %d pt", result.timeTaken, result.wpm, result.mistakes, result.score))
                                    .font(.caption.monospacedDigit()).foregroundColor(Color.theme.textSecondary)
                            }
                            .padding(.vertical, 10)
                        } label: {
                            HStack {
                                Text("\(index + 1). \(result.trivia.category.emoji) \(result.trivia.displayText)")
                                    .font(.subheadline)
                                Spacer()
                                Text(result.completed ? String(format: "%.0f%%", result.accuracy) : "未完了")
                                    .font(.caption.monospacedDigit())
                                    .foregroundColor(result.completed ? Color.theme.correct : Color.theme.incorrect)
                            }
                        }
                        .padding(12).background(Color.theme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
            .padding(30)
            .frame(maxWidth: 780)
            .frame(maxWidth: .infinity)
            .foregroundColor(Color.theme.textPrimary)
        }
        .onAppear {
            withAnimation(.spring(response: 0.46, dampingFraction: 0.62)) {
                rankScale = 1.0
                appeared = true
            }
        }
    }

    private func copyResult() {
        let text = String(format: "ZAYPING %@ %@ | %d/10問 | %d pt | %.1f WPM | 正確率 %.1f%% | ミス %d | %.1f秒",
            game.difficulty.rawValue, game.isPracticeSession ? "練習" : "タイムアタック",
            game.completedQuestions, game.score, game.wpm, game.totalAccuracy, game.mistakes, game.elapsed)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        copied = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            copied = false
        }
    }
}

struct FinalStat: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 20)).foregroundColor(color)
            Text(value).font(.system(size: 24, weight: .bold, design: .rounded)).foregroundColor(color)
            Text(title).font(.caption).foregroundColor(Color.theme.textSecondary)
        }
    }
}
