import SwiftUI
import AVFoundation

/// Lets parents audition all installed `zh-TW` voices on the iPad Pro and pick
/// the clearest, most natural voice and speaking speed for their child.
struct VoiceSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var speech: SpeechService

    private let moeSamples: [String] = ["ㄅ", "ㄆ", "ㄉ", "ㄊ", "ㄗ", "ㄘ", "ㄙ", "ㄓ", "ㄔ", "ㄕ", "ㄛ", "ㄜ", "ㄝ", "ㄟ"]

    private let samples: [(label: String, word: String, symbol: String)] = [
        ("爸爸 ㄅ", "爸爸", "ㄅ"),
        ("泡泡 ㄆ", "泡泡", "ㄆ"),
        ("蛋糕 ㄉ", "蛋糕", "ㄉ"),
        ("婆婆 ㄛ", "婆婆", "ㄛ"),
        ("黑白 ㄟ", "黑白", "ㄟ")
    ]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(moeSamples, id: \.self) { sym in
                                Button {
                                    speech.speakSymbol(sym)
                                } label: {
                                    Text(sym)
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundStyle(.white)
                                        .frame(width: 48, height: 48)
                                        .background(Circle().fill(AppTheme.successGreen))
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text("教育部官方標準注音（37 個真人錄音）")
                } footer: {
                    Text("音檔來源：2017 © 教育部，國語注音符號手冊-開放部件（創用 CC 姓名標示 4.0 國際版）")
                }

                Section("語速調整（例詞與題目旁白）") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("慢")
                                .foregroundStyle(AppTheme.mutedText)
                            Slider(value: $speech.speechRate, in: 0.30...0.55, step: 0.01)
                                .tint(AppTheme.navy)
                            Text("快")
                                .foregroundStyle(AppTheme.mutedText)
                        }
                        Text("目前語速：\(String(format: "%.2f", speech.speechRate))")
                            .font(.caption)
                            .foregroundStyle(AppTheme.mutedText)
                    }
                    .padding(.vertical, 4)
                }

                Section("試聽範例（點選比較）") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(samples, id: \.label) { sample in
                                Button {
                                    speech.speakQuizPrompt(word: sample.word, symbol: sample.symbol, isHandwriting: false)
                                } label: {
                                    Label(sample.label, systemImage: "play.circle.fill")
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 10)
                                        .background(Capsule().fill(AppTheme.navy))
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("選擇語音（目前裝置已安裝的台灣中文語音）") {
                    ForEach(speech.availableVoices, id: \.identifier) { voice in
                        let isSelected = voice.identifier == speech.selectedVoiceId
                        Button {
                            speech.selectedVoiceId = voice.identifier
                            speech.speakQuizPrompt(word: "爸爸", symbol: "ㄅ", isHandwriting: false)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack(spacing: 8) {
                                        Text(voice.name)
                                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                                            .foregroundStyle(AppTheme.ink)
                                        Text(qualityLabel(voice))
                                            .font(.caption2.bold())
                                            .foregroundStyle(voice.quality == .default ? AppTheme.mutedText : AppTheme.successGreen)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Capsule().fill(voice.quality == .default ? Color.gray.opacity(0.12) : AppTheme.successGreenLight))
                                    }
                                    if voice.identifier.lowercased().contains("siri") {
                                        Text("注意：Siri 語音偶爾會唸錯單個注音符號")
                                            .font(.caption)
                                            .foregroundStyle(AppTheme.hintOrange)
                                    }
                                }
                                Spacer()
                                if isSelected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.title3)
                                        .foregroundStyle(AppTheme.navy)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("語音試聽與設定")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                        .fontWeight(.bold)
                }
            }
        }
    }

    private func qualityLabel(_ voice: AVSpeechSynthesisVoice) -> String {
        switch voice.quality {
        case .premium: return "進階"
        case .enhanced: return "優化"
        default: return "標準"
        }
    }
}
