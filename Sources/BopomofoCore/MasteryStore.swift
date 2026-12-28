import Foundation

/// Per-symbol quiz and practice mastery statistics.
public struct SymbolStats: Codable, Equatable, Sendable {
    public var attempts: Int
    public var correctCount: Int
    public var wrongCount: Int
    /// Consecutive correct answers. Reset to 0 on an incorrect answer.
    public var streak: Int
    public var lastPracticedAt: Date?

    public init(
        attempts: Int = 0,
        correctCount: Int = 0,
        wrongCount: Int = 0,
        streak: Int = 0,
        lastPracticedAt: Date? = nil
    ) {
        self.attempts = attempts
        self.correctCount = correctCount
        self.wrongCount = wrongCount
        self.streak = streak
        self.lastPracticedAt = lastPracticedAt
    }

    public var accuracy: Double {
        guard attempts > 0 else { return 0 }
        return Double(correctCount) / Double(attempts)
    }

    /// A symbol is mastered once the learner answers it correctly 3 times in a row
    /// with at least 80% overall accuracy. Mastered symbols are skipped in future quizzes.
    public var isMastered: Bool {
        streak >= MasteryStore.masteryStreakThreshold && accuracy >= MasteryStore.masteryAccuracyThreshold
    }

    public var statusLabel: String {
        if isMastered { return "已熟練" }
        if attempts == 0 { return "未練習" }
        return "練習中"
    }
}

/// Manages mastery state for all 37 Bopomofo symbols and generates adaptive quiz rounds.
public final class MasteryStore: @unchecked Sendable {
    public static let masteryStreakThreshold = 3
    public static let masteryAccuracyThreshold = 0.8

    private static let storageKey = "com.bopomofokids.mastery.v1"

    public private(set) var statsBySymbol: [String: SymbolStats]
    private let userDefaults: UserDefaults?

    public init(userDefaults: UserDefaults? = .standard) {
        self.userDefaults = userDefaults
        if let userDefaults,
           let data = userDefaults.data(forKey: Self.storageKey),
           let decoded = try? JSONDecoder().decode([String: SymbolStats].self, from: data) {
            self.statsBySymbol = decoded
        } else {
            self.statsBySymbol = [:]
        }
    }

    public func stats(for symbol: String) -> SymbolStats {
        statsBySymbol[symbol] ?? SymbolStats()
    }

    public func isMastered(_ symbol: String) -> Bool {
        stats(for: symbol).isMastered
    }

    public var masteredCount: Int {
        BopomofoData.all.filter { isMastered($0.symbol) }.count
    }

    public var remainingCount: Int {
        BopomofoData.all.count - masteredCount
    }

    @discardableResult
    public func recordResult(symbol: String, isCorrect: Bool, at date: Date = Date()) -> (becameMastered: Bool, stats: SymbolStats) {
        var current = stats(for: symbol)
        let wasMastered = current.isMastered
        current.attempts += 1
        if isCorrect {
            current.correctCount += 1
            current.streak += 1
        } else {
            current.wrongCount += 1
            current.streak = 0
        }
        current.lastPracticedAt = date
        statsBySymbol[symbol] = current
        save()
        return (!wasMastered && current.isMastered, current)
    }

    /// Generates an adaptive random quiz round.
    /// Mastered symbols remain in the pool by default, but with a much lower probability
    /// so learners mostly practice unfamiliar or missed symbols while still reviewing mastered ones.
    public func generateQuizRound(
        count: Int,
        includeMastered: Bool = true,
        category: BopomofoCategory? = nil
    ) -> [BopomofoEntry] {
        var rng = SystemRandomNumberGenerator()
        return generateQuizRound(
            count: count,
            includeMastered: includeMastered,
            category: category,
            using: &rng
        )
    }

    public func generateQuizRound<R: RandomNumberGenerator>(
        count: Int,
        includeMastered: Bool = true,
        category: BopomofoCategory? = nil,
        using rng: inout R
    ) -> [BopomofoEntry] {
        let basePool = BopomofoData.entries(in: category)
        let eligible = includeMastered ? basePool : basePool.filter { !isMastered($0.symbol) }
        guard !eligible.isEmpty, count > 0 else { return [] }

        var remaining = eligible
        var selected: [BopomofoEntry] = []
        let targetCount = min(count, remaining.count)

        for _ in 0..<targetCount {
            let weights = remaining.map { selectionWeight(for: $0.symbol) }
            let totalWeight = weights.reduce(0, +)
            let pick = Double.random(in: 0..<totalWeight, using: &rng)
            var running = 0.0
            var chosenIndex = remaining.count - 1
            for (idx, w) in weights.enumerated() {
                running += w
                if pick < running {
                    chosenIndex = idx
                    break
                }
            }
            selected.append(remaining.remove(at: chosenIndex))
        }
        return selected
    }

    /// Exposed selection weight so callers/tests can verify mastered symbols appear much less often.
    public func selectionWeight(for symbol: String) -> Double {
        let s = stats(for: symbol)
        if s.isMastered {
            return 0.25 // Still quizzed occasionally, but much lower probability
        }
        if s.attempts == 0 {
            return 3.0 // Unseen symbols appear promptly
        }
        // Higher weight for symbols with more mistakes or low streak
        let errorBoost = Double(s.wrongCount) * 2.0
        let streakPenalty = max(0.0, Double(Self.masteryStreakThreshold - s.streak)) * 0.8
        return max(0.5, 1.0 + errorBoost + streakPenalty)
    }

    /// Generates 4 shuffled multiple-choice options including the target entry.
    public func makeChoices(for target: BopomofoEntry, count: Int = 4) -> [BopomofoEntry] {
        var others = BopomofoData.all.filter { $0.symbol != target.symbol }
        // Prioritize distractors from the same category for a meaningful quiz.
        let sameCategory = others.filter { $0.category == target.category }.shuffled()
        let differentCategory = others.filter { $0.category != target.category }.shuffled()
        others = sameCategory + differentCategory
        let picked = Array(others.prefix(max(0, count - 1)))
        return (picked + [target]).shuffled()
    }

    public func resetAll() {
        statsBySymbol = [:]
        save()
    }

    public func resetSymbol(_ symbol: String) {
        statsBySymbol.removeValue(forKey: symbol)
        save()
    }

    private func save() {
        guard let userDefaults else { return }
        if let data = try? JSONEncoder().encode(statsBySymbol) {
            userDefaults.set(data, forKey: Self.storageKey)
        }
    }
}
