import XCTest
@testable import BopomofoCore

final class BopomofoCoreTests: XCTestCase {

    func testAll37SymbolsAreCompleteAndValid() {
        XCTAssertEqual(BopomofoData.all.count, 37)

        let symbols = Set(BopomofoData.all.map(\.symbol))
        XCTAssertEqual(symbols.count, 37, "All 37 Bopomofo symbols must be unique")

        XCTAssertEqual(BopomofoData.entries(in: .initial).count, 21)
        XCTAssertEqual(BopomofoData.entries(in: .medial).count, 3)
        XCTAssertEqual(BopomofoData.entries(in: .final).count, 13)

        for entry in BopomofoData.all {
            XCTAssertFalse(entry.word.isEmpty, "\(entry.symbol) should have a word")
            XCTAssertFalse(entry.syllables.isEmpty, "\(entry.symbol) should have Zhuyin syllables")
            XCTAssertFalse(entry.strokes.isEmpty, "\(entry.symbol) should have stroke definitions")

            for stroke in entry.strokes {
                XCTAssertGreaterThanOrEqual(stroke.points.count, 2, "\(entry.symbol) stroke \(stroke.id) needs >= 2 points")
                for p in stroke.points {
                    XCTAssertTrue((0.0...1.0).contains(p.x), "\(entry.symbol) x out of bounds: \(p.x)")
                    XCTAssertTrue((0.0...1.0).contains(p.y), "\(entry.symbol) y out of bounds: \(p.y)")
                }
            }
        }
    }

    func testUserRequestedWordCorrections() {
        let oEntry = BopomofoData.entry(for: "ㄛ")
        XCTAssertEqual(oEntry?.word, "婆婆")
        XCTAssertEqual(oEntry?.syllables.map(\.plainText), ["ㄆㄛˊ", "˙ㄆㄛ"])

        let eiEntry = BopomofoData.entry(for: "ㄟ")
        XCTAssertEqual(eiEntry?.word, "黑白")
        XCTAssertEqual(eiEntry?.syllables.map(\.plainText), ["ㄏㄟ", "ㄅㄞˊ"])

        // Ensure awkward words from original worksheet were replaced
        let allWords = Set(BopomofoData.all.map(\.word))
        XCTAssertFalse(allWords.contains("喔喔"))
        XCTAssertFalse(allWords.contains("欸嘿"))
        XCTAssertFalse(allWords.contains("哼歌"))
    }

    func testStrokeValidatorAcceptsAccurateStroke() {
        let validator = StrokeValidator()
        let yi = BopomofoData.entry(for: "ㄧ")!
        let drawn = [
            StrokePoint(0.20, 0.49),
            StrokePoint(0.50, 0.51),
            StrokePoint(0.80, 0.50)
        ]
        let result = validator.validate(userPoints: drawn, against: yi, strokeIndex: 0)
        XCTAssertTrue(result.isCorrect, "Expected valid stroke, got \(result)")
    }

    func testStrokeValidatorDetectsReversedDirection() {
        let validator = StrokeValidator()
        let yi = BopomofoData.entry(for: "ㄧ")!
        let reversed = [
            StrokePoint(0.82, 0.50),
            StrokePoint(0.50, 0.50),
            StrokePoint(0.18, 0.50)
        ]
        let result = validator.validate(userPoints: reversed, against: yi, strokeIndex: 0)
        if case .wrongDirection = result {
            // Expected
        } else {
            XCTFail("Expected .wrongDirection, got \(result)")
        }
    }

    func testStrokeValidatorDetectsWrongStartAndTooShort() {
        let validator = StrokeValidator()
        let mo = BopomofoData.entry(for: "ㄇ")!

        let tooShort = [StrokePoint(0.24, 0.24), StrokePoint(0.25, 0.25)]
        if case .tooShort = validator.validate(userPoints: tooShort, against: mo, strokeIndex: 0) {
            // Expected
        } else {
            XCTFail("Expected .tooShort")
        }

        let wrongStart = [
            StrokePoint(0.75, 0.24),
            StrokePoint(0.75, 0.78)
        ]
        if case .wrongStart = validator.validate(userPoints: wrongStart, against: mo, strokeIndex: 0) {
            // Expected
        } else {
            XCTFail("Expected .wrongStart")
        }
    }

    func testMasteryStoreExcludesMasteredSymbolsFromQuiz() {
        let store = MasteryStore(userDefaults: nil)

        // Mark ㄅ and ㄆ as mastered (3 consecutive correct answers each)
        for _ in 0..<3 {
            store.recordResult(symbol: "ㄅ", isCorrect: true)
            store.recordResult(symbol: "ㄆ", isCorrect: true)
        }
        XCTAssertTrue(store.isMastered("ㄅ"))
        XCTAssertTrue(store.isMastered("ㄆ"))
        XCTAssertEqual(store.masteredCount, 2)

        // Wrong answer resets streak so symbol is no longer mastered
        store.recordResult(symbol: "ㄆ", isCorrect: false)
        XCTAssertFalse(store.isMastered("ㄆ"))

        // Mastered symbol ㄅ has much lower selection weight than unseen symbols (still eligible for occasional review)
        XCTAssertLessThan(store.selectionWeight(for: "ㄅ"), store.selectionWeight(for: "ㄇ"))

        // When includeMastered is false, mastered symbol ㄅ is excluded completely
        var rng = SystemRandomNumberGenerator()
        for _ in 0..<10 {
            let round = store.generateQuizRound(count: 10, includeMastered: false, using: &rng)
            XCTAssertFalse(round.contains { $0.symbol == "ㄅ" }, "Mastered symbol ㄅ should be excluded when includeMastered is false")
            XCTAssertEqual(round.count, 10)
        }
    }

    func testMakeChoicesAlwaysContainsTargetAndIsUnique() {
        let store = MasteryStore(userDefaults: nil)
        let target = BopomofoData.entry(for: "ㄛ")!
        let choices = store.makeChoices(for: target, count: 4)
        XCTAssertEqual(choices.count, 4)
        XCTAssertEqual(Set(choices.map(\.symbol)).count, 4)
        XCTAssertTrue(choices.contains(where: { $0.symbol == "ㄛ" }))
    }
}
