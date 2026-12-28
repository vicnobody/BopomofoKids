import Foundation
import Speech
import AVFoundation

/// Thread-safe Voice Activity Detection (VAD) tracker shared between the realtime audio tap
/// and the main actor without risking Swift 6 executor assertions.
private final class VADMonitor: @unchecked Sendable {
    private let lock = NSLock()
    private var noiseFloorDb: Float = -50.0
    private var calibrationFrames: Int = 0
    private var consecutiveSpeechFrames: Int = 0
    private var speechDetected: Bool = false
    private var lastSpeechTime: CFAbsoluteTime = 0
    private var startTime: CFAbsoluteTime = 0
    private var didTriggerStop: Bool = false
    private var lastLevelEmitTime: CFAbsoluteTime = 0

    func reset() {
        lock.lock()
        defer { lock.unlock() }
        noiseFloorDb = -50.0
        calibrationFrames = 0
        consecutiveSpeechFrames = 0
        speechDetected = false
        startTime = CFAbsoluteTimeGetCurrent()
        lastSpeechTime = 0
        didTriggerStop = false
        lastLevelEmitTime = 0
    }

    enum Action: Sendable {
        case none
        case autoStopSilenceAfterSpeech
        case autoStopNoSpeech
    }

    /// Processes one audio buffer's RMS level in dBFS.
    /// Returns `(normalizedLevel0to1OrNil, action)`.
    func ingest(rmsDb: Float, silenceAfterSpeech: TimeInterval = 0.85, noSpeechTimeout: TimeInterval = 3.5) -> (level: Float?, action: Action) {
        lock.lock()
        defer { lock.unlock() }
        guard !didTriggerStop else { return (nil, .none) }

        let now = CFAbsoluteTimeGetCurrent()
        let elapsed = now - startTime

        // Calibrate ambient room noise floor during the first ~0.25s
        if calibrationFrames < 10 {
            calibrationFrames += 1
            let clamped = max(-65.0, min(-30.0, rmsDb))
            if calibrationFrames == 1 {
                noiseFloorDb = clamped
            } else {
                noiseFloorDb = noiseFloorDb * 0.7 + clamped * 0.3
            }
        }

        // Dynamic threshold above room noise floor
        let speechThresholdDb = max(-42.0, min(-22.0, noiseFloorDb + 10.0))
        let isAboveThreshold = rmsDb > speechThresholdDb

        if isAboveThreshold {
            consecutiveSpeechFrames += 1
            if consecutiveSpeechFrames >= 2 {
                speechDetected = true
                lastSpeechTime = now
            }
        } else {
            consecutiveSpeechFrames = 0
            // Slowly adapt noise floor downward if room is quieter while waiting
            if !speechDetected && rmsDb < noiseFloorDb {
                noiseFloorDb = max(-65.0, noiseFloorDb * 0.92 + rmsDb * 0.08)
            }
        }

        // Throttle UI meter updates to ~15 Hz
        var levelToEmit: Float? = nil
        if now - lastLevelEmitTime >= 0.065 {
            lastLevelEmitTime = now
            // Map [noiseFloorDb, noiseFloorDb + 28] -> [0, 1]
            let normalized = (rmsDb - noiseFloorDb) / 28.0
            levelToEmit = max(0.0, min(1.0, normalized))
        }

        if speechDetected && (now - lastSpeechTime) >= silenceAfterSpeech {
            didTriggerStop = true
            return (levelToEmit, .autoStopSilenceAfterSpeech)
        }
        if !speechDetected && elapsed >= noSpeechTimeout {
            didTriggerStop = true
            return (levelToEmit, .autoStopNoSpeech)
        }
        return (levelToEmit, .none)
    }
}

/// Live `zh-TW` speech recognizer with:
/// 1. Apple built-in Voice Processing I/O (hardware noise suppression, AEC & AGC)
/// 2. Adaptive VAD silence auto-stop (stops ~0.85s after speaking finishes, or 3.5s if no voice)
/// 3. Post-recording cleanup: 100 Hz high-pass filter, soft noise gate, silence trim & peak normalization
///
/// All system framework callbacks (`requestAuthorization`, `requestRecordPermission`,
/// `installTap`, `recognitionTask`) are routed through `nonisolated` helpers so Swift 6's
/// strict `@MainActor` runtime assertions never trap on background/realtime audio queues.
@MainActor
final class SpeechRecognitionService: ObservableObject {
    @Published var transcript: String = ""
    @Published var candidateTranscripts: [String] = []
    @Published var isListening: Bool = false
    @Published var isPlayingRecording: Bool = false
    @Published var hasRecording: Bool = false
    @Published var audioLevel: Float = 0.0
    @Published var voiceProcessingActive: Bool = false
    @Published var statusMessage: String? = nil
    @Published var permissionDenied: Bool = false

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "zh-TW"))
    private let audioEngine = AVAudioEngine()
    private let vadMonitor = VADMonitor()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var autoStopWorkItem: DispatchWorkItem?
    private var finalizeTimeoutWorkItem: DispatchWorkItem?
    private var isFinalizing: Bool = false
    private var completionHandler: (([String]) -> Void)?
    private var audioPlayer: AVAudioPlayer?
    private var activeAudioFile: AVAudioFile?
    private var recordingURL: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("last_bopomofo_recording.caf")
    }

    func startListening(
        maxDuration: TimeInterval = 5.0,
        contextualStrings: [String] = [],
        onFinished: @escaping ([String]) -> Void
    ) {
        stopPlayback()
        stopListening(triggerCallback: false)
        transcript = ""
        candidateTranscripts = []
        hasRecording = false
        audioLevel = 0.0
        statusMessage = "正在檢查麥克風與語音辨識權限⋯"
        permissionDenied = false
        completionHandler = onFinished

        Task {
            let speechAllowed = await Self.requestSpeechAuthorization()
            guard speechAllowed else {
                permissionDenied = true
                statusMessage = "請到 iPad「設定 → 注音ㄅㄆㄇ小教室」開啟「語音辨識」權限"
                return
            }
            let micAllowed = await Self.requestMicrophoneAuthorization()
            guard micAllowed else {
                permissionDenied = true
                statusMessage = "請到 iPad「設定 → 注音ㄅㄆㄇ小教室」開啟「麥克風」權限"
                return
            }
            beginAudioCapture(maxDuration: maxDuration, contextualStrings: contextualStrings)
        }
    }

    func stopListening(triggerCallback: Bool = true) {
        autoStopWorkItem?.cancel()
        autoStopWorkItem = nil

        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        activeAudioFile = nil // Flush & close recorded file before cleanup/playback
        audioLevel = 0.0

        // When the user finishes or VAD triggers, let Apple's recognizer finish delivering
        // any pending final result for short single-syllable sounds before cancelling.
        if triggerCallback, isListening, !isFinalizing, recognitionRequest != nil, recognitionTask != nil {
            isFinalizing = true
            statusMessage = "正在分析發音與聲調⋯"
            recognitionRequest?.endAudio()

            let timeout = DispatchWorkItem { [weak self] in
                Task { @MainActor [weak self] in
                    guard let self, self.isFinalizing else { return }
                    self.completeStop(triggerCallback: true)
                }
            }
            finalizeTimeoutWorkItem = timeout
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55, execute: timeout)
            return
        }

        completeStop(triggerCallback: triggerCallback)
    }

    private func completeStop(triggerCallback: Bool) {
        finalizeTimeoutWorkItem?.cancel()
        finalizeTimeoutWorkItem = nil
        isFinalizing = false

        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil

        let finalCandidates: [String] = {
            if !candidateTranscripts.isEmpty {
                return candidateTranscripts
            }
            return transcript.isEmpty ? [] : [transcript]
        }()
        let wasListening = isListening
        isListening = false
        audioLevel = 0.0

        if wasListening {
            if FileManager.default.fileExists(atPath: recordingURL.path) {
                Self.cleanupAndNormalizeRecording(at: recordingURL)
                hasRecording = true
            } else {
                hasRecording = false
            }
        }

        // Restore playback session so both recording playback and Meijia TTS play loudly through speakers
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [])
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

        if triggerCallback, wasListening {
            let handler = completionHandler
            completionHandler = nil
            handler?(finalCandidates)
        } else if !triggerCallback {
            completionHandler = nil
        }
    }

    func playLastRecording() {
        stopPlayback()
        guard FileManager.default.fileExists(atPath: recordingURL.path) else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio, options: [])
            try session.setActive(true)
            let player = try AVAudioPlayer(contentsOf: recordingURL)
            player.volume = 1.0
            player.prepareToPlay()
            player.play()
            audioPlayer = player
            isPlayingRecording = true

            let duration = max(0.3, player.duration + 0.1)
            DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
                guard let self, self.audioPlayer === player else { return }
                self.isPlayingRecording = false
            }
        } catch {
            statusMessage = "無法播放剛剛的錄音"
            isPlayingRecording = false
        }
    }

    func stopPlayback() {
        audioPlayer?.stop()
        audioPlayer = nil
        isPlayingRecording = false
    }

    func clearRecording() {
        stopPlayback()
        try? FileManager.default.removeItem(at: recordingURL)
        hasRecording = false
        transcript = ""
        candidateTranscripts = []
        audioLevel = 0.0
    }

    private func beginAudioCapture(maxDuration: TimeInterval, contextualStrings: [String]) {
        guard let recognizer, recognizer.isAvailable else {
            statusMessage = "目前無法使用語音辨識，請稍後再試"
            return
        }

        do {
            try? FileManager.default.removeItem(at: recordingURL)

            let session = AVAudioSession.sharedInstance()
            // `.voiceChat` enables Apple's built-in voice optimization, echo cancellation & noise reduction.
            try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.defaultToSpeaker, .duckOthers])
            try session.setActive(true, options: .notifyOthersOnDeactivation)

            let inputNode = audioEngine.inputNode
            // Enable Apple's hardware Voice Processing I/O Audio Unit (same engine as FaceTime)
            // for adaptive noise suppression & automatic gain control.
            if !inputNode.isVoiceProcessingEnabled {
                do {
                    try inputNode.setVoiceProcessingEnabled(true)
                    inputNode.isVoiceProcessingAGCEnabled = true
                    inputNode.isVoiceProcessingBypassed = false
                    voiceProcessingActive = true
                } catch {
                    voiceProcessingActive = false
                }
            } else {
                inputNode.isVoiceProcessingAGCEnabled = true
                inputNode.isVoiceProcessingBypassed = false
                voiceProcessingActive = true
            }

            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            request.taskHint = .confirmation
            if !contextualStrings.isEmpty {
                request.contextualStrings = contextualStrings
            }
            self.recognitionRequest = request

            let recordingFormat = inputNode.outputFormat(forBus: 0)
            guard recordingFormat.sampleRate > 0, recordingFormat.channelCount > 0 else {
                statusMessage = "無法取得麥克風音訊格式，請重試一次"
                stopListening(triggerCallback: false)
                return
            }

            let file = try AVAudioFile(forWriting: recordingURL, settings: recordingFormat.settings)
            self.activeAudioFile = file

            vadMonitor.reset()
            let vad = self.vadMonitor

            Self.installAudioTap(
                on: inputNode,
                format: recordingFormat,
                request: request,
                audioFile: file,
                vad: vad
            ) { [weak self] level, action in
                Task { @MainActor [weak self] in
                    guard let self, self.isListening else { return }
                    if let level {
                        self.audioLevel = level
                    }
                    switch action {
                    case .none:
                        break
                    case .autoStopSilenceAfterSpeech:
                        self.stopListening(triggerCallback: true)
                    case .autoStopNoSpeech:
                        self.statusMessage = "沒有偵測到聲音，請靠近一點再唸一次"
                        self.stopListening(triggerCallback: true)
                    }
                }
            }

            audioEngine.prepare()
            try audioEngine.start()

            isListening = true
            statusMessage = "請大聲唸出上面的注音符號⋯"

            recognitionTask = Self.startRecognitionTask(
                recognizer: recognizer,
                request: request
            ) { [weak self] candidates, isFinal, hasError in
                Task { @MainActor [weak self] in
                    guard let self, self.isListening else { return }
                    if !candidates.isEmpty {
                        self.candidateTranscripts = candidates
                        self.transcript = candidates[0]
                    }
                    if isFinal || hasError {
                        self.completeStop(triggerCallback: true)
                    }
                }
            }

            // Hard safety ceiling in case ambient noise keeps VAD open
            let work = DispatchWorkItem { [weak self] in
                Task { @MainActor [weak self] in
                    guard let self, self.isListening else { return }
                    self.stopListening(triggerCallback: true)
                }
            }
            autoStopWorkItem = work
            DispatchQueue.main.asyncAfter(deadline: .now() + maxDuration, execute: work)
        } catch {
            statusMessage = "無法啟動麥克風：\(error.localizedDescription)"
            stopListening(triggerCallback: false)
        }
    }

    // MARK: - Nonisolated System Callbacks (prevents Swift 6 @MainActor executor traps)

    private nonisolated static func requestSpeechAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }

    private nonisolated static func requestMicrophoneAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    private nonisolated static func installAudioTap(
        on inputNode: AVAudioInputNode,
        format: AVAudioFormat,
        request: SFSpeechAudioBufferRecognitionRequest,
        audioFile: AVAudioFile,
        vad: VADMonitor,
        onVADEvent: @escaping @Sendable (Float?, VADMonitor.Action) -> Void
    ) {
        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
            try? audioFile.write(from: buffer)

            let rmsDb = computeRMSdBFS(buffer: buffer)
            let event = vad.ingest(rmsDb: rmsDb)
            if event.level != nil || event.action != .none {
                onVADEvent(event.level, event.action)
            }
        }
    }

    private nonisolated static func computeRMSdBFS(buffer: AVAudioPCMBuffer) -> Float {
        let frames = Int(buffer.frameLength)
        guard frames > 0, let channelData = buffer.floatChannelData else { return -80.0 }
        let samples = channelData[0]
        var sumSquares: Float = 0.0
        for i in 0..<frames {
            let s = samples[i]
            sumSquares += s * s
        }
        let rms = sqrtf(sumSquares / Float(frames))
        guard rms > 1e-6 else { return -80.0 }
        return 20.0 * log10f(rms)
    }

    private nonisolated static func startRecognitionTask(
        recognizer: SFSpeechRecognizer,
        request: SFSpeechAudioBufferRecognitionRequest,
        handler: @escaping @Sendable ([String], Bool, Bool) -> Void
    ) -> SFSpeechRecognitionTask {
        recognizer.recognitionTask(with: request) { result, error in
            let ranked = result?.transcriptions
                .prefix(5)
                .map { $0.formattedString }
                .filter { !$0.isEmpty } ?? []
            handler(ranked, result?.isFinal ?? false, error != nil)
        }
    }

    /// Post-processes the saved recording for clean, loud comparison playback:
    /// 1. 100 Hz 1-pole high-pass filter (removes AC hum, table bumps & breath pops)
    /// 2. Leading/trailing silence trim around the spoken syllable
    /// 3. Gentle noise gate during quiet pauses so background hiss isn't amplified
    /// 4. Peak normalization (capped at +20 dB) matching Meijia TTS loudness
    private nonisolated static func cleanupAndNormalizeRecording(at url: URL) {
        let format: AVAudioFormat
        let buffer: AVAudioPCMBuffer
        do {
            let sourceFile = try AVAudioFile(forReading: url)
            let frameCount = AVAudioFrameCount(sourceFile.length)
            guard frameCount > 0 else { return }
            format = sourceFile.processingFormat
            guard let readBuffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
            try sourceFile.read(into: readBuffer)
            buffer = readBuffer
        } catch {
            return
        }

        let frames = Int(buffer.frameLength)
        let channels = Int(format.channelCount)
        let sampleRate = Float(format.sampleRate)
        guard frames > 0, channels > 0, sampleRate > 0, let channelData = buffer.floatChannelData else { return }

        // 1. 1-pole high-pass filter (~100 Hz cutoff)
        let rc = 1.0 / (2.0 * Float.pi * 100.0)
        let dt = 1.0 / sampleRate
        let alpha = rc / (rc + dt)
        for ch in 0..<channels {
            let samples = channelData[ch]
            var prevIn: Float = samples[0]
            var prevOut: Float = 0.0
            for i in 0..<frames {
                let x = samples[i]
                let y = alpha * (prevOut + x - prevIn)
                prevIn = x
                prevOut = y
                samples[i] = y
            }
        }

        // 2. Measure peak amplitude across all channels
        var peak: Float = 0
        for ch in 0..<channels {
            let samples = channelData[ch]
            for i in 0..<frames {
                let v = abs(samples[i])
                if v > peak { peak = v }
            }
        }
        guard peak > 0.002 else { return }

        // 3. Find active speech window (trim leading/trailing silence with 80ms padding)
        let windowSize = max(1, Int(sampleRate * 0.02)) // 20 ms
        let trimThreshold = max(0.003, peak * 0.06)
        var firstActive = 0
        var lastActive = frames - 1
        var foundActive = false

        var start = 0
        while start < frames {
            let end = min(frames, start + windowSize)
            var sumSq: Float = 0
            let primary = channelData[0]
            for i in start..<end {
                let s = primary[i]
                sumSq += s * s
            }
            let rms = sqrtf(sumSq / Float(end - start))
            if rms >= trimThreshold {
                if !foundActive {
                    firstActive = start
                    foundActive = true
                }
                lastActive = end - 1
            }
            start = end
        }

        let pad = Int(sampleRate * 0.08)
        let cropStart = foundActive ? max(0, firstActive - pad) : 0
        let cropEnd = foundActive ? min(frames, lastActive + pad) : frames
        let croppedFrames = max(1, cropEnd - cropStart)

        // 4. Write cropped, soft-gated, peak-normalized audio
        let gateThreshold = peak * 0.045
        let targetPeak: Float = 0.88
        let maxGain: Float = 10.0 // +20 dB cap (Voice Processing AGC already boosts quiet voices)
        let gain = min(maxGain, targetPeak / peak)

        guard let outBuffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(croppedFrames)),
              let outChannels = outBuffer.floatChannelData else { return }
        outBuffer.frameLength = AVAudioFrameCount(croppedFrames)

        // Compute short-window RMS mask on primary channel for smooth noise gating
        let gateFade = max(1, Int(sampleRate * 0.015))
        var envelope = [Float](repeating: 1.0, count: croppedFrames)
        let srcPrimary = channelData[0]
        var idx = 0
        while idx < croppedFrames {
            let end = min(croppedFrames, idx + windowSize)
            var sumSq: Float = 0
            for j in idx..<end {
                let s = srcPrimary[cropStart + j]
                sumSq += s * s
            }
            let rms = sqrtf(sumSq / Float(end - idx))
            // Gently attenuate noise-only pauses (-18 dB) rather than hard-muting abruptly
            let targetEnv: Float = rms >= gateThreshold ? 1.0 : 0.12
            for j in idx..<end {
                envelope[j] = targetEnv
            }
            idx = end
        }
        // Simple smoothing pass over the gate envelope to prevent clicks
        var smoothEnv: Float = envelope[0]
        let smoothCoeff: Float = 1.0 / Float(gateFade)
        for j in 0..<croppedFrames {
            smoothEnv += (envelope[j] - smoothEnv) * min(1.0, smoothCoeff * 4.0)
            envelope[j] = smoothEnv
        }

        for ch in 0..<channels {
            let src = channelData[ch]
            let dst = outChannels[ch]
            for j in 0..<croppedFrames {
                let cleaned = src[cropStart + j] * envelope[j] * gain
                dst[j] = max(-0.95, min(0.95, cleaned))
            }
        }

        let tempURL = url.deletingLastPathComponent().appendingPathComponent("last_bopomofo_norm.caf")
        try? FileManager.default.removeItem(at: tempURL)
        do {
            let outFile = try AVAudioFile(
                forWriting: tempURL,
                settings: format.settings,
                commonFormat: format.commonFormat,
                interleaved: format.isInterleaved
            )
            try outFile.write(from: outBuffer)
            try? FileManager.default.removeItem(at: url)
            try FileManager.default.moveItem(at: tempURL, to: url)
        } catch {
            // Keep original recording if post-processing fails for any unexpected format.
        }
    }
}
