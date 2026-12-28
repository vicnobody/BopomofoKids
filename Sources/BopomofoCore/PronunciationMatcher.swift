import Foundation

/// Result of comparing a student's recognized spoken text against a target Bopomofo symbol.
public struct PronunciationMatchResult: Equatable, Sendable {
    public let isCorrect: Bool
    public let score: Int
    public let heardText: String
    public let detectedPinyin: String
    public let feedback: String

    public init(isCorrect: Bool, score: Int, heardText: String, detectedPinyin: String = "", feedback: String) {
        self.isCorrect = isCorrect
        self.score = score
        self.heardText = heardText
        self.detectedPinyin = detectedPinyin
        self.feedback = feedback
    }
}

/// Evaluates `zh-TW` speech-recognition output against all 37 Bopomofo symbols using:
/// 1. Standard MOE homophone (呼讀音) matching
/// 2. Built-in `CFStringTransform` Mandarin Pinyin conversion (tone-aware & toneless!)
/// 3. Partial initial/final credit so kids don't get harsh 0s when only the tone differs,
///    while still catching confusable pairs (`ㄅ/ㄆ`, `ㄉ/ㄊ`, `ㄍ/ㄎ`, `ㄐ/ㄑ`, `ㄓ/ㄔ`, `ㄗ/ㄘ`).
public enum PronunciationMatcher {
    /// Expected standard reading syllable (toneless pinyin) and category key for each symbol.
    private static let expectedPinyin: [String: (syllable: String, initial: String, isFinal: Bool)] = [
        // 聲母 (21) — standard MOE 呼讀音
        "ㄅ": ("bo", "b", false),
        "ㄆ": ("po", "p", false),
        "ㄇ": ("mo", "m", false),
        "ㄈ": ("fo", "f", false),
        "ㄉ": ("de", "d", false),
        "ㄊ": ("te", "t", false),
        "ㄋ": ("ne", "n", false),
        "ㄌ": ("le", "l", false),
        "ㄍ": ("ge", "g", false),
        "ㄎ": ("ke", "k", false),
        "ㄏ": ("he", "h", false),
        "ㄐ": ("ji", "j", false),
        "ㄑ": ("qi", "q", false),
        "ㄒ": ("xi", "x", false),
        "ㄓ": ("zhi", "zh", false),
        "ㄔ": ("chi", "ch", false),
        "ㄕ": ("shi", "sh", false),
        "ㄖ": ("ri", "r", false),
        "ㄗ": ("zi", "z", false),
        "ㄘ": ("ci", "c", false),
        "ㄙ": ("si", "s", false),
        // 介符 (3)
        "ㄧ": ("yi", "yi", true),
        "ㄨ": ("wu", "wu", true),
        "ㄩ": ("yu", "yu", true),
        // 韻母 (13)
        "ㄚ": ("a", "a", true),
        "ㄛ": ("o", "o", true),
        "ㄜ": ("e", "e", true),
        "ㄝ": ("e", "e", true),
        "ㄞ": ("ai", "ai", true),
        "ㄟ": ("ei", "ei", true),
        "ㄠ": ("ao", "ao", true),
        "ㄡ": ("ou", "ou", true),
        "ㄢ": ("an", "an", true),
        "ㄣ": ("en", "en", true),
        "ㄤ": ("ang", "ang", true),
        "ㄥ": ("eng", "eng", true),
        "ㄦ": ("er", "er", true)
    ]

    public static let homophonesBySymbol: [String: Set<String>] = [
        "ㄅ": ["ㄅ", "波", "玻", "撥", "播", "剝", "缽", "菠", "啵", "ㄅㄛ", "bo"],
        "ㄆ": ["ㄆ", "坡", "潑", "ㄆㄛ", "po"],
        "ㄇ": ["ㄇ", "摸", "ㄇㄛ", "mo"],
        "ㄈ": ["ㄈ", "佛", "ㄈㄛ", "fo"],
        "ㄉ": ["ㄉ", "得", "德", "ㄉㄜ", "de", "的"],
        "ㄊ": ["ㄊ", "特", "ㄊㄜ", "te"],
        "ㄋ": ["ㄋ", "呢", "ㄋㄜ", "ne"],
        "ㄌ": ["ㄌ", "勒", "了", "ㄌㄜ", "le"],
        "ㄍ": ["ㄍ", "哥", "歌", "割", "擱", "戈", "鴿", "ㄍㄜ", "ge"],
        "ㄎ": ["ㄎ", "科", "顆", "棵", "磕", "柯", "ㄎㄜ", "ke"],
        "ㄏ": ["ㄏ", "喝", "呵", "ㄏㄜ", "he"],
        "ㄐ": ["ㄐ", "基", "雞", "積", "機", "肌", "激", "ㄐㄧ", "ji"],
        "ㄑ": ["ㄑ", "七", "欺", "漆", "妻", "期", "ㄑㄧ", "qi"],
        "ㄒ": ["ㄒ", "西", "希", "稀", "吸", "析", "夕", "悉", "溪", "ㄒㄧ", "xi"],
        "ㄓ": ["ㄓ", "知", "支", "枝", "織", "脂", "汁", "之", "隻", "zhi"],
        "ㄔ": ["ㄔ", "吃", "癡", "痴", "chi"],
        "ㄕ": ["ㄕ", "詩", "師", "獅", "失", "濕", "施", "shi"],
        "ㄖ": ["ㄖ", "日", "ri"],
        "ㄗ": ["ㄗ", "資", "姿", "滋", "咨", "諮", "zi"],
        "ㄘ": ["ㄘ", "雌", "疵", "ci"],
        "ㄙ": ["ㄙ", "思", "絲", "司", "私", "斯", "撕", "si"],
        "ㄧ": ["ㄧ", "衣", "一", "依", "醫", "伊", "yi", "1"],
        "ㄨ": ["ㄨ", "烏", "屋", "污", "wu", "5"],
        "ㄩ": ["ㄩ", "迂", "淤", "魚", "yu", "ü"],
        "ㄚ": ["ㄚ", "阿", "啊", "呀", "a"],
        "ㄛ": ["ㄛ", "喔", "哦", "噢", "o"],
        "ㄜ": ["ㄜ", "婀", "蛾", "鵝", "額", "e"],
        "ㄝ": ["ㄝ", "欸", "耶", "爺", "eh"],
        "ㄞ": ["ㄞ", "哀", "埃", "挨", "唉", "哎", "ai"],
        "ㄟ": ["ㄟ", "欸", "ei"],
        "ㄠ": ["ㄠ", "凹", "熬", "ao"],
        "ㄡ": ["ㄡ", "歐", "毆", "鷗", "ou"],
        "ㄢ": ["ㄢ", "安", "氨", "鞍", "an"],
        "ㄣ": ["ㄣ", "恩", "摁", "en"],
        "ㄤ": ["ㄤ", "骯", "ang"],
        "ㄥ": ["ㄥ", "哼", "亨", "eng"],
        "ㄦ": ["ㄦ", "兒", "而", "耳", "爾", "二", "er", "2"]
    ]

    /// Compact list of standard single-character Mandarin homophones for all 37 Bopomofo symbols,
    /// passed to `SFSpeechAudioBufferRecognitionRequest.contextualStrings` so Apple's `zh-TW`
    /// recognizer favors Bopomofo readings (`ㄗ/ㄘ/ㄜ`, etc.) over random filler words or digits.
    public static let allContextualStrings: [String] = [
        "ㄅ", "波", "坡", "ㄆ", "摸", "ㄇ", "佛", "ㄈ",
        "得", "ㄉ", "特", "ㄊ", "呢", "ㄋ", "勒", "ㄌ",
        "哥", "ㄍ", "科", "ㄎ", "喝", "ㄏ",
        "基", "ㄐ", "七", "ㄑ", "西", "ㄒ",
        "知", "ㄓ", "吃", "ㄔ", "詩", "ㄕ", "日", "ㄖ",
        "資", "滋", "字", "ㄗ",
        "雌", "詞", "慈", "次", "ㄘ",
        "思", "絲", "ㄙ",
        "衣", "一", "ㄧ", "烏", "屋", "ㄨ", "迂", "魚", "ㄩ",
        "阿", "ㄚ", "喔", "ㄛ",
        "婀", "鵝", "額", "呃", "餓", "ㄜ",
        "耶", "ㄝ", "哀", "ㄞ", "欸", "ㄟ",
        "凹", "ㄠ", "歐", "ㄡ", "安", "ㄢ", "恩", "ㄣ",
        "骯", "ㄤ", "哼", "ㄥ", "兒", "ㄦ"
    ]

    /// Evaluates ranked ASR transcription candidates against `target`.
    /// Checks `bestTranscription` first; if Apple's #1 guess missed due to single-syllable ambiguity
    /// (common for `ㄗ`, `ㄘ`, `ㄜ`), checks top alternatives for an exact syllable/homophone match (`score >= 90`).
    public static func evaluateCandidates(candidates: [String], target: BopomofoEntry) -> PronunciationMatchResult {
        let unique = candidates
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        guard let first = unique.first else {
            return evaluate(transcript: "", target: target)
        }

        let primary = evaluate(transcript: first, target: target)
        if primary.isCorrect {
            return primary
        }

        // Check alternative hypotheses from Apple's recognizer for an exact syllable or homophone match
        for alt in unique.dropFirst().prefix(4) {
            let altResult = evaluate(transcript: alt, target: target)
            if altResult.isCorrect && altResult.score >= 90 {
                let adjustedScore = min(altResult.score, 90)
                let pinyinNote = altResult.detectedPinyin.isEmpty ? "" : "(\(altResult.detectedPinyin))"
                return PronunciationMatchResult(
                    isCorrect: true,
                    score: adjustedScore,
                    heardText: altResult.heardText,
                    detectedPinyin: altResult.detectedPinyin,
                    feedback: "對囉！辨識到「\(altResult.heardText)」\(pinyinNote)"
                )
            }
        }

        // Keep primary failure message and include alternate guesses so user can inspect what iPad heard
        let others = Array(unique.dropFirst().prefix(3)).filter { normalize($0) != primary.heardText }
        if others.isEmpty {
            return primary
        }
        return PronunciationMatchResult(
            isCorrect: false,
            score: 0,
            heardText: primary.heardText,
            detectedPinyin: primary.detectedPinyin,
            feedback: "\(primary.feedback)（候選：\(others.joined(separator: "、"))）"
        )
    }

    /// Evaluates a recognized transcript against a target `BopomofoEntry` with Pinyin & tone analysis.
    public static func evaluate(transcript: String, target: BopomofoEntry) -> PronunciationMatchResult {
        let cleaned = normalize(transcript)
        guard !cleaned.isEmpty else {
            return PronunciationMatchResult(
                isCorrect: false,
                score: 0,
                heardText: "",
                detectedPinyin: "",
                feedback: "沒有收到聲音喔，請靠近 iPad 大聲唸一次！"
            )
        }

        let homophones = homophonesBySymbol[target.symbol] ?? [target.symbol]
        let (tonedPinyin, plainPinyin) = toPinyin(cleaned)
        let firstSyllable = plainPinyin.split(separator: " ").first.map(String.init) ?? plainPinyin
        let firstToned = tonedPinyin.split(separator: " ").first.map(String.init) ?? tonedPinyin

        // 1. Exact Bopomofo symbol or standard first-tone homophone (e.g. 波 for ㄅ) -> 100
        if homophones.contains(cleaned) {
            return PronunciationMatchResult(
                isCorrect: true,
                score: 100,
                heardText: cleaned,
                detectedPinyin: tonedPinyin,
                feedback: "完全正確！聽到「\(cleaned)」(\(firstToned))"
            )
        }

        // 2. Spoke the example word (e.g. 爸爸 for ㄅ) -> 95
        if cleaned == target.word || cleaned.contains(target.word) {
            return PronunciationMatchResult(
                isCorrect: true,
                score: 95,
                heardText: cleaned,
                detectedPinyin: tonedPinyin,
                feedback: "很棒！有唸出「\(target.word)」喔！"
            )
        }

        // 3. Pinyin-based analysis using CFStringTransform (handles ANY Chinese homophone & tone!)
        if let spec = expectedPinyin[target.symbol] {
            let syllables = plainPinyin.split(separator: " ").map(String.init)

            // 3a. Exact syllable match ignoring tone (e.g. 伯/博/薄/撥 all become "bo" for ㄅ) -> 90
            if syllables.contains(spec.syllable) || firstSyllable == spec.syllable {
                let toneNote = toneLabel(for: firstToned)
                let detail = toneNote.isEmpty ? tonedPinyin : "\(tonedPinyin)，\(toneNote)"
                return PronunciationMatchResult(
                    isCorrect: true,
                    score: 90,
                    heardText: cleaned,
                    detectedPinyin: tonedPinyin,
                    feedback: "讀音對囉！聽到「\(cleaned)」(\(detail))，聲調再調整一下就滿分！"
                )
            }

            // 3b. Partial match for finals/medials (e.g. "我" for ㄛ, "也" for ㄝ, "喝" for ㄜ)
            if spec.isFinal {
                let targetVowel = spec.syllable
                let isExactSpecialFinal: Bool =
                    (targetVowel == "o" && firstSyllable == "wo")
                    || (target.symbol == "ㄝ" && (firstSyllable == "ye" || firstSyllable == "ei" || firstSyllable.hasSuffix("ie") || firstSyllable.hasSuffix("ue")))
                    || (targetVowel == "ei" && firstSyllable == "e")
                    || (targetVowel == "yi" && firstSyllable == "i")
                    || (targetVowel == "wu" && firstSyllable == "u")
                    || (targetVowel == "yu" && (firstSyllable == "v" || firstSyllable == "yv"))
                // Exclude compound finals that happen to share the last letter (e.g. "ao" ending in "o" for ㄛ)
                let isSuffixMatch: Bool = {
                    if targetVowel == "o" && firstSyllable.hasSuffix("ao") { return false }
                    if targetVowel == "e" && target.symbol == "ㄜ" && (firstSyllable == "ye" || firstSyllable.hasSuffix("ie") || firstSyllable.hasSuffix("ue")) { return false }
                    return firstSyllable.hasSuffix(targetVowel)
                }()
                if isExactSpecialFinal || isSuffixMatch {
                    let toneNote = toneLabel(for: firstToned)
                    let detail = toneNote.isEmpty ? tonedPinyin : "\(tonedPinyin)，\(toneNote)"
                    return PronunciationMatchResult(
                        isCorrect: true,
                        score: 80,
                        heardText: cleaned,
                        detectedPinyin: tonedPinyin,
                        feedback: "韻母正確！聽到「\(cleaned)」(\(detail))"
                    )
                }
            } else {
                let detectedInitial = extractInitial(from: firstSyllable)

                // 3c. Relaxed iPad-mic tolerance specifically for `ㄘ` (high-frequency affricate burst):
                //     Apple's `zh-TW` mic model frequently drops or bends the sharp "ts" puff into `吃/池` (chi)
                //     or `絲/四` (si), or English `c/ts/tz`. Accept gently with coaching rather than a harsh 0.
                if target.symbol == "ㄘ" {
                    let isRelaxedCi = cleaned == "c" || cleaned == "ts" || cleaned == "tz"
                        || firstSyllable.hasPrefix("ch")
                        || firstSyllable.hasPrefix("s")
                        || detectedInitial == "c"
                    if isRelaxedCi {
                        let toneNote = toneLabel(for: firstToned)
                        let detail = toneNote.isEmpty ? tonedPinyin : "\(tonedPinyin)，\(toneNote)"
                        return PronunciationMatchResult(
                            isCorrect: true,
                            score: 80,
                            heardText: cleaned,
                            detectedPinyin: tonedPinyin,
                            feedback: "過關！聽到「\(cleaned)」(\(detail))，看右邊動畫：舌尖平抵門牙縫、大力吹氣就更標準！"
                        )
                    }
                }

                // 3d. For other initials: strictly separate aspirated/unaspirated pairs (b/p, d/t, g/k, j/q, zh/ch, z/c)
                //     Only award partial credit (75) if the INITIAL consonant strictly matches!
                if let detectedInitial, detectedInitial == spec.initial {
                    let toneNote = toneLabel(for: firstToned)
                    let detail = toneNote.isEmpty ? tonedPinyin : "\(tonedPinyin)，\(toneNote)"
                    return PronunciationMatchResult(
                        isCorrect: true,
                        score: 75,
                        heardText: cleaned,
                        detectedPinyin: tonedPinyin,
                        feedback: "聲母對囉！聽到「\(cleaned)」(\(detail))"
                    )
                }
            }
        }

        let wrongTone = toneLabel(for: firstToned)
        let wrongDetail = wrongTone.isEmpty ? tonedPinyin : "\(tonedPinyin)，\(wrongTone)"
        return PronunciationMatchResult(
            isCorrect: false,
            score: 0,
            heardText: cleaned,
            detectedPinyin: tonedPinyin,
            feedback: "不太一樣喔，聽到「\(cleaned)」(\(wrongDetail))"
        )
    }

    /// Detects Mandarin tone from a toned Pinyin syllable generated by `CFStringTransform`.
    public static func toneLabel(for tonedSyllable: String) -> String {
        guard !tonedSyllable.isEmpty else { return "" }
        let nfd = tonedSyllable.decomposedStringWithCanonicalMapping
        for scalar in nfd.unicodeScalars {
            switch scalar.value {
            case 0x0304: return "一聲"
            case 0x0301: return "二聲"
            case 0x030C: return "三聲"
            case 0x0300: return "四聲"
            default: continue
            }
        }
        return "輕聲"
    }

    /// Converts Chinese text into `(tonedPinyin, tonelessLowercasePinyin)` via `CFStringTransform`.
    public static func toPinyin(_ text: String) -> (toned: String, plain: String) {
        let mutableToned = NSMutableString(string: text)
        CFStringTransform(mutableToned, nil, kCFStringTransformToLatin, false)
        let toned = (mutableToned as String).trimmingCharacters(in: .whitespacesAndNewlines)

        let mutablePlain = NSMutableString(string: toned)
        CFStringTransform(mutablePlain, nil, kCFStringTransformStripDiacritics, false)
        let plain = (mutablePlain as String).lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        return (toned, plain)
    }

    private static func extractInitial(from syllable: String) -> String? {
        for digraph in ["zh", "ch", "sh"] {
            if syllable.hasPrefix(digraph) { return digraph }
        }
        guard let first = syllable.first else { return nil }
        return String(first)
    }

    private static func normalize(_ raw: String) -> String {
        let trimSet = CharacterSet.whitespacesAndNewlines
            .union(.punctuationCharacters)
        return raw
            .trimmingCharacters(in: trimSet)
            .lowercased()
            .replacingOccurrences(of: " ", with: "")
    }
}
