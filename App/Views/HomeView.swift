import SwiftUI
import BopomofoCore

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private var isCompact: Bool { horizontalSizeClass == .compact }

    enum Route: Identifiable {
        case practice([BopomofoEntry]?)
        case quiz

        var id: String {
            switch self {
            case .practice(let subset): return "practice-\(subset?.count ?? 0)"
            case .quiz: return "quiz"
            }
        }
    }

    @State private var activeRoute: Route? = nil
    @State private var showProgress = false
    @State private var showVoiceSettings = false

    var body: some View {
        VStack(spacing: isCompact ? 12 : 32) {
            // Header
            if isCompact {
                VStack(alignment: .leading, spacing: 8) {
                    Text("注音ㄅㄆㄇ小教室")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(AppTheme.navy)
                    Text("手寫筆順提醒、教育部標準發音與智慧考試")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(AppTheme.mutedText)
                    HStack(spacing: 10) {
                        voiceSettingsButton(compact: true)
                        progressButton(compact: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
            } else {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("注音ㄅㄆㄇ小教室")
                            .font(.system(size: 40, weight: .black, design: .rounded))
                            .foregroundStyle(AppTheme.navy)
                        Text("支援 iPhone / iPad Pro・手寫筆順提醒與智慧考試")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundStyle(AppTheme.mutedText)
                    }
                    Spacer()
                    voiceSettingsButton(compact: false)
                    progressButton(compact: false)
                }
                .padding(.horizontal, 36)
            }

            // Hero mode cards
            if isCompact {
                VStack(spacing: 12) {
                    modeCard(
                        title: "練習模式",
                        subtitle: "一頁一個注音・描紅手寫\n寫完 1 秒自動清空，可一直練習",
                        symbol: "ㄅㄆㄇ",
                        icon: "pencil.and.outline",
                        accent: AppTheme.navy,
                        badge: "37 個完整詞卡",
                        compact: true
                    ) {
                        activeRoute = .practice(nil)
                    }

                    modeCard(
                        title: "考試模式",
                        subtitle: "聽音選字・手寫不提示・看字唸音\n已熟練的注音改為低機率複習",
                        symbol: "★",
                        icon: "checkmark.seal.fill",
                        accent: AppTheme.successGreen,
                        badge: "待加強 \(appState.masteryStore.remainingCount) 個",
                        compact: true
                    ) {
                        activeRoute = .quiz
                    }
                }
                .padding(.horizontal, 16)
                .frame(maxHeight: .infinity)
            } else {
                HStack(spacing: 28) {
                    modeCard(
                        title: "練習模式",
                        subtitle: "一頁一個注音・描紅手寫\n寫完 1 秒自動清空，可一直練習",
                        symbol: "ㄅㄆㄇ",
                        icon: "pencil.and.outline",
                        accent: AppTheme.navy,
                        badge: "37 個完整詞卡",
                        compact: false
                    ) {
                        activeRoute = .practice(nil)
                    }

                    modeCard(
                        title: "考試模式",
                        subtitle: "聽音選字・手寫不提示直接評分・看字唸音\n已熟練的注音改為低機率複習",
                        symbol: "★",
                        icon: "checkmark.seal.fill",
                        accent: AppTheme.successGreen,
                        badge: "待加強 \(appState.masteryStore.remainingCount) 個",
                        compact: false
                    ) {
                        activeRoute = .quiz
                    }
                }
                .padding(.horizontal, 32)
                .frame(maxHeight: .infinity)
            }

            // Quick preview of fixed example words
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: isCompact ? 10 : 16) {
                    previewPill(symbol: "ㄛ", word: "婆婆", emoji: "👵")
                    previewPill(symbol: "ㄟ", word: "黑白", emoji: "⚫")
                    previewPill(symbol: "ㄠ", word: "貓咪", emoji: "🐱")
                    previewPill(symbol: "ㄥ", word: "燈籠", emoji: "🏮")
                    previewPill(symbol: "ㄤ", word: "陽光", emoji: "🌤️")
                }
                .padding(.horizontal, isCompact ? 16 : 32)
                .padding(.vertical, 2)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, isCompact ? 14 : 28)
        .padding(.bottom, isCompact ? 16 : 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            AppTheme.paperBackground.ignoresSafeArea()
        }
        .fullScreenCover(item: $activeRoute) { route in
            switch route {
            case .practice(let subset):
                PracticeView(initialEntries: subset) {
                    activeRoute = nil
                }
            case .quiz:
                QuizView(
                    onClose: { activeRoute = nil },
                    onPracticeMissed: { missed in
                        activeRoute = .practice(missed)
                    }
                )
            }
        }
        .sheet(isPresented: $showProgress) {
            ProgressDashboardView()
        }
        .sheet(isPresented: $showVoiceSettings) {
            VoiceSettingsView()
        }
        #if DEBUG
        .onAppear {
            let args = ProcessInfo.processInfo.arguments
            if let idx = args.firstIndex(of: "-debugScreen"), idx + 1 < args.count {
                switch args[idx + 1] {
                case "practice": activeRoute = .practice(nil)
                case "quiz": activeRoute = .quiz
                default: break
                }
            }
        }
        #endif
    }

    private func voiceSettingsButton(compact: Bool) -> some View {
        Button {
            showVoiceSettings = true
        } label: {
            HStack(spacing: compact ? 6 : 8) {
                Image(systemName: "speaker.wave.2.fill")
                Text("語音試聽")
            }
            .font(.system(size: compact ? 14 : 17, weight: .bold, design: .rounded))
            .foregroundStyle(AppTheme.navy)
            .padding(.horizontal, compact ? 14 : 18)
            .padding(.vertical, compact ? 9 : 12)
            .background(Capsule().fill(Color.white))
            .overlay(Capsule().stroke(AppTheme.navy.opacity(0.25), lineWidth: 1.5))
            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 3)
        }
    }

    private func progressButton(compact: Bool) -> some View {
        Button {
            showProgress = true
        } label: {
            HStack(spacing: compact ? 6 : 10) {
                Image(systemName: "chart.bar.fill")
                Text("已熟練 \(appState.masteryStore.masteredCount) / 37")
            }
            .font(.system(size: compact ? 14 : 18, weight: .bold, design: .rounded))
            .foregroundStyle(AppTheme.navy)
            .padding(.horizontal, compact ? 14 : 20)
            .padding(.vertical, compact ? 9 : 12)
            .background(Capsule().fill(Color.white))
            .overlay(Capsule().stroke(AppTheme.navy.opacity(0.25), lineWidth: 1.5))
            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 3)
        }
    }

    private func modeCard(
        title: String,
        subtitle: String,
        symbol: String,
        icon: String,
        accent: Color,
        badge: String,
        compact: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: compact ? 8 : 20) {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: compact ? 22 : 32, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: compact ? 44 : 68, height: compact ? 44 : 68)
                        .background(RoundedRectangle(cornerRadius: compact ? 13 : 20, style: .continuous).fill(accent))

                    Spacer()

                    Text(badge)
                        .font(.system(size: compact ? 12 : 15, weight: .bold, design: .rounded))
                        .foregroundStyle(accent)
                        .padding(.horizontal, compact ? 10 : 14)
                        .padding(.vertical, compact ? 5 : 7)
                        .background(Capsule().fill(accent.opacity(0.12)))
                }

                Spacer(minLength: 0)

                Text(symbol)
                    .font(.system(size: compact ? 46 : 84, weight: .bold))
                    .foregroundStyle(accent.opacity(0.88))
                    .frame(maxWidth: .infinity, alignment: .center)

                Spacer(minLength: 0)

                Text(title)
                    .font(.system(size: compact ? 24 : 34, weight: .black, design: .rounded))
                    .foregroundStyle(AppTheme.ink)

                Text(subtitle)
                    .font(.system(size: compact ? 13 : 18, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.mutedText)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(2)
                    .minimumScaleFactor(0.85)
            }
            .padding(compact ? 16 : 32)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .handbookCard(border: accent.opacity(0.25), cornerRadius: compact ? 22 : 30)
        }
        .buttonStyle(.plain)
    }

    private func previewPill(symbol: String, word: String, emoji: String) -> some View {
        HStack(spacing: 8) {
            Text(symbol)
                .font(.system(size: 20, weight: .bold, design: .serif))
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(RoundedRectangle(cornerRadius: 9, style: .continuous).fill(AppTheme.navy))
            Text("\(emoji) \(word)")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.ink)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Capsule().fill(Color.white))
        .overlay(Capsule().stroke(AppTheme.gridCrosshair.opacity(0.6), lineWidth: 1))
    }
}
