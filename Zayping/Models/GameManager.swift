import SwiftUI
import Combine
import AppKit

final class GameManager: ObservableObject {
    @Published private(set) var phase: GamePhase = .menu
    @Published var difficulty: Difficulty = .normal {
        didSet { defaults.set(difficulty.rawValue, forKey: "typing.difficulty") }
    }
    @Published var practiceMode = false {
        didSet { defaults.set(practiceMode, forKey: "typing.practice") }
    }
    @Published var soundEnabled: Bool { didSet { defaults.set(soundEnabled, forKey: "typing.sound") } }
    @Published var hapticsEnabled: Bool { didSet { defaults.set(hapticsEnabled, forKey: "typing.haptics") } }
    @Published var keyboardVisible: Bool { didSet { defaults.set(keyboardVisible, forKey: "typing.keyboard") } }
    @Published var detailsVisible: Bool { didSet { defaults.set(detailsVisible, forKey: "typing.details") } }
    @Published private(set) var currentQuestion = 0
    let totalQuestions = 10
    @Published private(set) var currentTrivia: TriviaItem?
    @Published private(set) var characters: [CharacterState] = []
    @Published private(set) var currentIndex = 0
    @Published private(set) var completedKana = 0
    @Published private(set) var elapsed: TimeInterval = 0
    @Published private(set) var score = 0
    @Published private(set) var streak = 0
    @Published private(set) var bestStreak = 0
    @Published private(set) var results: [QuestionResult] = []
    @Published private(set) var inputText = ""
    @Published private(set) var showStreakEffect = false
    @Published private(set) var comboMessage = ""
    @Published private(set) var lastKeyCorrect: Bool?
    @Published private(set) var feedbackSerial = 0
    @Published private(set) var correctKeys = 0
    @Published private(set) var mistakes = 0
    @Published private(set) var missedKeys: [String: Int] = [:]
    @Published private(set) var isPracticeSession = false
    @Published private(set) var timedOut = false
    @Published private(set) var isNewRecord = false
    @Published private(set) var collection: TriviaCollection
    @Published private(set) var newCards: [TriviaItem] = []
    @Published private(set) var isNewCard = false
    @Published var collectionFilter: CollectionFilter = .all

    private let defaults: UserDefaults
    private let now: () -> Date
    private let playsSound: Bool
    private let playsHaptics: Bool
    private var timer: AnyCancellable?
    private var countdownTimer: AnyCancellable?
    private var sessionItems: [TriviaItem] = []
    private var activeSince: Date?
    private var accumulated: TimeInterval = 0
    private var questionStartedAt: TimeInterval = 0
    private var questionCorrect = 0
    private var questionAttempts = 0
    private var questionScore = 0
    private var questionBestStreak = 0
    private var pausedPhase: GamePhase = .playing
    private var romaji = RomajiMatcher(reading: "")
    private var feedbackRevision = 0
    private lazy var correctSound = NSSound(named: "Pop")
    private lazy var wrongSound = NSSound(named: "Basso")

    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init,
         playsSound: Bool = true, playsHaptics: Bool = true) {
        self.defaults = defaults
        self.now = now
        self.playsSound = playsSound
        self.playsHaptics = playsHaptics
        collection = TriviaCollection(defaults: defaults)
        if let raw = defaults.string(forKey: "typing.difficulty"),
           let saved = Difficulty(rawValue: raw) {
            difficulty = saved
        }
        practiceMode = defaults.object(forKey: "typing.practice") as? Bool ?? false
        soundEnabled = defaults.object(forKey: "typing.sound") as? Bool ?? true
        hapticsEnabled = defaults.object(forKey: "typing.haptics") as? Bool ?? true
        keyboardVisible = defaults.object(forKey: "typing.keyboard") as? Bool ?? true
        detailsVisible = defaults.object(forKey: "typing.details") as? Bool ?? true
    }

    var timeRemaining: TimeInterval { max(0, difficulty.timeLimit - elapsed) }
    var totalAccuracy: Double {
        let attempts = correctKeys + mistakes
        return attempts == 0 ? 0 : Double(correctKeys) / Double(attempts) * 100
    }
    /// Five correctly typed roman letters count as one word. Pauses/countdown are excluded.
    var wpm: Double { elapsed > 0 ? Double(correctKeys) / 5 / elapsed * 60 : 0 }
    var cpm: Double { wpm * 5 }
    var completedQuestions: Int { results.filter(\.completed).count }
    var expectedKey: String { currentIndex < characters.count ? String(characters[currentIndex].character) : "" }
    var highScore: Int { defaults.integer(forKey: recordKey(practice: practiceMode)) }
    var sessionHighScore: Int { defaults.integer(forKey: recordKey(practice: isPracticeSession)) }
    var finalRank: Rank {
        guard completedQuestions == totalQuestions else { return .d }
        return Rank.from(accuracy: totalAccuracy, wpm: wpm)
    }
    var weakKeys: [(key: String, count: Int)] {
        missedKeys.map { (key: $0.key, count: $0.value) }.sorted {
            $0.count == $1.count ? $0.key < $1.key : $0.count > $1.count
        }
    }
    var lifetimeWeakKeys: [(key: String, count: Int)] {
        savedWeakKeys.map { (key: $0.key, count: $0.value) }.sorted {
            $0.count == $1.count ? $0.key < $1.key : $0.count > $1.count
        }
    }
    private var savedWeakKeys: [String: Int] {
        (defaults.dictionary(forKey: "typing.weakKeys.v1") as? [String: Int]) ?? [:]
    }

    private func recordKey(practice: Bool) -> String {
        "typing.best.v3.\(difficulty.rawValue).\(practice ? "practice" : "timed")"
    }

    func startGame(difficulty: Difficulty) {
        self.difficulty = difficulty
        sessionItems = collection.sessionItems(from: TriviaBank.pool(for: difficulty),
                                               count: totalQuestions, at: now())
        beginSession()
    }

    var dueCount: Int { collection.items(matching: .due, at: now()).count }

    var filteredCards: [TriviaItem] { collection.items(matching: collectionFilter, at: now()) }

    func startReview() {
        guard dueCount > 0 else { return }
        practiceMode = true
        sessionItems = collection.reviewItems(count: totalQuestions)
        beginSession()
    }

    func openCollection(_ filter: CollectionFilter = .all) {
        guard phase == .menu || phase == .gameOver else { return }
        collectionFilter = filter
        phase = .collection
    }

    func rate(_ item: TriviaItem, _ rating: Int) {
        collection.rate(item, rating)
        collection.save(to: defaults)
    }

    func toggleFavorite(_ item: TriviaItem) {
        collection.toggleFavorite(item)
        collection.save(to: defaults)
    }

    func startWeakKeyPractice() {
        let weak = savedWeakKeys
        guard !weak.isEmpty else { return }
        practiceMode = true
        let candidates = TriviaBank.items.shuffled()
        sessionItems = Array(candidates.sorted { left, right in
            Self.weaknessWeight(left, weak: weak) > Self.weaknessWeight(right, weak: weak)
        }.prefix(totalQuestions))
        beginSession()
    }

    private static func weaknessWeight(_ item: TriviaItem, weak: [String: Int]) -> Int {
        let guide = RomajiMatcher(reading: item.reading).guide
        return guide.reduce(0) { $0 + min(weak[String($1)] ?? 0, 20) }
    }

    func retrySameQuestions() {
        guard sessionItems.count == totalQuestions else { return }
        practiceMode = isPracticeSession
        beginSession()
    }

    private func beginSession() {
        timer?.cancel()
        countdownTimer?.cancel()
        feedbackRevision += 1
        isPracticeSession = practiceMode
        currentQuestion = 0
        score = 0
        streak = 0
        bestStreak = 0
        results = []
        newCards = []
        elapsed = 0
        accumulated = 0
        activeSince = nil
        correctKeys = 0
        mistakes = 0
        missedKeys = [:]
        timedOut = false
        isNewRecord = false
        showStreakEffect = false
        comboMessage = ""
        loadNextQuestion()
        startCountdown(from: 3)
    }

    private func loadNextQuestion() {
        guard currentQuestion < sessionItems.count else { return }
        let trivia = sessionItems[currentQuestion]
        currentQuestion += 1
        currentTrivia = trivia
        isNewCard = !collection.contains(trivia)
        romaji = RomajiMatcher(reading: trivia.reading)
        currentIndex = 0
        completedKana = 0
        inputText = ""
        lastKeyCorrect = nil
        questionCorrect = 0
        questionAttempts = 0
        questionScore = 0
        questionBestStreak = 0
        questionStartedAt = elapsed
        updateCharacters()
    }

    private func startCountdown(from initialCount: Int) {
        var count = initialCount
        phase = .countdown(count)
        countdownTimer?.cancel()
        countdownTimer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect().sink { [weak self] _ in
                guard let self = self else { return }
                count -= 1
                if count > 0 { self.phase = .countdown(count) }
                else { self.beginTyping() }
            }
    }

    // Also gives regression tests a deterministic way to finish the initial countdown.
    func beginTyping() {
        guard case .countdown = phase else { return }
        countdownTimer?.cancel()
        activeSince = now()
        phase = .playing
        startTimer()
    }

    private func startTimer() {
        timer?.cancel()
        timer = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect().sink { [weak self] _ in self?.updateClock() }
    }

    func updateClock() {
        guard phase == .playing, let activeSince = activeSince else { return }
        elapsed = accumulated + max(0, now().timeIntervalSince(activeSince))
        if !isPracticeSession && elapsed >= difficulty.timeLimit {
            elapsed = difficulty.timeLimit
            timedOut = true
            saveQuestion(completed: false)
            endGame()
        }
    }

    func processKey(_ key: Character) {
        guard phase == .playing else { return }
        updateClock()
        guard phase == .playing, currentIndex < characters.count else { return }
        questionAttempts += 1
        if romaji.consume(key) {
            correctKeys += 1
            questionCorrect += 1
            inputText = romaji.accepted
            currentIndex = inputText.count
            streak += 1
            bestStreak = max(bestStreak, streak)
            questionBestStreak = max(questionBestStreak, streak)
            // Score finished kana, not keys, so "shi" earns no more than "si".
            let points = (romaji.completedKana - completedKana) * (20 + min(streak, 100) / 5)
            completedKana = romaji.completedKana
            score += points
            questionScore += points
            updateCharacters()
            lastKeyCorrect = true
            feedbackSerial += 1
            playFeedback(correct: true)
            if streak % 25 == 0 { triggerStreakEffect() }
            if romaji.isComplete {
                saveQuestion(completed: true)
                if currentQuestion == totalQuestions { endGame() }
                else { loadNextQuestion() } // No result screen or countdown between questions.
            }
        } else {
            mistakes += 1
            missedKeys[expectedKey, default: 0] += 1
            streak = 0
            showStreakEffect = false
            lastKeyCorrect = false
            feedbackSerial += 1
            characters[currentIndex].status = .incorrect
            playFeedback(correct: false)
            feedbackRevision += 1
            let revision = feedbackRevision
            let question = currentQuestion
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                guard let self = self, self.feedbackRevision == revision,
                      self.currentQuestion == question, self.currentIndex < self.characters.count,
                      self.characters[self.currentIndex].status == .incorrect else { return }
                self.characters[self.currentIndex].status = .current
            }
        }
    }

    private func updateCharacters() {
        characters = romaji.guide.enumerated().map { index, character in
            CharacterState(id: index, character: character, status: index < currentIndex ? .correct :
                (index == currentIndex ? .current : .pending))
        }
    }

    private func playFeedback(correct: Bool) {
        if hapticsEnabled && playsHaptics {
            if correct { GameHaptics.correct() } else { GameHaptics.incorrect() }
        }
        guard soundEnabled && playsSound else { return }
        let sound = correct ? correctSound : wrongSound
        sound?.stop()
        sound?.play()
    }

    private func triggerStreakEffect() {
        comboMessage = "\(streak) COMBO!"
        showStreakEffect = true
        if hapticsEnabled && playsHaptics { GameHaptics.combo() }
        feedbackRevision += 1
        let revision = feedbackRevision
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            guard let self = self, self.feedbackRevision == revision else { return }
            self.showStreakEffect = false
        }
    }

    func togglePause() {
        if phase == .paused { resume() } else { pause() }
    }

    func pause() {
        switch phase {
        case .playing:
            updateClock()
            guard phase == .playing else { return }
            accumulated = elapsed
            activeSince = nil
        case .countdown: break
        default: return
        }
        pausedPhase = phase
        timer?.cancel()
        countdownTimer?.cancel()
        phase = .paused
    }

    func resume() {
        guard phase == .paused else { return }
        if case .countdown(let count) = pausedPhase { startCountdown(from: count) }
        else {
            activeSince = now()
            phase = .playing
            startTimer()
        }
    }

    private func saveQuestion(completed: Bool) {
        guard let trivia = currentTrivia, results.count < currentQuestion else { return }
        results.append(QuestionResult(trivia: trivia, correctCount: questionCorrect,
            totalCount: questionAttempts, timeTaken: max(0, elapsed - questionStartedAt),
            maxStreak: questionBestStreak, score: questionScore, completed: completed))
        guard completed else { return }
        if collection.recordCompletion(of: trivia, at: now()) { newCards.append(trivia) }
        collection.save(to: defaults)
    }

    private func endGame() {
        timer?.cancel()
        countdownTimer?.cancel()
        activeSince = nil
        accumulated = elapsed
        isNewRecord = score > sessionHighScore && completedQuestions == totalQuestions
        if isNewRecord { defaults.set(score, forKey: recordKey(practice: isPracticeSession)) }
        if completedQuestions == totalQuestions, hapticsEnabled, playsHaptics {
            GameHaptics.success()
        }
        var history = savedWeakKeys
        for (key, count) in missedKeys {
            history[key, default: 0] += count
        }
        defaults.set(history, forKey: "typing.weakKeys.v1")
        showStreakEffect = false
        phase = .gameOver
    }

    func returnToMenu() {
        timer?.cancel()
        countdownTimer?.cancel()
        activeSince = nil
        feedbackRevision += 1
        phase = .menu
    }
}
