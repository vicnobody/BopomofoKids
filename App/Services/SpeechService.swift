import Foundation
import AVFoundation

/// Plays official Taiwan Ministry of Education studio recordings (CC BY 4.0) for all 37
/// isolated Bopomofo symbols, and uses a user-selectable `zh-TW` TTS voice (defaulting to
/// Meijia) for words and spoken prompts.
@MainActor
final class SpeechService: ObservableObject {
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

    private let synthesizer = AVSpeechSynthesizer()
    private var moePlayer: AVAudioPlayer?
    private var pendingTipWorkItem: DispatchWorkItem?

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

    init() {
        let savedVoice = UserDefaults.standard.string(forKey: Self.voiceIdKey) ?? ""
        let savedRate = UserDefaults.standard.float(forKey: Self.rateKey)
        self.speechRate = savedRate > 0 ? savedRate : 0.42
        if !savedVoice.isEmpty, AVSpeechSynthesisVoice(identifier: savedVoice) != nil {
            self.selectedVoiceId = savedVoice
        } else {
            self.selectedVoiceId = Self.defaultTaiwanVoice()?.identifier ?? ""
        }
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

    func speak(_ text: String, rate: Float? = nil, pitch: Float = 1.02) {
        stop()
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = activeVoice
        utterance.rate = rate ?? speechRate
        utterance.pitchMultiplier = pitch
        synthesizer.speak(utterance)
    }

    func speakSymbol(_ symbol: String) {
        if playMOESymbol(symbol) {
            return
        }
        speak(symbol, rate: max(0.32, speechRate - 0.03), pitch: 1.02)
    }

    /// Plays the official MOE studio recording first, then speaks the mouth/tongue coaching tip
    /// via Meijia TTS once the recording ends (cancelled automatically if `stop()` is called).
    func speakSymbolWithTip(_ symbol: String, tip: String) {
        stop()
        let cleanedTip = tip.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedTip.isEmpty else {
            speakSymbol(symbol)
            return
        }

        if let duration = playMOESymbolReturningDuration(symbol) {
            let work = DispatchWorkItem { [weak self] in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    self.pendingTipWorkItem = nil
                    self.speak(cleanedTip, rate: max(0.38, self.speechRate), pitch: 1.03)
                }
            }
            pendingTipWorkItem = work
            DispatchQueue.main.asyncAfter(deadline: .now() + duration + 0.2, execute: work)
        } else {
            speak(cleanedTip, rate: max(0.38, speechRate), pitch: 1.03)
        }
    }

    @discardableResult
    func playMOESymbol(_ symbol: String) -> Bool {
        playMOESymbolReturningDuration(symbol) != nil
    }

    private func playMOESymbolReturningDuration(_ symbol: String) -> TimeInterval? {
        guard let name = Self.moeAudioFileBySymbol[symbol],
              let url = Bundle.main.url(forResource: name, withExtension: "wav") else {
            return nil
        }
        stop()
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio, options: [])
            try session.setActive(true)
            let player = try AVAudioPlayer(contentsOf: url)
            player.volume = 1.0
            player.prepareToPlay()
            player.play()
            moePlayer = player
            return max(0.25, player.duration)
        } catch {
            return nil
        }
    }

    func speakWord(_ word: String) {
        speak(word, rate: speechRate, pitch: 1.02)
    }

    func speakPracticeIntro(word: String, symbol: String) {
        speak("\(word)，\(symbol)", rate: speechRate, pitch: 1.02)
    }

    func speakQuizPrompt(word: String, symbol: String, isHandwriting: Bool) {
        if isHandwriting {
            speak("請寫寫看，\(word)，\(symbol)", rate: speechRate, pitch: 1.02)
        } else {
            speak("聽聽看，\(word)，\(symbol)，是哪一個呢？", rate: speechRate, pitch: 1.02)
        }
    }

    func stop() {
        pendingTipWorkItem?.cancel()
        pendingTipWorkItem = nil
        moePlayer?.stop()
        moePlayer = nil
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
    }
}
