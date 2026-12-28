import SwiftUI

/// 集めた雑学カードを眺める図鑑
struct CollectionView: View {
    @EnvironmentObject var game: GameManager
    @State private var selected: TriviaItem?

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button { game.returnToMenu() } label: {
                    Label("ホーム（Esc）", systemImage: "chevron.left")
                }
                .buttonStyle(.bordered)
                .keyboardShortcut(.cancelAction)
                Spacer()
                Text("雑学図鑑").font(.title2.bold())
                Spacer()
                Text("\(game.collection.count()) / \(TriviaBank.items.count) 枚")
                    .font(.headline.monospacedDigit())
                    .foregroundColor(Color.theme.neonYellow)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterButton("すべて", .all)
                    filterButton("⭐️ お気に入り", .favorites)
                    filterButton("🔁 復習どき", .due)
                    ForEach(TriviaCategory.allCases) { category in
                        filterButton("\(category.emoji) \(category.rawValue)", .category(category))
                    }
                }
            }

            if game.filteredCards.isEmpty {
                Spacer()
                emptyState
                Spacer()
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 230), spacing: 12)], spacing: 12) {
                        ForEach(game.filteredCards) { item in
                            card(item)
                        }
                    }
                    .padding(.bottom, 12)
                }
            }
        }
        .foregroundColor(Color.theme.textPrimary)
        .padding(24)
        .frame(maxWidth: 1100)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(item: $selected) { item in
            CardDetailView(item: item).environmentObject(game)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: emptyIcon)
                .font(.system(size: 36))
                .foregroundColor(Color.theme.neonBlue)
            Text(emptyMessage)
                .foregroundColor(Color.theme.textSecondary)
                .multilineTextAlignment(.center)
            if game.collectionFilter == .due || game.collectionFilter == .favorites {
                Button("図鑑をすべて見る") { game.collectionFilter = .all }
                    .buttonStyle(.borderedProminent)
            }
            Button("ホームで雑学を集める") { game.returnToMenu() }
                .buttonStyle(.bordered)
        }
        .frame(maxWidth: 420)
    }

    private var emptyIcon: String {
        switch game.collectionFilter {
        case .due: return "clock"
        case .favorites: return "star"
        default: return "books.vertical"
        }
    }

    private var emptyMessage: String {
        switch game.collectionFilter {
        case .due:
            return "今、復習するカードはありません。集めたカードは1日後から、間隔をあけてまた出ます。"
        case .favorites:
            return "お気に入りはまだありません。カードを開いて星を押すと入ります。"
        case .category(let category):
            return "\(category.rawValue)のカードはまだありません。"
        case .all:
            return "まだカードがありません。ホームから10問打つと、図鑑に入ります。"
        }
    }

    private func filterButton(_ title: String, _ filter: CollectionFilter) -> some View {
        let isSelected = game.collectionFilter == filter
        return Button { game.collectionFilter = filter } label: {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 12).padding(.vertical, 7)
                .background(isSelected ? Color.theme.neonPurple.opacity(0.5) : Color.theme.cardBackground)
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(isSelected ? Color.theme.neonPurple : Color.clear, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private func card(_ item: TriviaItem) -> some View {
        if let record = game.collection.records[item.id] {
            Button { selected = item } label: {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(item.category.emoji)
                        Spacer()
                        if record.rating > 0 {
                            Text(String(repeating: "💡", count: record.rating)).font(.caption)
                        }
                        if record.isFavorite {
                            Image(systemName: "star.fill").foregroundColor(Color.theme.neonYellow)
                        }
                    }
                    Text(item.displayText)
                        .font(.headline)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Spacer(minLength: 0)
                    if game.collection.isDue(item, at: Date()) {
                        Text("復習どき")
                            .font(.caption2.bold())
                            .foregroundColor(Color.theme.neonYellow)
                    }
                }
                .padding(14)
                .frame(height: 128)
                .background(Color.theme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.theme.neonBlue.opacity(0.5), lineWidth: 1))
            }
            .buttonStyle(.plain)
        } else {
            VStack(spacing: 8) {
                Text("？").font(.system(size: 30, weight: .black, design: .rounded))
                Text("\(item.category.rawValue)・\(item.difficulty.rawValue)").font(.caption)
            }
            .foregroundColor(Color.theme.textSecondary)
            .frame(maxWidth: .infinity)
            .frame(height: 128)
            .background(Color.theme.cardBackground.opacity(0.45))
            .overlay(RoundedRectangle(cornerRadius: 12)
                .stroke(Color.theme.textSecondary.opacity(0.4), style: StrokeStyle(lineWidth: 1, dash: [5])))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("未収集。\(item.category.rawValue)、\(item.difficulty.rawValue)")
        }
    }
}

struct CardDetailView: View {
    @EnvironmentObject var game: GameManager
    @Environment(\.dismiss) private var dismiss
    let item: TriviaItem

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("\(item.category.emoji) \(item.category.rawValue)・\(item.difficulty.rawValue)")
                .font(.caption.bold()).foregroundColor(Color.theme.neonPurple)
            RubyText(segments: item.segments, completedKana: 0)
            Text(item.explanation)
                .fixedSize(horizontal: false, vertical: true)
            if let url = URL(string: item.source.url) {
                Link(destination: url) {
                    Label("参考：\(item.source.name)", systemImage: "arrow.up.right.square")
                }
                .font(.caption)
                .help("ブラウザで開きます")
            } else {
                Text("参考：\(item.source.name)")
                    .font(.caption)
                    .foregroundColor(Color.theme.textSecondary)
            }
            CardReactions(item: item)
            if let record = game.collection.records[item.id] {
                Text("\(record.collectedAt.formatted(date: .long, time: .omitted)) に入手・\(record.timesTyped)回打ちました")
                    .font(.caption).foregroundColor(Color.theme.textSecondary)
            }
            HStack {
                Spacer()
                Button("閉じる") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(.borderedProminent)
            }
        }
        .foregroundColor(Color.theme.textPrimary)
        .padding(26)
        .frame(width: 520)
        .background(Color.theme.background)
        .preferredColorScheme(.dark)
    }
}

/// 「へぇ」の3段階評価とお気に入り
struct CardReactions: View {
    @EnvironmentObject var game: GameManager
    let item: TriviaItem

    var body: some View {
        let record = game.collection.records[item.id]
        HStack(spacing: 6) {
            Text("へぇ").font(.subheadline.bold())
            ForEach(1...3, id: \.self) { level in
                Button { game.rate(item, level) } label: {
                    Image(systemName: level <= (record?.rating ?? 0) ? "lightbulb.fill" : "lightbulb")
                        .foregroundColor(Color.theme.neonYellow)
                        .scaleEffect(level <= (record?.rating ?? 0) ? 1.08 : 1.0)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("へぇ \(level)")
            }
            Button { game.toggleFavorite(item) } label: {
                Image(systemName: record?.isFavorite == true ? "star.fill" : "star")
                    .foregroundColor(Color.theme.neonYellow)
                    .scaleEffect(record?.isFavorite == true ? 1.12 : 1.0)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(record?.isFavorite == true ? "お気に入りから外す" : "お気に入りに入れる")
            .padding(.leading, 14)
        }
        .font(.title3)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: record?.rating)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: record?.isFavorite)
    }
}
