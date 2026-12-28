import Foundation
import CoreGraphics

/// Result of validating a single handwritten stroke against the expected stroke.
public enum StrokeValidationResult: Equatable, Sendable {
    case correct(score: Double)
    case tooShort(message: String)
    case wrongDirection(message: String)
    case wrongStart(message: String)
    case wrongShape(message: String)
    case alreadyCompleted(message: String)

    public var isCorrect: Bool {
        if case .correct = self { return true }
        return false
    }

    public var feedbackMessage: String {
        switch self {
        case .correct:
            return "很棒！這一筆寫對了！"
        case .tooShort(let message),
             .wrongDirection(let message),
             .wrongStart(let message),
             .wrongShape(let message),
             .alreadyCompleted(let message):
            return message
        }
    }
}

/// Validates kid-friendly handwritten strokes drawn inside a normalized `[0, 1] x [0, 1]` box.
public struct StrokeValidator: Sendable {
    public var sampleCount: Int
    /// Maximum allowed distance from the expected stroke start point (normalized).
    public var startTolerance: Double
    /// Maximum allowed average point-to-point distance between user and expected stroke.
    public var averageDistanceTolerance: Double
    /// Minimum normalized path length required to evaluate a stroke.
    public var minimumLength: Double

    public init(
        sampleCount: Int = 24,
        startTolerance: Double = 0.16,
        averageDistanceTolerance: Double = 0.14,
        minimumLength: Double = 0.08
    ) {
        self.sampleCount = sampleCount
        self.startTolerance = startTolerance
        self.averageDistanceTolerance = averageDistanceTolerance
        self.minimumLength = minimumLength
    }

    /// Evaluates the user's drawn stroke against `expectedStrokeIndex` of `entry`.
    public func validate(
        userPoints: [StrokePoint],
        against entry: BopomofoEntry,
        strokeIndex: Int
    ) -> StrokeValidationResult {
        guard strokeIndex < entry.strokes.count else {
            return .alreadyCompleted(message: "這個符號已經寫完囉！")
        }
        return validate(userPoints: userPoints, expected: entry.strokes[strokeIndex])
    }

    /// Evaluates the user's drawn stroke against a single canonical `StrokeDefinition`.
    public func validate(
        userPoints: [StrokePoint],
        expected: StrokeDefinition
    ) -> StrokeValidationResult {
        guard userPoints.count >= 2 else {
            return .tooShort(message: "筆畫太短囉，請再畫長一點試試看！")
        }

        let length = polylineLength(userPoints)
        guard length >= minimumLength else {
            return .tooShort(message: "筆畫太短囉，請跟著提示再畫一次！")
        }

        let resampledUser = resample(userPoints, count: sampleCount)
        let resampledExpected = resample(expected.points, count: sampleCount)

        let forwardDistance = averageDistance(resampledUser, resampledExpected)
        let reverseDistance = averageDistance(resampledUser.reversed(), resampledExpected)

        let startDist = distance(resampledUser[0], resampledExpected[0])
        let endDist = distance(resampledUser[sampleCount - 1], resampledExpected[sampleCount - 1])

        // Detect reversed stroke direction first so kids get a clear tip.
        if reverseDistance + 0.05 < forwardDistance && reverseDistance <= averageDistanceTolerance * 1.15 {
            return .wrongDirection(message: "方向相反囉！請從亮點①開始，跟著橘色箭頭畫。")
        }

        if startDist > startTolerance {
            return .wrongStart(message: "起點位置有點偏囉！請從橘色亮點開始寫。")
        }

        let maxDist = maxDistance(resampledUser, resampledExpected)
        let isValid = forwardDistance <= averageDistanceTolerance && maxDist <= 0.24 && endDist <= 0.20

        if isValid {
            let normalizedScore = max(0.0, min(1.0, 1.0 - (forwardDistance / averageDistanceTolerance) * 0.5))
            return .correct(score: normalizedScore)
        }

        if !expected.hint.isEmpty {
            return .wrongShape(message: "形狀不太一樣喔！提醒：\(expected.hint)")
        }
        return .wrongShape(message: "形狀不太一樣喔！請看著橘色提示再試一次。")
    }

    // MARK: - Geometry Helpers

    public func polylineLength(_ points: [StrokePoint]) -> Double {
        guard points.count > 1 else { return 0 }
        var total = 0.0
        for i in 1..<points.count {
            total += distance(points[i - 1], points[i])
        }
        return total
    }

    public func resample(_ points: [StrokePoint], count: Int) -> [StrokePoint] {
        guard !points.isEmpty else { return [] }
        guard points.count > 1, count > 1 else {
            return Array(repeating: points[0], count: count)
        }

        let totalLength = polylineLength(points)
        guard totalLength > 1e-6 else {
            return Array(repeating: points[0], count: count)
        }

        let interval = totalLength / Double(count - 1)
        var result: [StrokePoint] = [points[0]]
        var accumulated = 0.0
        var working = points
        var i = 1

        while i < working.count {
            let prev = working[i - 1]
            let curr = working[i]
            let seg = distance(prev, curr)
            if accumulated + seg >= interval && seg > 1e-9 {
                let ratio = (interval - accumulated) / seg
                let interpolated = StrokePoint(
                    prev.x + ratio * (curr.x - prev.x),
                    prev.y + ratio * (curr.y - prev.y)
                )
                result.append(interpolated)
                working.insert(interpolated, at: i)
                accumulated = 0.0
            } else {
                accumulated += seg
            }
            i += 1
        }

        while result.count < count {
            result.append(points.last!)
        }
        return Array(result.prefix(count))
    }

    private func averageDistance(_ a: [StrokePoint], _ b: [StrokePoint]) -> Double {
        let n = min(a.count, b.count)
        guard n > 0 else { return .infinity }
        var sum = 0.0
        for i in 0..<n {
            sum += distance(a[i], b[i])
        }
        return sum / Double(n)
    }

    private func maxDistance(_ a: [StrokePoint], _ b: [StrokePoint]) -> Double {
        let n = min(a.count, b.count)
        guard n > 0 else { return .infinity }
        var maximum = 0.0
        for i in 0..<n {
            let d = distance(a[i], b[i])
            if d > maximum { maximum = d }
        }
        return maximum
    }

    private func distance(_ a: StrokePoint, _ b: StrokePoint) -> Double {
        let dx = a.x - b.x
        let dy = a.y - b.y
        return (dx * dx + dy * dy).squareRoot()
    }
}
