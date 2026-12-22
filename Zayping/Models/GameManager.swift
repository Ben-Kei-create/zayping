import SwiftUI
import Combine

/// ゲームが受け付けるキー操作
enum GameKey: Equatable {
    case character(Character)
    case enter
    case escape
    case left
    case right
}

class GameManager: ObservableObject {
    @Published var phase: GamePhase = .menu
    @Published var difficulty: Difficulty = .normal
    @Published private(set) var currentRound: Int = 0
    @Published private(set) var totalRounds: Int = 8
    @Published private(set) var currentTrivia: TriviaItem?
    @Published private(set) var typer = RomajiTyper(reading: "")
    @Published private(set) var timeRemaining: TimeInterval = 40
    /// 画面表示・結果・ハイスコアのすべてに使う唯一のスコア
    @Published private(set) var score: Int = 0
    @Published private(set) var streak: Int = 0
    @Published private(set) var bestStreak: Int = 0
    @Published private(set) var roundResults: [RoundResult] = []
    @Published private(set) var isMissing: Bool = false
    @Published private(set) var isNewHighScore: Bool = false
    @Published private(set) var showStreakEffect: Bool = false
    @Published private(set) var comboMessage: String = ""

    @AppStorage("highScore") var highScore: Int = 0

    private var timer: AnyCancellable?
    private var countdownTimer: AnyCancellable?
    private var triviaQueue: [TriviaItem] = []
    private var runningSince: Date = Date()
    private var elapsedBeforePause: TimeInterval = 0
    private var pausedInCountdown = false
    private var roundCorrectKeys: Int = 0
    private var roundTotalKeys: Int = 0
    private var roundBestStreak: Int = 0
    private var scoreAtRoundStart: Int = 0
    private var missID: Int = 0

    // MARK: - 進行

    func startGame(difficulty: Difficulty) {
        stopTimers()
        self.difficulty = difficulty
        totalRounds = difficulty.roundCount
        currentRound = 0
        score = 0
        roundResults = []
        bestStreak = 0
        isNewHighScore = false

        triviaQueue = TriviaBank.randomItems(count: totalRounds, difficulty: difficulty)
        startNextRound()
    }

    private func startNextRound() {
        guard currentRound < totalRounds, !triviaQueue.isEmpty else {
            endGame()
            return
        }

        currentRound += 1
        let trivia = triviaQueue.removeFirst()
        currentTrivia = trivia
        typer = RomajiTyper(reading: trivia.reading)
        streak = 0
        roundBestStreak = 0
        roundCorrectKeys = 0
        roundTotalKeys = 0
        scoreAtRoundStart = score
        elapsedBeforePause = 0
        timeRemaining = difficulty.timeLimit
        isMissing = false
        showStreakEffect = false

        startCountdown()
    }

    private func startCountdown() {
        var count = 3
        phase = .countdown(count)

        countdownTimer?.cancel()
        countdownTimer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                count -= 1
                if count > 0 {
                    self.phase = .countdown(count)
                } else {
                    self.countdownTimer?.cancel()
                    self.startPlaying()
                }
            }
    }

    private func startPlaying() {
        phase = .playing
        runningSince = Date()
        timer?.cancel()
        timer = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.timeRemaining = max(0, self.difficulty.timeLimit - self.elapsed)
                if self.timeRemaining <= 0 {
                    self.finishRound()
                }
            }
    }

    private var elapsed: TimeInterval {
        elapsedBeforePause + Date().timeIntervalSince(runningSince)
    }

    func pause() {
        switch phase {
        case .playing:
            elapsedBeforePause = elapsed
            pausedInCountdown = false
        case .countdown:
            pausedInCountdown = true
        default:
            return
        }
        stopTimers()
        phase = .paused
    }

    func resume() {
        guard phase == .paused else { return }
        if pausedInCountdown {
            startCountdown()
        } else {
            startPlaying()
        }
    }

    func proceedAfterResult() {
        guard phase == .roundResult else { return }
        startNextRound()
    }

    func returnToMenu() {
        stopTimers()
        phase = .menu
        score = 0
        currentRound = 0
        roundResults = []
    }

    private func stopTimers() {
        timer?.cancel()
        countdownTimer?.cancel()
    }

    // MARK: - キー操作

    /// キーを処理したら true を返す。
    func handleKey(_ key: GameKey) -> Bool {
        switch (phase, key) {
        case (.menu, .enter):
            startGame(difficulty: difficulty)
        case (.menu, .left):
            selectDifficulty(offset: -1)
        case (.menu, .right):
            selectDifficulty(offset: 1)
        case (.playing, .character(let character)):
            typeKey(character)
        case (.playing, .escape), (.countdown, .escape):
            pause()
        case (.paused, .enter), (.paused, .escape):
            resume()
        case (.roundResult, .enter):
            proceedAfterResult()
        case (.gameOver, .enter):
            startGame(difficulty: difficulty)
        case (.gameOver, .escape):
            returnToMenu()
        case (.countdown, .character(let character)), (.roundResult, .character(let character)):
            // 勢いで打ち続けたキーで警告音を鳴らさない(空白はボタン操作に使うので通す)
            return character != " "
        default:
            return false
        }
        return true
    }

    private func selectDifficulty(offset: Int) {
        let all = Difficulty.allCases
        guard let index = all.firstIndex(of: difficulty) else { return }
        difficulty = all[min(max(index + offset, 0), all.count - 1)]
    }

    private func typeKey(_ character: Character) {
        // 空白は入力ミスに数えない
        guard !character.isWhitespace, let key = character.lowercased().first else { return }

        roundTotalKeys += 1
        let kanaBefore = typer.completedKana

        guard typer.type(key) else {
            registerMiss()
            return
        }

        isMissing = false
        roundCorrectKeys += 1
        streak += 1
        roundBestStreak = max(roundBestStreak, streak)
        bestStreak = max(bestStreak, streak)
        if streak % 20 == 0 {
            triggerStreakEffect()
        }

        // かな単位で加点し、si と shi のような打鍵数の違いで差がつかないようにする
        let multiplier = 1.0 + Double(min(streak, 60)) / 60.0
        score += Int(Double((typer.completedKana - kanaBefore) * 10) * multiplier)

        if typer.isComplete {
            finishRound()
        }
    }

    private func registerMiss() {
        streak = 0
        isMissing = true
        missID += 1
        let id = missID
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self, self.missID == id else { return }
            self.isMissing = false
        }
    }

    private func triggerStreakEffect() {
        let messages = ["ナイス！", "すごい！", "最高！", "神！", "鬼タイピング！", "止まらない！"]
        comboMessage = messages[min(streak / 20 - 1, messages.count - 1)]
        showStreakEffect = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.showStreakEffect = false
        }
    }

    // MARK: - 結果

    private func finishRound() {
        guard phase == .playing, let trivia = currentTrivia else { return }
        stopTimers()
        let timeTaken = min(elapsed, difficulty.timeLimit)

        if typer.isComplete {
            let accuracy = Double(roundCorrectKeys) / Double(max(roundTotalKeys, 1))
            score += Int((difficulty.timeLimit - timeTaken) * 5) + Int(accuracy * 200)
        }

        roundResults.append(RoundResult(
            trivia: trivia,
            correctKeys: roundCorrectKeys,
            totalKeys: roundTotalKeys,
            timeTaken: timeTaken,
            maxStreak: roundBestStreak,
            progress: Double(typer.completedKana) / Double(max(typer.kanaCount, 1)),
            score: score - scoreAtRoundStart
        ))
        phase = .roundResult
    }

    private func endGame() {
        stopTimers()
        isNewHighScore = score > highScore
        if isNewHighScore {
            highScore = score
        }
        phase = .gameOver
    }

    var totalAccuracy: Double {
        let total = roundResults.reduce(0) { $0 + $1.totalKeys }
        guard total > 0 else { return 0 }
        return Double(roundResults.reduce(0) { $0 + $1.correctKeys }) / Double(total) * 100
    }

    /// 1分あたりの正しい打鍵数
    var keysPerMinute: Double {
        let time = roundResults.reduce(0.0) { $0 + $1.timeTaken }
        guard time > 0 else { return 0 }
        return Double(roundResults.reduce(0) { $0 + $1.correctKeys }) / time * 60
    }

    var completedRounds: Int {
        roundResults.filter(\.isCompleted).count
    }

    var finalRank: Rank {
        guard !roundResults.isEmpty else { return .d }
        let progress = roundResults.reduce(0.0) { $0 + $1.progress } / Double(roundResults.count)
        return Rank.from(progress: progress, accuracy: totalAccuracy, keysPerMinute: keysPerMinute)
    }
}
