import Foundation
import CoreGraphics

/// Categories of the 37 Bopomofo (Zhuyin) symbols.
public enum BopomofoCategory: String, CaseIterable, Codable, Sendable, Identifiable {
    case initial = "initial"   // 聲母 (21)
    case medial = "medial"     // 介符 (3)
    case final = "final"       // 韻母 (13)

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .initial: return "聲母"
        case .medial: return "介符"
        case .final: return "韻母"
        }
    }

    public var subtitle: String {
        switch self {
        case .initial: return "ㄅ～ㄙ（21個）"
        case .medial: return "ㄧ、ㄨ、ㄩ（3個）"
        case .final: return "ㄚ～ㄦ（13個）"
        }
    }
}

/// A single syllable with stacked Zhuyin characters and an optional tone mark.
public struct ZhuyinSyllable: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    /// The Chinese character represented by this syllable.
    public let hanzi: String
    /// Individual Zhuyin symbols stacked vertically (without tone mark).
    public let symbols: [String]
    /// Tone mark: "", "ˊ", "ˇ", "ˋ", or "˙" (light tone, rendered above).
    public let tone: String

    public init(hanzi: String, symbols: [String], tone: String = "") {
        self.id = "\(hanzi)-\(symbols.joined())-\(tone)"
        self.hanzi = hanzi
        self.symbols = symbols
        self.tone = tone
    }

    public var isLightTone: Bool { tone == "˙" }

    public var plainText: String {
        if isLightTone {
            return tone + symbols.joined()
        }
        return symbols.joined() + tone
    }
}

/// A single normalized point in the `[0, 1] x [0, 1]` writing box.
public struct StrokePoint: Codable, Hashable, Sendable {
    public let x: Double
    public let y: Double

    public init(_ x: Double, _ y: Double) {
        self.x = x
        self.y = y
    }

    public var cgPoint: CGPoint {
        CGPoint(x: x, y: y)
    }

    public static func from(_ point: CGPoint, in size: CGSize) -> StrokePoint {
        let w = max(size.width, 1)
        let h = max(size.height, 1)
        return StrokePoint(
            Double(point.x / w),
            Double(point.y / h)
        )
    }

    public func scaled(to size: CGSize) -> CGPoint {
        CGPoint(x: x * Double(size.width), y: y * Double(size.height))
    }
}

/// A canonical stroke defined by ordered normalized waypoints.
public struct StrokeDefinition: Codable, Hashable, Sendable, Identifiable {
    public let id: Int
    /// Ordered waypoints from stroke start to stroke end in `[0, 1] x [0, 1]`.
    public let points: [StrokePoint]
    /// Short kid-friendly hint in Traditional Chinese (e.g. "由左向右橫過去再往下折").
    public let hint: String

    public init(id: Int, points: [StrokePoint], hint: String) {
        self.id = id
        self.points = points
        self.hint = hint
    }

    public var startPoint: StrokePoint { points.first ?? StrokePoint(0.5, 0.5) }
    public var endPoint: StrokePoint { points.last ?? StrokePoint(0.5, 0.5) }
}

/// One of the 37 Bopomofo learning cards.
public struct BopomofoEntry: Codable, Hashable, Sendable, Identifiable {
    public let id: String          // The symbol itself, e.g. "ㄅ"
    public let order: Int          // Standard order 1...37
    public let symbol: String
    public let category: BopomofoCategory
    public let groupTitle: String  // e.g. "雙唇音與唇齒音"
    public let word: String        // Everyday kid-friendly word, e.g. "婆婆"
    public let syllables: [ZhuyinSyllable]
    public let wordCategory: String // e.g. "家人稱謂"
    public let emoji: String       // Visual cue for kids
    /// Friendly phonetic prompt spoken by TTS when introducing the symbol.
    public let speakCue: String
    /// Canonical stroke order in normalized `[0, 1] x [0, 1]` coordinates.
    public let strokes: [StrokeDefinition]

    public init(
        order: Int,
        symbol: String,
        category: BopomofoCategory,
        groupTitle: String,
        word: String,
        syllables: [ZhuyinSyllable],
        wordCategory: String,
        emoji: String,
        speakCue: String,
        strokes: [StrokeDefinition]
    ) {
        self.id = symbol
        self.order = order
        self.symbol = symbol
        self.category = category
        self.groupTitle = groupTitle
        self.word = word
        self.syllables = syllables
        self.wordCategory = wordCategory
        self.emoji = emoji
        self.speakCue = speakCue
        if let snapped = BopomofoSnappedStrokes.bySymbol[symbol], snapped.count == strokes.count {
            self.strokes = zip(strokes, snapped).map { original, pts in
                StrokeDefinition(id: original.id, points: pts, hint: original.hint)
            }
        } else {
            self.strokes = strokes
        }
    }

    public var strokeCount: Int { strokes.count }
}
