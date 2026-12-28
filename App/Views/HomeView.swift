import SwiftUI
import BopomofoCore

struct HomeView: View {
    @EnvironmentObject private var appState: AppState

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
        ZStack {
            AppTheme.paperBackground.ignoresSafeArea()

            VStack(spacing: 32) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("注音ㄅㄆㄇ小教室")
                            .font(.system(size: 40, weight: .black, design: .rounded))
                            .foregroundStyle(AppTheme.navy)
                        Text("專為 iPad Pro 設計・手寫筆順提醒與智慧考試")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundStyle(AppTheme.mutedText)
                    }
                    Spacer()

                    Button {
                        showVoiceSettings = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "speaker.wave.2.fill")
                            Text("語音試聽")
                        }
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.navy)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.white))
                        .overlay(Capsule().stroke(AppTheme.navy.opacity(0.25), lineWidth: 1.5))
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 3)
                    }

                    Button {
                        showProgress = true
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "chart.bar.fill")
                            Text("已熟練 \(appState.masteryStore.masteredCount) / 37")
                        }
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.navy)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.white))
                        .overlay(Capsule().stroke(AppTheme.navy.opacity(0.25), lineWidth: 1.5))
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 3)
                    }
                }
                .padding(.horizontal, 36)

                // Hero mode cards
                HStack(spacing: 28) {
                    modeCard(
                        title: "練習模式",
                        subtitle: "一頁一個注音・描紅手寫\n寫完 1 秒自動清空，可一直練習",
                        symbol: "ㄅㄆㄇ",
                        icon: "pencil.and.outline",
                        accent: AppTheme.navy,
                        badge: "37 個完整詞卡"
                    ) {
                        activeRoute = .practice(nil)
                    }

                    modeCard(
                        title: "考試模式",
                        subtitle: "聽音選字・手寫不提示直接評分・看字唸音\n已熟練的注音改為低機率複習",
                        symbol: "★",
                        icon: "checkmark.seal.fill",
                        accent: AppTheme.successGreen,
                        badge: "待加強 \(appState.masteryStore.remainingCount) 個"
                    ) {
                        activeRoute = .quiz
                    }
                }
                .padding(.horizontal, 32)
                .frame(maxHeight: .infinity)

                // Quick preview of fixed example words
                HStack(spacing: 16) {
                    previewPill(symbol: "ㄛ", word: "婆婆", emoji: "👵")
                    previewPill(symbol: "ㄟ", word: "黑白", emoji: "⚫")
                    previewPill(symbol: "ㄠ", word: "貓咪", emoji: "🐱")
                    previewPill(symbol: "ㄥ", word: "燈籠", emoji: "🏮")
                    previewPill(symbol: "ㄤ", word: "陽光", emoji: "🌤️")
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 28)
            }
            .padding(.top, 28)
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

    private func modeCard(
        title: String,
        subtitle: String,
        symbol: String,
        icon: String,
        accent: Color,
        badge: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 68, height: 68)
                        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(accent))

                    Spacer()

                    Text(badge)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(accent)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(accent.opacity(0.12)))
                }

                Spacer()

                Text(symbol)
                    .font(.system(size: 84, weight: .bold))
                    .foregroundStyle(accent.opacity(0.88))
                    .frame(maxWidth: .infinity, alignment: .center)

                Spacer()

                Text(title)
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(AppTheme.ink)

                Text(subtitle)
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.mutedText)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(4)
            }
            .padding(32)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .handbookCard(border: accent.opacity(0.25), cornerRadius: 30)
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
