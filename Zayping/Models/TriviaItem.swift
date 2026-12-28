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
        case .easy: return 300
        case .normal: return 180
        case .hard: return 120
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

struct TriviaSource: Equatable {
    let name: String
    let url: String

    init(_ name: String, _ url: String) {
        self.name = name
        self.url = url
    }
}

struct TriviaItem: Identifiable {
    /// 図鑑の記録に使う固定の名前。公開後は変更しないこと。
    let id: String
    let category: TriviaCategory
    let segments: [TextSegment]
    let explanation: String
    let difficulty: Difficulty
    let source: TriviaSource

    init(id: String, category: TriviaCategory, text: String, explanation: String,
         difficulty: Difficulty, source: TriviaSource) {
        self.id = id
        self.source = source
        self.category = category
        self.segments = TextSegment.parse(text)
        self.explanation = explanation
        self.difficulty = difficulty
    }

    var displayText: String { segments.map(\.text).joined() }
    var reading: String { segments.map(\.reading).joined() }
}

enum CharacterStatus {
    case pending
    case current
    case correct
    case incorrect
}

struct CharacterState: Identifiable, Equatable {
    let id: Int
    let character: Character
    var status: CharacterStatus = .pending
}

struct QuestionResult: Identifiable {
    let id = UUID()
    let trivia: TriviaItem
    let correctCount: Int
    let totalCount: Int
    let timeTaken: TimeInterval
    let maxStreak: Int

    var accuracy: Double {
        totalCount == 0 ? 0 : Double(correctCount) / Double(totalCount) * 100
    }

    let score: Int
    let completed: Bool
    var mistakes: Int { totalCount - correctCount }
    var wpm: Double { timeTaken > 0 ? Double(correctCount) / 5 / timeTaken * 60 : 0 }

}

enum GamePhase: Equatable {
    case menu
    case collection
    case countdown(Int)
    case playing
    case paused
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

    static func from(accuracy: Double, wpm: Double) -> Rank {
        if accuracy >= 95 && wpm >= 60 { return .s }
        if accuracy >= 85 && wpm >= 40 { return .a }
        if accuracy >= 70 && wpm >= 25 { return .b }
        if accuracy >= 50 { return .c }
        return .d
    }
}
