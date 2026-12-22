import Foundation

/// A small nondeterministic matcher keeps ambiguous spellings alive (e.g. n/nn).
/// A wrong key never changes the remaining exercise.
struct RomajiMatcher {
    private struct Edge {
        let text: String
        let end: Int
    }

    private struct State: Hashable {
        let start: Int
        let remaining: String
        let end: Int
    }

    private let edges: [[Edge]]
    private let suffixes: [String]
    private var states: [State]
    private(set) var accepted = ""

    init(reading: String) {
        let kana = Array(String(String.UnicodeScalarView(reading.precomposedStringWithCanonicalMapping.unicodeScalars.map {
            (0x30A1...0x30F6).contains($0.value) ? UnicodeScalar($0.value - 0x60)! : $0
        })))
        var graph = Array(repeating: [Edge](), count: kana.count + 1)
        for index in kana.indices.reversed() {
            let char = kana[index]
            if char == "ん" {
                let next = index + 1
                let canUseSingleN = next < kana.count && graph[next].allSatisfy {
                    guard let first = $0.text.first else { return false }
                    return !"aiueoy".contains(first)
                }
                let options = canUseSingleN ? ["n", "nn", "n'", "xn"] : ["nn", "n'", "xn"]
                graph[index] = options.map { Edge(text: $0, end: next) }
            } else if char == "っ" {
                // Consume the following syllable together so a doubled consonant
                // cannot accidentally switch to an incompatible spelling midway.
                if index + 1 < kana.count {
                    for edge in graph[index + 1] {
                        if let first = edge.text.first, !"aiueonx'-".contains(first) {
                            graph[index].append(Edge(text: String(first) + edge.text, end: edge.end))
                            if edge.text.hasPrefix("ch") {
                                graph[index].append(Edge(text: "t" + edge.text, end: edge.end))
                            }
                        }
                    }
                }
                graph[index] += ["xtsu", "xtu", "ltsu", "ltu"].map { Edge(text: $0, end: index + 1) }
            } else {
                if index + 1 < kana.count {
                    let pair = String(kana[index...index + 1])
                    graph[index] += (Self.pairs[pair] ?? []).map { Edge(text: $0, end: index + 2) }
                }
                guard let options = Self.singles[char] else {
                    preconditionFailure("Missing romaji reading for \(char) in \(reading)")
                }
                graph[index] += options.map { Edge(text: $0, end: index + 1) }
            }
        }
        var suffixes = Array(repeating: "", count: graph.count)
        for index in kana.indices.reversed() {
            let edge = graph[index][0]
            suffixes[index] = edge.text + suffixes[edge.end]
        }
        self.edges = graph
        self.suffixes = suffixes
        self.states = [State(start: 0, remaining: "", end: 0)]
    }

    var isComplete: Bool {
        states.contains { $0.remaining.isEmpty && $0.end == edges.count - 1 }
    }

    /// Number of kana already finished, independent of the spelling chosen.
    var completedKana: Int {
        guard !isComplete, let state = states.first else { return edges.count - 1 }
        return state.remaining.isEmpty ? state.end : state.start
    }

    var guide: String {
        guard !isComplete, let state = states.first else { return accepted }
        return accepted + state.remaining + suffixes[state.end]
    }

    @discardableResult
    mutating func consume(_ key: Character) -> Bool {
        guard !isComplete else { return false }
        let lower = String(key).lowercased()
        guard lower.count == 1, let key = lower.first,
              key.isASCII, (key.isLetter || key == "-" || key == "'") else { return false }
        var next: [State] = []
        var seen = Set<State>()
        for state in states {
            let candidates = state.remaining.isEmpty
                ? edges[state.end].map { State(start: state.end, remaining: $0.text, end: $0.end) }
                : [state]
            for candidate in candidates where candidate.remaining.first == key {
                let advanced = State(start: candidate.start, remaining: String(candidate.remaining.dropFirst()), end: candidate.end)
                if seen.insert(advanced).inserted { next.append(advanced) }
            }
        }
        guard !next.isEmpty else { return false }
        states = next
        accepted.append(key)
        return true
    }

    private static let singles: [Character: [String]] = [
        "あ": ["a"], "い": ["i", "yi"], "う": ["u", "wu", "whu"], "え": ["e"], "お": ["o"],
        "か": ["ka", "ca"], "き": ["ki"], "く": ["ku", "cu", "qu"], "け": ["ke"], "こ": ["ko", "co"],
        "さ": ["sa"], "し": ["shi", "si", "ci"], "す": ["su"], "せ": ["se", "ce"], "そ": ["so"],
        "た": ["ta"], "ち": ["chi", "ti"], "つ": ["tsu", "tu"], "て": ["te"], "と": ["to"],
        "な": ["na"], "に": ["ni"], "ぬ": ["nu"], "ね": ["ne"], "の": ["no"],
        "は": ["ha"], "ひ": ["hi"], "ふ": ["fu", "hu"], "へ": ["he"], "ほ": ["ho"],
        "ま": ["ma"], "み": ["mi"], "む": ["mu"], "め": ["me"], "も": ["mo"],
        "や": ["ya"], "ゆ": ["yu"], "よ": ["yo"],
        "ら": ["ra"], "り": ["ri"], "る": ["ru"], "れ": ["re"], "ろ": ["ro"],
        "わ": ["wa"], "を": ["wo"], "ゐ": ["wi"], "ゑ": ["we"],
        "が": ["ga"], "ぎ": ["gi"], "ぐ": ["gu"], "げ": ["ge"], "ご": ["go"],
        "ざ": ["za"], "じ": ["ji", "zi"], "ず": ["zu"], "ぜ": ["ze"], "ぞ": ["zo"],
        "だ": ["da"], "ぢ": ["di"], "づ": ["du"], "で": ["de"], "ど": ["do"],
        "ば": ["ba"], "び": ["bi"], "ぶ": ["bu"], "べ": ["be"], "ぼ": ["bo"],
        "ぱ": ["pa"], "ぴ": ["pi"], "ぷ": ["pu"], "ぺ": ["pe"], "ぽ": ["po"],
        "ぁ": ["xa", "la"], "ぃ": ["xi", "li"], "ぅ": ["xu", "lu"], "ぇ": ["xe", "le"], "ぉ": ["xo", "lo"],
        "ゃ": ["xya", "lya"], "ゅ": ["xyu", "lyu"], "ょ": ["xyo", "lyo"],
        "ゎ": ["xwa", "lwa"], "ゔ": ["vu"], "ー": ["-"]
    ]

    private static let pairs: [String: [String]] = {
        var result: [String: [String]] = [:]
        let stems = ["き": ["ky"], "し": ["sh", "sy"], "ち": ["ch", "ty", "cy"],
                     "に": ["ny"], "ひ": ["hy"], "み": ["my"], "り": ["ry"],
                     "ぎ": ["gy"], "じ": ["j", "zy", "jy"], "ぢ": ["dy"], "び": ["by"], "ぴ": ["py"]]
        for (kana, prefixes) in stems {
            for (small, vowel) in [("ゃ", "a"), ("ゅ", "u"), ("ょ", "o")] {
                result[kana + small] = prefixes.map { $0 + vowel }
            }
        }
        result.merge([
            "いぇ": ["ye"], "うぃ": ["wi", "whi"], "うぇ": ["we", "whe"], "うぉ": ["who"],
            "しぇ": ["she", "sye"], "じぇ": ["je", "jye", "zye"], "ちぇ": ["che", "tye", "cye"],
            "てぃ": ["thi"], "でぃ": ["dhi"], "てゅ": ["thu"], "でゅ": ["dhu"],
            "とぅ": ["twu"], "どぅ": ["dwu"],
            "ふぁ": ["fa"], "ふぃ": ["fi"], "ふぇ": ["fe"], "ふぉ": ["fo"], "ふゅ": ["fyu"],
            "ゔぁ": ["va"], "ゔぃ": ["vi"], "ゔぇ": ["ve"], "ゔぉ": ["vo"]
        ]) { _, new in new }
        return result
    }()
}
