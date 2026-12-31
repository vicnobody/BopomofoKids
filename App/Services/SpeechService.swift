import Foundation
import AVFoundation

/// Plays official Taiwan Ministry of Education studio recordings (CC BY 4.0) for ALL 37
/// Bopomofo symbols — Apple TTS is NEVER used to pronounce any Bopomofo symbol anywhere in the app.
/// User-selectable `zh-TW` TTS (defaulting to Meijia) is used only for whole Chinese words,
/// prompt framing, scores, and mouth-shape coaching tips.
@MainActor
final class SpeechService: NSObject, ObservableObject {
    private static let voiceIdKey = "com.bopomofokids.voiceId"
    private static let rateKey = "com.bopomofokids.speechRate"

    /// Verified mapping from MOE《國語注音符號手冊》(`F1.WAV`–`F37.WAV`, CC BY 4.0).
    /// Order: 21 initials (`ㄅ–ㄙ`), 13 finals (`ㄚ–ㄦ`), 3 medials (`ㄧ–ㄩ`).
    private static let moeAudioFileBySymbol: [String: String] = [
        "ㄅ": "moe_01", "ㄆ": "moe_02", "ㄇ": "moe_03", "ㄈ": "moe_04",
        "ㄉ": "moe_05", "ㄊ": "moe_06", "ㄋ": "moe_07", "ㄌ": "moe_08",
        "ㄍ": "moe_09", "ㄎ": "moe_10", "ㄏ": "moe_11",
        "ㄐ": "moe_12", "ㄑ": "moe_13", "ㄒ": "moe_14",
        "ㄓ": "moe_15", "ㄔ": "moe_16", "ㄕ": "moe_17", "ㄖ": "moe_18",
        "ㄗ": "moe_19", "ㄘ": "moe_20", "ㄙ": "moe_21",
        "ㄚ": "moe_22", "ㄛ": "moe_23", "ㄜ": "moe_24", "ㄝ": "moe_25",
        "ㄞ": "moe_26", "ㄟ": "moe_27", "ㄠ": "moe_28", "ㄡ": "moe_29",
        "ㄢ": "moe_30", "ㄣ": "moe_31", "ㄤ": "moe_32", "ㄥ": "moe_33", "ㄦ": "moe_34",
        "ㄧ": "moe_35", "ㄨ": "moe_36", "ㄩ": "moe_37"
    ]

    private enum PlaybackStep {
        case moeSymbol(String)
        case tts(String, rate: Float, pitch: Float)
        case pause(TimeInterval)
    }

    private let synthesizer = AVSpeechSynthesizer()
    private var moePlayer: AVAudioPlayer?
    private var queue: [PlaybackStep] = []
    private var queueGeneration: Int = 0
    private var pendingPauseWorkItem: DispatchWorkItem?

    @Published var selectedVoiceId: String {
        didSet {
            UserDefaults.standard.set(selectedVoiceId, forKey: Self.voiceIdKey)
        }
    }

    @Published var speechRate: Float {
        didSet {
            UserDefaults.standard.set(speechRate, forKey: Self.rateKey)
        }
    }

    /// All Taiwan Mandarin voices currently installed on this device.
    var availableVoices: [AVSpeechSynthesisVoice] {
        AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language.lowercased().hasPrefix("zh-tw") }
            .sorted { a, b in
                let aSiri = a.identifier.lowercased().contains("siri")
                let bSiri = b.identifier.lowercased().contains("siri")
                if aSiri != bSiri { return !aSiri }
                if a.quality.rawValue != b.quality.rawValue {
                    return a.quality.rawValue > b.quality.rawValue
                }
                return a.name < b.name
            }
    }

    override init() {
        let savedVoice = UserDefaults.standard.string(forKey: Self.voiceIdKey) ?? ""
        let savedRate = UserDefaults.standard.float(forKey: Self.rateKey)
        self.speechRate = savedRate > 0 ? savedRate : 0.42
        if !savedVoice.isEmpty, AVSpeechSynthesisVoice(identifier: savedVoice) != nil {
            self.selectedVoiceId = savedVoice
        } else {
            self.selectedVoiceId = Self.defaultTaiwanVoice()?.identifier ?? ""
        }
        super.init()
        synthesizer.delegate = self
    }

    private var activeVoice: AVSpeechSynthesisVoice? {
        if !selectedVoiceId.isEmpty, let voice = AVSpeechSynthesisVoice(identifier: selectedVoiceId) {
            return voice
        }
        return Self.defaultTaiwanVoice()
    }

    private static func defaultTaiwanVoice() -> AVSpeechSynthesisVoice? {
        let zhTW = AVSpeechSynthesisVoice.speechVoices().filter {
            $0.language.lowercased().hasPrefix("zh-tw")
        }
        let nonSiri = zhTW.filter { !$0.identifier.lowercased().contains("siri") }
        let candidates = nonSiri.isEmpty ? zhTW : nonSiri
        // Explicitly prefer Meijia (Option A) when installed.
        let meijia = candidates.filter { $0.name.lowercased().contains("meijia") || $0.identifier.lowercased().contains("meijia") }
        let preferredPool = meijia.isEmpty ? candidates : meijia
        if let premium = preferredPool.first(where: { $0.quality == .premium }) { return premium }
        if let enhanced = preferredPool.first(where: { $0.quality == .enhanced }) { return enhanced }
        return preferredPool.first ?? AVSpeechSynthesisVoice(language: "zh-TW")
    }

    // MARK: - Public Playback API

    func speak(_ text: String, rate: Float? = nil, pitch: Float = 1.02) {
        enqueueAndPlay([.tts(text, rate: rate ?? speechRate, pitch: pitch)])
    }

    /// Always plays the official Taiwan MOE studio recording for the isolated symbol.
    func speakSymbol(_ symbol: String) {
        enqueueAndPlay([.moeSymbol(symbol)])
    }

    /// Plays the official MOE studio recording first, then speaks the mouth/tongue coaching tip.
    func speakSymbolWithTip(_ symbol: String, tip: String) {
        let cleanedTip = tip.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedTip.isEmpty else {
            speakSymbol(symbol)
            return
        }
        enqueueAndPlay([
            .moeSymbol(symbol),
            .pause(0.18),
            .tts(cleanedTip, rate: max(0.38, speechRate), pitch: 1.03)
        ])
    }

    @discardableResult
    func playMOESymbol(_ symbol: String) -> Bool {
        guard Self.moeAudioFileBySymbol[symbol] != nil else { return false }
        enqueueAndPlay([.moeSymbol(symbol)])
        return true
    }

    func speakWord(_ word: String) {
        enqueueAndPlay([.tts(word, rate: speechRate, pitch: 1.02)])
    }

    /// Speaks the example word via TTS, then plays the official MOE recording for the symbol.
    func speakPracticeIntro(word: String, symbol: String) {
        enqueueAndPlay([
            .tts(word, rate: speechRate, pitch: 1.02),
            .pause(0.15),
            .moeSymbol(symbol)
        ])
    }

    /// Quiz prompt with the official MOE recording spliced in for the target symbol.
    func speakQuizPrompt(word: String, symbol: String, isHandwriting: Bool) {
        if isHandwriting {
            enqueueAndPlay([
                .tts("請寫寫看，\(word)", rate: speechRate, pitch: 1.02),
                .pause(0.15),
                .moeSymbol(symbol)
            ])
        } else {
            enqueueAndPlay([
                .tts("聽聽看，\(word)", rate: speechRate, pitch: 1.02),
                .pause(0.15),
                .moeSymbol(symbol),
                .pause(0.12),
                .tts("是哪一個呢？", rate: speechRate, pitch: 1.02)
            ])
        }
    }

    /// Speaks wrong-answer score feedback followed by the official MOE recording for the symbol.
    func speakScoreWithSymbol(score: Int, symbol: String) {
        enqueueAndPlay([
            .tts("得分 \(score) 分，這是", rate: 0.42, pitch: 1.02),
            .pause(0.10),
            .moeSymbol(symbol)
        ])
    }

    func stop() {
        queueGeneration &+= 1
        queue.removeAll()
        pendingPauseWorkItem?.cancel()
        pendingPauseWorkItem = nil
        moePlayer?.delegate = nil
        moePlayer?.stop()
        moePlayer = nil
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
    }

    // MARK: - Sequential Queue Engine

    private func enqueueAndPlay(_ steps: [PlaybackStep]) {
        stop()
        queue = steps
        advanceQueue(generation: queueGeneration)
    }

    private func advanceQueue(generation: Int) {
        guard generation == queueGeneration, !queue.isEmpty else { return }
        let step = queue.removeFirst()

        switch step {
        case .moeSymbol(let symbol):
            guard let name = Self.moeAudioFileBySymbol[symbol],
                  let url = Bundle.main.url(forResource: name, withExtension: "wav") else {
                advanceQueue(generation: generation)
                return
            }
            do {
                let session = AVAudioSession.sharedInstance()
                try session.setCategory(.playback, mode: .spokenAudio, options: [])
                try session.setActive(true)
                let player = try AVAudioPlayer(contentsOf: url)
                player.delegate = self
                player.volume = 1.0
                player.prepareToPlay()
                player.play()
                moePlayer = player
            } catch {
                advanceQueue(generation: generation)
            }

        case .tts(let text, let rate, let pitch):
            let utterance = AVSpeechUtterance(string: text)
            utterance.voice = activeVoice
            utterance.rate = rate
            utterance.pitchMultiplier = pitch
            synthesizer.speak(utterance)

        case .pause(let seconds):
            let work = DispatchWorkItem { [weak self] in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    self.pendingPauseWorkItem = nil
                    self.advanceQueue(generation: generation)
                }
            }
            pendingPauseWorkItem = work
            DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
        }
    }
}

// MARK: - Nonisolated Delegate Callbacks (Swift 6 safe)

extension SpeechService: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.advanceQueue(generation: self.queueGeneration)
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        // Handled explicitly via queueGeneration bump in stop().
    }
}

extension SpeechService: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor [weak self] in
            guard let self, self.moePlayer === player else { return }
            self.moePlayer = nil
            self.advanceQueue(generation: self.queueGeneration)
        }
    }
}
