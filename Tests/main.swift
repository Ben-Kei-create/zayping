import AppKit
import Foundation

func expect(_ condition: @autoclosure () -> Bool, _ message: String) {
    precondition(condition(), message)
}

func accepts(_ reading: String, _ input: String) {
    var matcher = RomajiMatcher(reading: reading)
    for key in input {
        expect(matcher.consume(key), "Rejected \(key) in \(input) for \(reading)")
    }
    expect(matcher.isComplete, "Incomplete: \(input) for \(reading), guide: \(matcher.guide)")
}

for trivia in TriviaBank.items {
    var matcher = RomajiMatcher(reading: trivia.reading)
    let guide = matcher.guide
    expect(!guide.isEmpty && guide.allSatisfy { $0.isASCII }, "Non-ASCII exercise: \(trivia.displayText)")
    for key in guide {
        expect(matcher.consume(key), "Unplayable exercise: \(trivia.displayText)")
    }
    expect(matcher.isComplete, "Exercise cannot finish: \(trivia.displayText)")
}

for (reading, variants) in [
    ("しちつふじ", ["shichitsufuji", "sitituhuzi"]),
    ("しゃしゅしょ", ["shashusho", "syasyusyo", "sixyasixyusixyo"]),
    ("ちゃちゅちょ", ["chachucho", "tyatyutyo", "cyacyucyo"]),
    ("じゃじゅじょ", ["jajujo", "zyazyuzyo", "jyajyujyo"]),
    ("がっこう", ["gakkou", "gaxtsukou", "galtukou"]),
    ("いっちょう", ["icchou", "itchou", "ittyou"]),
    ("んあんにんやん", ["nn" + "a" + "nn" + "ni" + "nn" + "ya" + "nn", "n'" + "a" + "n'" + "ni" + "n'" + "ya" + "n'", "xn" + "a" + "xn" + "ni" + "xn" + "ya" + "xn"]),
    ("かんぜん", ["kanzenn", "kannzenn"]),
    ("かんな", ["kanna", "kannna", "kan'na"]),
    ("ディーエヌエー", ["dhi-enue-", "dexi-enue-"]),
    ("オックスフォード", ["okkusufo-do", "okkusufuxo-do"]),
    ("きゃく", ["kyaku", "kixyaku", "kilyaku"]),
    ("タコ", ["tako", "TAKO"])
] {
    for variant in variants { accepts(reading, variant) }
}

// Prompts carry their readings inline as {漢字|かんじ}.
let parsed = TextSegment.parse("{今|いま}の{日本|にほん}")
expect(parsed.map(\.text) == ["今", "の", "日本"] && parsed.map(\.reading) == ["いま", "の", "にほん"], "Ruby parsing failed")
expect(TriviaBank.items.allSatisfy { item in !item.displayText.contains { "{}|".contains($0) } }, "Broken ruby markup")

// Progress, and therefore score, must not depend on the chosen spelling.
for spelling in ["shinkasshi", "sinnkassi"] {
    var matcher = RomajiMatcher(reading: "しんかっし")
    var progress = [0]
    for key in spelling { expect(matcher.consume(key), "Rejected \(spelling)"); progress.append(matcher.completedKana) }
    expect(progress == progress.sorted() && progress.last == 5, "Kana progress went backwards")
}

var retry = RomajiMatcher(reading: "しんあい")
expect(retry.consume("s"), "First key")
let before = retry.guide
expect(!retry.consume("z"), "Wrong key accepted")
expect(!retry.consume("し"), "Japanese text accepted")
expect(retry.guide == before && retry.accepted == "s", "Mistake advanced exercise")
for key in "innai" { expect(retry.consume(key), "Retry failed") }
expect(retry.isComplete, "Retry incomplete")

// Use an isolated preferences store and a controllable clock: tests never write
// personal records/settings or need to wait for timers.
let suite = "ZaypingTests." + UUID().uuidString
let preferences = UserDefaults(suiteName: suite)!
defer { preferences.removePersistentDomain(forName: suite) }
var testNow = Date(timeIntervalSince1970: 1_000)
func makeGame() -> GameManager {
    GameManager(defaults: preferences, now: { testNow }, playsSound: false, playsHaptics: false)
}

for difficulty in Difficulty.allCases {
    let game = makeGame()
    game.startGame(difficulty: difficulty)
    expect(game.totalQuestions == 10 && game.currentQuestion == 1, "Not ten questions")
    expect(game.phase == .countdown(3), "Missing initial countdown")
    game.processKey("a")
    expect(game.correctKeys == 0 && game.mistakes == 0, "Countdown accepted input")
    game.pause()
    testNow += 40
    expect(game.phase == .paused, "Countdown did not pause")
    game.resume()
    expect(game.phase == .countdown(3), "Countdown did not resume")
    game.beginTyping()
    var totalCorrect = 0
    for question in 1...10 {
        expect(game.phase == .playing, "Intermediate result/countdown interrupted session")
        expect(game.currentQuestion == question, "Question did not advance automatically")
        let guide = String(game.characters.map(\.character))
        if question == 1 {
            game.processKey("?")
            expect(game.currentIndex == 0 && game.mistakes == 1, "Mistake advanced input")
        }
        for key in guide {
            testNow += 0.1
            game.processKey(key)
        }
        totalCorrect += guide.count
        expect(game.results.count == question, "Missing result")
        expect(game.streak == totalCorrect, "Combo reset at question boundary")
        expect(game.results.last?.correctCount == guide.count, "Wrong correct count")
        if question < 10 { expect(game.phase == .playing, "Stopped before question ten") }
    }
    expect(game.phase == .gameOver && game.completedQuestions == 10, "Ten-question finish failed")
    expect(Set(game.results.map { $0.trivia.id }).count == 10, "Duplicate question in session")
    expect(game.score == game.results.reduce(0) { $0 + $1.score }, "Live and final scores differ")
    expect(abs(game.totalAccuracy - Double(totalCorrect) / Double(totalCorrect + 1) * 100) < 0.001, "Accuracy is not weighted by keystrokes")
    expect(abs(game.wpm - 120) < 0.01, "WPM calculation failed")
    expect(game.weakKeys.reduce(0) { $0 + $1.count } == 1, "Weak key tracking failed")
    expect(game.isNewRecord && game.sessionHighScore == game.score, "Personal best not saved")
    let order = game.results.map { $0.trivia.id }
    game.retrySameQuestions()
    expect(game.score == 0 && game.elapsed == 0 && game.mistakes == 0 && game.results.isEmpty, "Retry retained metrics")
    expect(game.currentTrivia?.id == order[0] && game.phase == .countdown(3), "Retry changed first question")
    game.beginTyping()
    for question in 0..<10 {
        expect(game.currentTrivia?.id == order[question], "Retry changed question order")
        for key in String(game.characters.map(\.character)) { testNow += 0.1; game.processKey(key) }
    }
    expect(game.phase == .gameOver, "Retry failed to complete")
    let persisted = makeGame()
    persisted.difficulty = difficulty
    expect(persisted.highScore == game.score, "Best record did not survive manager reload")
    persisted.practiceMode = true
    expect(persisted.highScore == 0, "Practice and timed records mixed")
    game.returnToMenu()
    let score = game.score
    game.processKey("a")
    expect(game.phase == .menu && game.score == score, "Menu accepted input")
}

let paused = makeGame()
paused.startGame(difficulty: .easy)
paused.beginTyping()
testNow += 2
paused.updateClock()
paused.pause()
let elapsedAtPause = paused.elapsed
let nextKey = paused.expectedKey.first!
testNow += 100
paused.updateClock()
paused.processKey(nextKey)
expect(paused.phase == .paused && paused.correctKeys == 0 && paused.elapsed == elapsedAtPause, "Pause did not freeze input/time")
paused.resume()
testNow += 1
paused.processKey(nextKey)
expect(paused.correctKeys == 1 && abs(paused.elapsed - 3) < 0.001, "Pause time leaked into metrics")
paused.returnToMenu()

let timeout = makeGame()
timeout.practiceMode = false
timeout.startGame(difficulty: .hard)
timeout.beginTyping()
testNow += 121
timeout.processKey(timeout.expectedKey.first!)
expect(timeout.phase == .gameOver && timeout.timedOut, "Timeout did not end session")
expect(timeout.elapsed == 120 && timeout.correctKeys == 0, "Input accepted after deadline")
expect(timeout.results.count == 1 && !timeout.results[0].completed && timeout.completedQuestions == 0, "Partial question misreported")
expect(!timeout.isNewRecord && timeout.finalRank == .d, "Incomplete session awarded record/rank")
timeout.updateClock()
expect(timeout.results.count == 1, "Timeout saved result twice")

let practice = makeGame()
practice.practiceMode = true
practice.startGame(difficulty: .hard)
practice.beginTyping()
testNow += 1_000
practice.updateClock()
expect(practice.phase == .playing && !practice.timedOut, "Unlimited practice timed out")
practice.soundEnabled = true
practice.hapticsEnabled = false
practice.keyboardVisible = false
practice.difficulty = .easy
expect(practice.detailsVisible, "Details should be on by default")
practice.detailsVisible = false
let reloaded = makeGame()
expect(reloaded.soundEnabled && !reloaded.hapticsEnabled && !reloaded.keyboardVisible && !reloaded.detailsVisible, "Settings not persisted")
expect(reloaded.practiceMode && reloaded.difficulty == .easy, "Practice and difficulty settings not persisted")
practice.returnToMenu()

preferences.set(["f": 5, "x": 3], forKey: "typing.weakKeys.v1")
let focused = makeGame()
expect(focused.lifetimeWeakKeys.first?.key == "f", "Weak-key history was not loaded")
focused.startWeakKeyPractice()
expect(focused.practiceMode && focused.isPracticeSession, "Focused practice must be untimed")
expect(focused.currentQuestion == 1 && focused.phase == .countdown(3), "Focused practice did not start")
focused.beginTyping()
for _ in 0..<10 {
    for key in String(focused.characters.map(\.character)) { focused.processKey(key) }
}
expect(focused.phase == .gameOver && focused.completedQuestions == 10, "Focused practice did not complete")

// Collection: cards are kept, reviews spread out, and new cards come first.
let zukanSuite = suite + ".collection"
let zukanStore = UserDefaults(suiteName: zukanSuite)!
defer { zukanStore.removePersistentDomain(forName: zukanSuite) }
let day: TimeInterval = 24 * 60 * 60
func zukanGame() -> GameManager { GameManager(defaults: zukanStore, now: { testNow }, playsSound: false, playsHaptics: false) }
func finishSession(_ game: GameManager) {
    game.beginTyping()
    while game.phase == .playing { game.processKey(game.expectedKey.first!) }
    expect(game.phase == .gameOver, "Collection session did not finish")
}
expect(Set(TriviaBank.items.map(\.id)).count == TriviaBank.items.count, "Card ids must be unique")
expect(TriviaBank.items.allSatisfy { URL(string: $0.source.url)?.scheme == "https" && !$0.source.name.isEmpty }, "Card without a source")

let zukan = zukanGame()
expect(zukan.collection.count() == 0 && zukan.dueCount == 0, "Collection should start empty")
zukan.startReview()
expect(zukan.phase == .menu, "Review started with nothing due")
zukan.practiceMode = true
zukan.startGame(difficulty: .normal)
expect(zukan.isNewCard, "First card should be new")
finishSession(zukan)
expect(zukan.newCards.count == 10 && zukan.collection.count() == 10, "Finished questions were not collected")
let firstCards = Set(zukan.newCards.map(\.id))
zukan.startGame(difficulty: .normal)
finishSession(zukan)
expect(zukan.newCards.count == 10 && firstCards.isDisjoint(with: zukan.newCards.map(\.id)), "Uncollected cards were not preferred")
zukan.retrySameQuestions()
finishSession(zukan)
expect(zukan.newCards.isEmpty && zukan.collection.count() == 20, "Retry collected a card twice")

let rated = TriviaBank.items.first { firstCards.contains($0.id) }!
zukan.rate(rated, 3)
zukan.toggleFavorite(rated)
zukan.openCollection(.favorites)
expect(zukan.phase == .collection && zukan.filteredCards.map(\.id) == [rated.id], "Favorites filter failed")
zukan.returnToMenu()
let reopened = zukanGame()
expect(reopened.collection.count() == 20 && reopened.collection.records[rated.id]?.rating == 3
    && reopened.collection.records[rated.id]?.isFavorite == true, "Collection was not persisted")
let locked = TriviaBank.items.first { !reopened.collection.contains($0) }!
reopened.rate(locked, 2)
expect(!reopened.collection.contains(locked), "Rating unlocked a card")

testNow += day + 1
expect(reopened.dueCount == 20, "Cards should be due after one day")
reopened.startGame(difficulty: .normal)
finishSession(reopened)
expect(reopened.newCards.count == 7 && reopened.dueCount == 17, "Session should mix in three reviews")
reopened.startReview()
finishSession(reopened)
expect(reopened.newCards.isEmpty && reopened.dueCount == 7, "Review did not use due cards")
testNow += 2 * day
expect(reopened.dueCount == 14, "Second review must wait three days")
for _ in 0..<8 { reopened.startGame(difficulty: .normal); finishSession(reopened) }
expect(reopened.collection.count() == TriviaBank.items.count, "Collection cannot be completed")

zukanStore.removePersistentDomain(forName: zukanSuite)
let abandoned = GameManager(defaults: zukanStore, now: { testNow }, playsSound: false, playsHaptics: false)
abandoned.startGame(difficulty: .easy)
abandoned.beginTyping()
abandoned.processKey(abandoned.expectedKey.first!)
testNow += 1_000
abandoned.updateClock()
expect(abandoned.timedOut && abandoned.collection.count() == 0, "Unfinished question was collected")

// The native key receiver must use the unconverted key, suppress repeat and
// modifiers, and ignore editing keys without resetting game progress.
let view = RomajiKeyboardInput.KeyboardView()
var received = ""
view.onKey = { received.append($0) }
func keyEvent(_ text: String, raw: String, flags: NSEvent.ModifierFlags = [], repeated: Bool = false) -> NSEvent {
    NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: flags,
                    timestamp: 0, windowNumber: 0, context: nil,
                    characters: text, charactersIgnoringModifiers: raw,
                    isARepeat: repeated, keyCode: 0)!
}
view.keyDown(with: keyEvent("あ", raw: "a"))
view.keyDown(with: keyEvent("S", raw: "S", flags: .shift))
view.keyDown(with: keyEvent("a", raw: "a", repeated: true))
view.keyDown(with: keyEvent("\u{7f}", raw: "\u{7f}"))
view.keyDown(with: keyEvent("-", raw: "-"))
expect(received == "as-", "Raw key handling failed: \(received)")
view.isEnabled = false
view.keyDown(with: keyEvent("a", raw: "a"))
expect(received == "as-", "Disabled keyboard accepted input")
var didPause = false
view.onPause = { didPause = true }
let escape = NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0,
    windowNumber: 0, context: nil, characters: "\u{1b}", charactersIgnoringModifiers: "\u{1b}", isARepeat: false, keyCode: 53)!
view.keyDown(with: escape)
expect(didPause, "Escape did not pause")
// Corrupt collection data should fall back to the last good backup.
let backupSuite = suite + ".backup"
let backupStore = UserDefaults(suiteName: backupSuite)!
defer { backupStore.removePersistentDomain(forName: backupSuite) }
let keeper = GameManager(defaults: backupStore, now: { testNow }, playsSound: false, playsHaptics: false)
keeper.startGame(difficulty: .easy)
keeper.beginTyping()
while keeper.phase == .playing { keeper.processKey(keeper.expectedKey.first!) }
expect(keeper.collection.count() == 10, "Backup fixture did not collect cards")
let snapshot = backupStore.data(forKey: "collection.v1")
expect(snapshot != nil, "Collection snapshot missing")
keeper.rate(TriviaBank.items.first { keeper.collection.contains($0) }!, 2)
backupStore.set(Data("not-json".utf8), forKey: "collection.v1")
let recovered = GameManager(defaults: backupStore, now: { testNow }, playsSound: false, playsHaptics: false)
expect(recovered.collection.count() == 10, "Corrupt collection did not restore from backup")

print("PASS: all \(TriviaBank.items.count) exercises, spelling variants, mistake recovery, native raw keys, ten-question flow, pause, timeout, practice, retries, metrics and persistence")
