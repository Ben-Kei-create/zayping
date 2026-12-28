import Foundation

/// 図鑑に入ったカード1枚の記録
struct CardRecord: Codable, Equatable {
    var collectedAt: Date
    var timesTyped: Int
    var reviewStage: Int
    var nextReview: Date
    /// 「へぇ」の度合い(0は未評価、1〜3)
    var rating: Int
    var isFavorite: Bool
}

enum CollectionFilter: Hashable {
    case all
    case due
    case favorites
    case category(TriviaCategory)
}

/// 打ち切った雑学を集める図鑑。記録はこのMacの中だけに保存する。
struct TriviaCollection {
    private static let storageKey = "collection.v1"
    private static let backupKey = "collection.v1.backup"
    /// 復習までの日数。復習するたびに間隔を広げる。
    static let reviewDays = [1, 3, 7, 14, 30]

    private(set) var records: [String: CardRecord]

    init(defaults: UserDefaults) {
        records = Self.load(from: defaults)
    }

    func save(to defaults: UserDefaults) {
        guard let data = try? JSONEncoder().encode(records) else { return }
        if let previous = defaults.data(forKey: Self.storageKey), previous != data,
           (try? JSONDecoder().decode([String: CardRecord].self, from: previous)) != nil {
            defaults.set(previous, forKey: Self.backupKey)
        }
        defaults.set(data, forKey: Self.storageKey)
        defaults.set(data, forKey: Self.backupKey)
    }

    private static func load(from defaults: UserDefaults) -> [String: CardRecord] {
        if let data = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([String: CardRecord].self, from: data) {
            return decoded
        }
        if let backup = defaults.data(forKey: backupKey),
           let decoded = try? JSONDecoder().decode([String: CardRecord].self, from: backup) {
            defaults.set(backup, forKey: storageKey)
            return decoded
        }
        return [:]
    }

    func contains(_ item: TriviaItem) -> Bool { records[item.id] != nil }

    func isDue(_ item: TriviaItem, at date: Date) -> Bool {
        records[item.id].map { $0.nextReview <= date } ?? false
    }

    func count(in category: TriviaCategory? = nil) -> Int {
        TriviaBank.items.filter { (category == nil || $0.category == category) && contains($0) }.count
    }

    func items(matching filter: CollectionFilter, at date: Date) -> [TriviaItem] {
        TriviaBank.items.filter { item in
            switch filter {
            case .all: return true
            case .due: return isDue(item, at: date)
            case .favorites: return records[item.id]?.isFavorite == true
            case .category(let category): return item.category == category
            }
        }
    }

    /// 打ち切った雑学を記録し、初めてのカードなら true を返す。
    mutating func recordCompletion(of item: TriviaItem, at date: Date) -> Bool {
        guard var record = records[item.id] else {
            records[item.id] = CardRecord(collectedAt: date, timesTyped: 1, reviewStage: 0,
                                          nextReview: Self.reviewDate(stage: 0, from: date),
                                          rating: 0, isFavorite: false)
            return true
        }
        record.timesTyped += 1
        if record.nextReview <= date {
            record.reviewStage = min(record.reviewStage + 1, Self.reviewDays.count - 1)
            record.nextReview = Self.reviewDate(stage: record.reviewStage, from: date)
        }
        records[item.id] = record
        return false
    }

    /// 同じ評価をもう一度選ぶと取り消す。
    mutating func rate(_ item: TriviaItem, _ rating: Int) {
        guard let current = records[item.id]?.rating else { return }
        records[item.id]?.rating = current == rating ? 0 : rating
    }

    mutating func toggleFavorite(_ item: TriviaItem) {
        records[item.id]?.isFavorite.toggle()
    }

    /// 通常プレイの出題。復習どきのカードを最大3枚混ぜ、残りは未収集を優先する。
    func sessionItems(from pool: [TriviaItem], count: Int, at date: Date) -> [TriviaItem] {
        let shuffled = pool.shuffled()
        let due = Array(shuffled.filter { isDue($0, at: date) }.prefix(3))
        let dueIDs = Set(due.map(\.id))
        let others = shuffled.filter { !dueIDs.contains($0.id) }
        let ordered = due + others.filter { !contains($0) } + others.filter { contains($0) }
        return ordered.prefix(count).shuffled()
    }

    /// 復習の出題。期限の早いカードから選び、足りなければ未収集で補う。
    func reviewItems(count: Int) -> [TriviaItem] {
        let collected = TriviaBank.items.filter(contains).sorted {
            (records[$0.id]?.nextReview ?? .distantFuture) < (records[$1.id]?.nextReview ?? .distantFuture)
        }
        return Array((collected + TriviaBank.items.filter { !contains($0) }.shuffled()).prefix(count))
    }

    private static func reviewDate(stage: Int, from date: Date) -> Date {
        date.addingTimeInterval(Double(reviewDays[stage]) * 24 * 60 * 60)
    }
}
