import SwiftUI
import BopomofoCore

/// Displays mastery status for all 37 Bopomofo symbols with option to reset progress.
struct ProgressDashboardView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState
    @State private var showResetAlert = false

    private let columns = [GridItem(.adaptive(minimum: 112), spacing: 14)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Summary banner
                    HStack(spacing: 20) {
                        statCard(title: "已熟練", value: "\(appState.masteryStore.masteredCount)", color: AppTheme.successGreen, bg: AppTheme.successGreenLight)
                        statCard(title: "待加強", value: "\(appState.masteryStore.remainingCount)", color: AppTheme.navy, bg: AppTheme.navyLight)
                        statCard(title: "總計", value: "37", color: AppTheme.ink, bg: Color.white)
                    }

                    ForEach(BopomofoCategory.allCases) { category in
                        VStack(alignment: .leading, spacing: 12) {
                            Text("\(category.title) — \(category.subtitle)")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(AppTheme.navy)

                            LazyVGrid(columns: columns, spacing: 14) {
                                ForEach(BopomofoData.entries(in: category)) { entry in
                                    let stats = appState.masteryStore.stats(for: entry.symbol)
                                    symbolCell(entry: entry, stats: stats)
                                }
                            }
                        }
                    }
                }
                .padding(24)
            }
            .background(AppTheme.paperBackground)
            .navigationTitle("學習進度")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("清除紀錄", role: .destructive) {
                        showResetAlert = true
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
            .alert("確定要清除所有學習進度嗎？", isPresented: $showResetAlert) {
                Button("取消", role: .cancel) {}
                Button("清除", role: .destructive) {
                    appState.masteryStore.resetAll()
                    appState.refresh()
                }
            } message: {
                Text("所有注音的熟練狀態都會重新計算。")
            }
        }
    }

    private func statCard(title: String, value: String, color: Color, bg: Color) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 34, weight: .black, design: .rounded))
                .foregroundStyle(color)
            Text(title)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.mutedText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(bg))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(color.opacity(0.25), lineWidth: 1))
    }

    private func symbolCell(entry: BopomofoEntry, stats: SymbolStats) -> some View {
        let bg: Color = stats.isMastered
            ? AppTheme.successGreenLight
            : (stats.attempts > 0 ? AppTheme.progressAmberLight : Color.white)
        let accent: Color = stats.isMastered
            ? AppTheme.successGreen
            : (stats.attempts > 0 ? AppTheme.progressAmber : AppTheme.mutedText)

        return VStack(spacing: 6) {
            HStack {
                Text(entry.word)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppTheme.mutedText)
                Spacer()
                if stats.isMastered {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.successGreen)
                }
            }
            Text(entry.symbol)
                .font(.system(size: 38, weight: .bold, design: .serif))
                .foregroundStyle(AppTheme.navy)
            Text(stats.attempts == 0 ? "未練習" : "對 \(stats.correctCount)/\(stats.attempts) · 連對 \(stats.streak)")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(accent)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(bg))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(accent.opacity(0.35), lineWidth: 1.5))
    }
}
