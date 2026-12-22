import Foundation

enum TriviaCategory: String, CaseIterable, Codable, Identifiable {
    case animals = "動物"
    case science = "科学"
    case history = "歴史"
    case food = "食べ物"
    case body = "人体"
    case space = "宇宙"
    case language = "言葉"
    case random = "雑学"

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .animals: return "🐙"
        case .science: return "🔬"
        case .history: return "📜"
        case .food: return "🍯"
        case .body: return "🧠"
        case .space: return "🚀"
        case .language: return "📝"
        case .random: return "💡"
        }
    }
}

enum Difficulty: String, CaseIterable, Codable {
    case easy = "かんたん"
    case normal = "ふつう"
    case hard = "むずかしい"

    var timeLimit: TimeInterval {
        switch self {
        case .easy: return 60
        case .normal: return 40
        case .hard: return 25
        }
    }

    var roundCount: Int {
        switch self {
        case .easy: return 5
        case .normal: return 8
        case .hard: return 10
        }
    }
}

/// 問題文の表示単位。漢字のまとまりは1つ、かなは1文字ずつに分ける。
struct TextSegment: Equatable {
    let text: String
    /// 入力するかな
    let reading: String

    /// ふりがなが必要なときだけ返す
    var ruby: String? { text == reading ? nil : reading }

    /// 「{漢字|かんじ}とかな」形式の文字列を分解する。
    static func parse(_ source: String) -> [TextSegment] {
        var segments: [TextSegment] = []
        var rest = Substring(source)
        while let first = rest.first {
            if first == "{", let close = rest.firstIndex(of: "}") {
                let parts = rest[rest.index(after: rest.startIndex)..<close].split(separator: "|")
                if parts.count == 2 {
                    segments.append(TextSegment(text: String(parts[0]), reading: String(parts[1])))
                }
                rest = rest[rest.index(after: close)...]
            } else {
                segments.append(TextSegment(text: String(first), reading: String(first)))
                rest = rest.dropFirst()
            }
        }
        return segments
    }
}

struct TriviaItem: Identifiable {
    let id = UUID()
    let category: TriviaCategory
    let segments: [TextSegment]
    let explanation: String
    let difficulty: Difficulty

    init(category: TriviaCategory, text: String, explanation: String, difficulty: Difficulty) {
        self.category = category
        self.segments = TextSegment.parse(text)
        self.explanation = explanation
        self.difficulty = difficulty
    }

    var displayText: String { segments.map(\.text).joined() }
    var reading: String { segments.map(\.reading).joined() }
}

enum SegmentStatus {
    case pending
    case current
    case correct
    case incorrect
}

struct RoundResult: Identifiable {
    let id = UUID()
    let trivia: TriviaItem
    /// 正しく打ったキーの数
    let correctKeys: Int
    /// 打ったキーの総数
    let totalKeys: Int
    let timeTaken: TimeInterval
    let maxStreak: Int
    /// 問題文のうち打ち終えた割合(0〜1)
    let progress: Double
    /// ボーナスを含む、このラウンドで得たスコア
    let score: Int

    var isCompleted: Bool { progress >= 1 }

    var accuracy: Double {
        totalKeys == 0 ? 0 : Double(correctKeys) / Double(totalKeys) * 100
    }
}

enum GamePhase: Equatable {
    case menu
    case countdown(Int)
    case playing
    case paused
    case roundResult
    case gameOver
}

enum Rank: String {
    case s = "S"
    case a = "A"
    case b = "B"
    case c = "C"
    case d = "D"

    var color: String {
        switch self {
        case .s: return "rankS"
        case .a: return "rankA"
        case .b: return "rankB"
        case .c: return "rankC"
        case .d: return "rankD"
        }
    }

    /// 打ち切った割合・正確さ・速さのすべてを満たしたときだけ上位になる。
    static func from(progress: Double, accuracy: Double, keysPerMinute: Double) -> Rank {
        if progress >= 1 && accuracy >= 95 && keysPerMinute >= 240 { return .s }
        if progress >= 0.9 && accuracy >= 90 && keysPerMinute >= 160 { return .a }
        if progress >= 0.7 && accuracy >= 80 && keysPerMinute >= 90 { return .b }
        if progress >= 0.4 && accuracy >= 60 { return .c }
        return .d
    }
}

/// かなをローマ字で打つときの判定。「し」の si / shi のような表記ゆれをすべて受け付ける。
struct RomajiTyper {
    /// index 番目のかなを入力中で、残り remaining を打てば next へ進む
    private struct Candidate: Hashable {
        let index: Int
        let remaining: String
        let next: Int
    }

    private let kana: [Character]
    private var candidates: [Candidate]
    private(set) var typed = ""

    init(reading: String) {
        kana = reading.map(Self.hiragana)
        candidates = []
        candidates = options(at: 0)
    }

    var kanaCount: Int { kana.count }

    /// 打ち終えたかなの数
    var completedKana: Int { candidates.first?.index ?? kana.count }

    var isComplete: Bool { candidates.isEmpty }

    /// これから打つローマ字の案内。打ち始めた表記に合わせて変わる。
    var guide: String {
        guard let current = candidates.first else { return "" }
        var text = current.remaining
        var index = current.next
        while let option = options(at: index).first {
            text += option.remaining
            index = option.next
        }
        return text
    }

    /// 1打鍵を判定する。誤りなら状態を変えずに false を返す。
    mutating func type(_ key: Character) -> Bool {
        var advanced: [Candidate] = []
        var finished = false
        for candidate in candidates where candidate.remaining.first == key {
            let rest = String(candidate.remaining.dropFirst())
            if !rest.isEmpty {
                advanced.append(Candidate(index: candidate.index, remaining: rest, next: candidate.next))
            } else if candidate.next >= kana.count {
                finished = true
            } else {
                advanced += options(at: candidate.next)
            }
        }
        guard finished || !advanced.isEmpty else { return false }

        typed.append(key)
        var seen = Set<Candidate>()
        candidates = finished ? [] : advanced.filter { seen.insert($0).inserted }
        return true
    }

    /// index から始まる打ち方の一覧。先頭が案内に使う標準の表記。
    private func options(at index: Int) -> [Candidate] {
        guard index < kana.count else { return [] }
        var result: [Candidate] = []

        func add(_ spellings: [String], length: Int) {
            result += spellings.map { Candidate(index: index, remaining: $0, next: index + length) }
        }

        if index + 1 < kana.count, let pair = Self.table[String(kana[index...(index + 1)])] {
            add(pair, length: 2)
        }

        switch kana[index] {
        case "ん":
            if let next = options(at: index + 1).first?.remaining.first, !"aiueony".contains(next) {
                add(["n"], length: 1)
            }
            add(["nn", "n'", "xn"], length: 1)
        case "っ":
            for option in options(at: index + 1) {
                guard let first = option.remaining.first, !"aiueon-".contains(first) else { continue }
                result.append(Candidate(index: index, remaining: String(first) + option.remaining, next: option.next))
                if option.remaining.hasPrefix("ch") {
                    result.append(Candidate(index: index, remaining: "t" + option.remaining, next: option.next))
                }
            }
            add(["xtu", "ltu", "xtsu", "ltsu"], length: 1)
        default:
            add(Self.table[String(kana[index])] ?? [], length: 1)
        }
        return result
    }

    /// 打ち方を用意していない文字があれば返す(問題データの検査用)。
    static func unsupportedCharacters(in reading: String) -> [Character] {
        reading.filter { character in
            let kana = hiragana(character)
            return kana != "ん" && kana != "っ" && table[String(kana)] == nil
        }
    }

    private static func hiragana(_ character: Character) -> Character {
        let scalars = character.unicodeScalars
        guard scalars.count == 1, let scalar = scalars.first,
              (0x30A1...0x30F6).contains(scalar.value),
              let folded = Unicode.Scalar(scalar.value - 0x60) else {
            return character
        }
        return Character(folded)
    }

    private static let table: [String: [String]] = [
        "あ": ["a"], "い": ["i"], "う": ["u", "wu"], "え": ["e"], "お": ["o"],
        "か": ["ka", "ca"], "き": ["ki"], "く": ["ku", "cu", "qu"], "け": ["ke"], "こ": ["ko", "co"],
        "さ": ["sa"], "し": ["shi", "si", "ci"], "す": ["su"], "せ": ["se", "ce"], "そ": ["so"],
        "た": ["ta"], "ち": ["chi", "ti"], "つ": ["tsu", "tu"], "て": ["te"], "と": ["to"],
        "な": ["na"], "に": ["ni"], "ぬ": ["nu"], "ね": ["ne"], "の": ["no"],
        "は": ["ha"], "ひ": ["hi"], "ふ": ["fu", "hu"], "へ": ["he"], "ほ": ["ho"],
        "ま": ["ma"], "み": ["mi"], "む": ["mu"], "め": ["me"], "も": ["mo"],
        "や": ["ya"], "ゆ": ["yu"], "よ": ["yo"],
        "ら": ["ra"], "り": ["ri"], "る": ["ru"], "れ": ["re"], "ろ": ["ro"],
        "わ": ["wa"], "を": ["wo"], "ー": ["-"],
        "が": ["ga"], "ぎ": ["gi"], "ぐ": ["gu"], "げ": ["ge"], "ご": ["go"],
        "ざ": ["za"], "じ": ["ji", "zi"], "ず": ["zu"], "ぜ": ["ze"], "ぞ": ["zo"],
        "だ": ["da"], "ぢ": ["di"], "づ": ["du"], "で": ["de"], "ど": ["do"],
        "ば": ["ba"], "び": ["bi"], "ぶ": ["bu"], "べ": ["be"], "ぼ": ["bo"],
        "ぱ": ["pa"], "ぴ": ["pi"], "ぷ": ["pu"], "ぺ": ["pe"], "ぽ": ["po"],
        "ぁ": ["xa", "la"], "ぃ": ["xi", "li"], "ぅ": ["xu", "lu"], "ぇ": ["xe", "le"], "ぉ": ["xo", "lo"],
        "ゃ": ["xya", "lya"], "ゅ": ["xyu", "lyu"], "ょ": ["xyo", "lyo"], "ゔ": ["vu"],
        "きゃ": ["kya"], "きゅ": ["kyu"], "きょ": ["kyo"],
        "ぎゃ": ["gya"], "ぎゅ": ["gyu"], "ぎょ": ["gyo"],
        "しゃ": ["sha", "sya"], "しゅ": ["shu", "syu"], "しょ": ["sho", "syo"], "しぇ": ["she", "sye"],
        "じゃ": ["ja", "zya", "jya"], "じゅ": ["ju", "zyu", "jyu"], "じょ": ["jo", "zyo", "jyo"],
        "じぇ": ["je", "zye", "jye"],
        "ちゃ": ["cha", "tya", "cya"], "ちゅ": ["chu", "tyu", "cyu"], "ちょ": ["cho", "tyo", "cyo"],
        "ちぇ": ["che", "tye", "cye"],
        "にゃ": ["nya"], "にゅ": ["nyu"], "にょ": ["nyo"],
        "ひゃ": ["hya"], "ひゅ": ["hyu"], "ひょ": ["hyo"],
        "びゃ": ["bya"], "びゅ": ["byu"], "びょ": ["byo"],
        "ぴゃ": ["pya"], "ぴゅ": ["pyu"], "ぴょ": ["pyo"],
        "みゃ": ["mya"], "みゅ": ["myu"], "みょ": ["myo"],
        "りゃ": ["rya"], "りゅ": ["ryu"], "りょ": ["ryo"],
        "ふぁ": ["fa"], "ふぃ": ["fi"], "ふぇ": ["fe"], "ふぉ": ["fo"],
        "てぃ": ["thi"], "でぃ": ["dhi"], "でゅ": ["dhu"], "とぅ": ["twu"], "どぅ": ["dwu"],
        "うぃ": ["wi"], "うぇ": ["we"],
    ]
}
