import SwiftUI
import BopomofoCore

/// Practice Mode: One Bopomofo symbol per page optimized for BOTH Portrait and Landscape iPad Pro.
/// Uses locked layout heights so nothing ever jumps up/down, maximizes the writing canvas,
/// displays score & stars beside the canvas, and automatically clears 1 second after completion
/// so kids can keep practicing writing continuously.
struct PracticeView: View {
    @EnvironmentObject private var speech: SpeechService
    @EnvironmentObject private var appState: AppState
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private var isCompact: Bool { horizontalSizeClass == .compact }
    private var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    var initialEntries: [BopomofoEntry]? = nil
    var onClose: (() -> Void)? = nil

    @State private var selectedCategory: BopomofoCategory? = nil
    @State private var isShuffled: Bool = false
    @State private var entries: [BopomofoEntry] = BopomofoData.all
    @State private var currentIndex: Int = 0

    // Handwriting canvas state
    @State private var completedStrokes: [[CGPoint]] = []
    @State private var currentStrokeIndex: Int = 0
    @State private var feedbackMessage: String? = nil
    @State private var feedbackIsError: Bool = false
    @State private var showTraceToggle: Bool = true
    @State private var autoClearWorkItem: DispatchWorkItem? = nil
    @AppStorage("com.bopomofokids.pencilOnly") private var pencilOnly: Bool = false

    // Score tracking (0–100) from StrokeValidator accuracy + mistakes
    @State private var strokeScores: [Double] = []
    @State private var stageMistakes: Int = 0
    @State private var lastScore: Int? = nil
    @State private var bestScore: Int? = nil
    @State private var practiceCount: Int = 0

    private var currentEntry: BopomofoEntry {
        guard !entries.isEmpty else { return BopomofoData.all[0] }
        return entries[min(currentIndex, entries.count - 1)]
    }

    var body: some View {
        VStack(spacing: isCompact ? 8 : 12) {
            topBar

            GeometryReader { proxy in
                let isLandscape = proxy.size.width > proxy.size.height
                if isLandscape && !isCompact {
                    HStack(spacing: 20) {
                        landscapeInfoCard
                            .frame(width: min(400, proxy.size.width * 0.36))
                            .frame(maxHeight: .infinity)
                        writingArea(availableSize: CGSize(
                            width: proxy.size.width - min(400, proxy.size.width * 0.36) - 60,
                            height: proxy.size.height
                        ))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .padding(.horizontal, 20)
                } else if isCompact {
                    let cardHeight: CGFloat = 172
                    VStack(spacing: 10) {
                        phoneInfoCard
                            .frame(height: cardHeight)
                        writingArea(availableSize: CGSize(
                            width: proxy.size.width - 24,
                            height: max(220, proxy.size.height - cardHeight - 12)
                        ))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .padding(.horizontal, 12)
                } else {
                    VStack(spacing: 14) {
                        portraitInfoCard
                        writingArea(availableSize: CGSize(
                            width: proxy.size.width - 36,
                            height: max(280, proxy.size.height - 238)
                        ))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .padding(.horizontal, 18)
                }
            }
            .clipped()

            symbolStrip
        }
        .padding(.top, isCompact ? 10 : 12)
        .padding(.bottom, isCompact ? 10 : 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            AppTheme.paperBackground.ignoresSafeArea()
        }
        .onAppear {
            if let initialEntries, !initialEntries.isEmpty {
                entries = initialEntries
            } else {
                reloadEntries()
            }
            resetForNewSymbol()
            speech.speakPracticeIntro(word: currentEntry.word, symbol: currentEntry.symbol)
        }
        .onDisappear {
            cancelPendingAutoClear()
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack(spacing: isCompact ? 6 : 10) {
            if let onClose {
                Button {
                    cancelPendingAutoClear()
                    onClose()
                } label: {
                    Label(isCompact ? "返回" : "回首頁", systemImage: "chevron.left")
                        .font(.system(size: isCompact ? 14 : 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(AppTheme.navy)
                        .padding(.horizontal, isCompact ? 10 : 12)
                        .padding(.vertical, isCompact ? 6 : 7)
                        .background(Capsule().fill(AppTheme.navyLight))
                }
                .fixedSize()
            }

            if initialEntries == nil {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: isCompact ? 5 : 6) {
                        filterPill(title: "全部", category: nil)
                        ForEach(BopomofoCategory.allCases) { cat in
                            filterPill(title: cat.title, category: cat)
                        }
                    }
                }
            } else {
                Text("複習（\(entries.count) 個）")
                    .font(.system(size: isCompact ? 14 : 16, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.hintOrange)
                    .lineLimit(1)
            }

            if !isCompact { Spacer() }

            if initialEntries == nil {
                Button {
                    isShuffled.toggle()
                    reloadEntries()
                } label: {
                    Group {
                        if isCompact {
                            Image(systemName: isShuffled ? "shuffle" : "list.number")
                        } else {
                            Label(isShuffled ? "隨機" : "標準", systemImage: isShuffled ? "shuffle" : "list.number")
                        }
                    }
                    .font(.system(size: isCompact ? 14 : 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(isShuffled ? .white : AppTheme.navy)
                    .padding(.horizontal, isCompact ? 9 : 12)
                    .padding(.vertical, isCompact ? 6 : 7)
                    .background(Capsule().fill(isShuffled ? AppTheme.navy : AppTheme.navyLight))
                }
                .fixedSize()
            }

            Text("\(currentIndex + 1)/\(entries.count)")
                .font(.system(size: isCompact ? 13 : 16, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.mutedText)
                .monospacedDigit()
                .frame(minWidth: isCompact ? 38 : 48, alignment: .trailing)
        }
        .padding(.horizontal, isCompact ? 12 : 18)
        .frame(height: isCompact ? 36 : 40)
    }

    private func filterPill(title: String, category: BopomofoCategory?) -> some View {
        let selected = selectedCategory == category
        return Button {
            selectedCategory = category
            reloadEntries()
        } label: {
            Text(title)
                .font(.system(size: isCompact ? 13 : 15, weight: .bold, design: .rounded))
                .foregroundStyle(selected ? .white : AppTheme.navy)
                .padding(.horizontal, isCompact ? 9 : 12)
                .padding(.vertical, isCompact ? 5 : 6)
                .background(Capsule().fill(selected ? AppTheme.navy : Color.white))
                .overlay(Capsule().stroke(AppTheme.navy.opacity(0.2), lineWidth: 1))
        }
        .fixedSize()
    }

    // MARK: - iPhone Compact Info Card

    private var phoneInfoCard: some View {
        VStack(spacing: 8) {
            HStack(alignment: .center, spacing: 10) {
                Text(currentEntry.symbol)
                    .font(.system(size: 62, weight: .bold))
                    .foregroundStyle(AppTheme.navy)
                    .frame(width: 72)

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(currentEntry.emoji)
                            .font(.system(size: 24))
                        Text(currentEntry.word)
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.ink)
                        Text("(\(currentEntry.strokeCount)筆)")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(AppTheme.mutedText)
                    }
                    HStack(spacing: 6) {
                        ForEach(currentEntry.syllables) { syllable in
                            ZhuyinSyllableView(
                                syllable: syllable,
                                highlightSymbol: currentEntry.symbol,
                                scale: 0.62
                            )
                        }
                    }
                }

                Spacer(minLength: 2)

                VStack(spacing: 6) {
                    Button {
                        speech.speakSymbol(currentEntry.symbol)
                    } label: {
                        Label("注音", systemImage: "speaker.wave.2.fill")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(width: 72)
                            .padding(.vertical, 6)
                            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(AppTheme.navy))
                    }
                    Button {
                        speech.speakWord(currentEntry.word)
                    } label: {
                        Label("詞語", systemImage: "text.bubble.fill")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.navy)
                            .frame(width: 72)
                            .padding(.vertical, 6)
                            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(AppTheme.navyLight))
                    }
                }
            }

            HStack(spacing: 8) {
                strokeHintBox
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                scoreChip(title: "本次", score: lastScore, compact: true)
                    .frame(width: 72, height: 50)
                scoreChip(title: "最高", score: bestScore, compact: true)
                    .frame(width: 72, height: 50)
            }
        }
        .padding(12)
        .handbookCard(cornerRadius: 20)
    }

    // MARK: - Portrait Compact Info Card (leaves maximum room for huge writing canvas)

    private var portraitInfoCard: some View {
        VStack(spacing: 10) {
            HStack(alignment: .center, spacing: 14) {
                Text(currentEntry.symbol)
                    .font(.system(size: 86, weight: .bold))
                    .foregroundStyle(AppTheme.navy)
                    .frame(width: 96)

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(currentEntry.emoji)
                            .font(.system(size: 30))
                        Text(currentEntry.word)
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.ink)
                        Text("· 共 \(currentEntry.strokeCount) 筆")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(AppTheme.mutedText)
                    }

                    HStack(spacing: 8) {
                        ForEach(currentEntry.syllables) { syllable in
                            ZhuyinSyllableView(
                                syllable: syllable,
                                highlightSymbol: currentEntry.symbol,
                                scale: 0.78
                            )
                        }
                    }
                }

                Spacer(minLength: 4)

                // Compact vertical audio buttons
                VStack(spacing: 8) {
                    Button {
                        speech.speakSymbol(currentEntry.symbol)
                    } label: {
                        Label("讀注音", systemImage: "speaker.wave.2.fill")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(width: 112)
                            .padding(.vertical, 8)
                            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(AppTheme.navy))
                    }

                    Button {
                        speech.speakWord(currentEntry.word)
                    } label: {
                        Label("念詞語", systemImage: "text.bubble.fill")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.navy)
                            .frame(width: 112)
                            .padding(.vertical, 8)
                            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(AppTheme.navyLight))
                    }
                }
            }

            // Fixed-height row: Stroke hint (left) + Score chips (right)
            HStack(spacing: 10) {
                strokeHintBox
                    .frame(maxWidth: .infinity)
                    .frame(height: 62)

                scoreChip(title: "本次", score: lastScore, compact: true)
                    .frame(width: 108, height: 62)

                scoreChip(title: "最高", score: bestScore, compact: true)
                    .frame(width: 108, height: 62)
            }
        }
        .padding(14)
        .frame(height: 214)
        .handbookCard(cornerRadius: 22)
    }

    // MARK: - Landscape Side Info Card

    private var landscapeInfoCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text(currentEntry.groupTitle)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.navy)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(AppTheme.navyLight))
                Spacer()
                Text("共 \(currentEntry.strokeCount) 筆 · 已練 \(practiceCount) 次")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppTheme.mutedText)
            }

            HStack(spacing: 18) {
                Text(currentEntry.symbol)
                    .font(.system(size: 108, weight: .bold))
                    .foregroundStyle(AppTheme.navy)
                VStack(alignment: .leading, spacing: 8) {
                    Text(currentEntry.emoji)
                        .font(.system(size: 52))
                    Text(currentEntry.word)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.ink)
                    Text(currentEntry.wordCategory)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(AppTheme.mutedText)
                }
            }

            HStack(spacing: 10) {
                ForEach(currentEntry.syllables) { syllable in
                    ZhuyinSyllableView(
                        syllable: syllable,
                        highlightSymbol: currentEntry.symbol,
                        scale: 0.95
                    )
                }
            }

            HStack(spacing: 10) {
                Button {
                    speech.speakSymbol(currentEntry.symbol)
                } label: {
                    Label("讀注音", systemImage: "speaker.wave.2.fill")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(AppTheme.navy))
                }

                Button {
                    speech.speakWord(currentEntry.word)
                } label: {
                    Label("念詞語", systemImage: "text.bubble.fill")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.navy)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(AppTheme.navyLight))
                }
            }

            strokeHintBox
                .frame(height: 76)

            HStack(spacing: 12) {
                scoreChip(title: "本次分數", score: lastScore, compact: false)
                scoreChip(title: "最高紀錄", score: bestScore, compact: false)
            }

            Spacer(minLength: 0)
        }
        .padding(20)
        .handbookCard()
    }

    private var strokeHintBox: some View {
        HStack(alignment: .center, spacing: isCompact ? 6 : 10) {
            if currentStrokeIndex < currentEntry.strokeCount {
                Text("\(currentStrokeIndex + 1)")
                    .font(.system(size: isCompact ? 12 : 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: isCompact ? 20 : 24, height: isCompact ? 20 : 24)
                    .background(Circle().fill(AppTheme.hintOrange))
                Text(currentEntry.strokes[currentStrokeIndex].hint)
                    .font(.system(size: isCompact ? 11.5 : 15, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            } else {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: isCompact ? 18 : 22))
                    .foregroundStyle(AppTheme.successGreen)
                Text("寫完成囉！1 秒後自動清空再寫一次")
                    .font(.system(size: isCompact ? 12 : 15, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.successGreen)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, isCompact ? 8 : 12)
        .frame(maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(currentStrokeIndex < currentEntry.strokeCount ? AppTheme.hintOrangeLight : AppTheme.successGreenLight)
        )
    }

    private func scoreChip(title: String, score: Int?, compact: Bool) -> some View {
        let starCount: Int = {
            guard let score else { return 0 }
            if score >= 90 { return 3 }
            if score >= 75 { return 2 }
            return 1
        }()

        return VStack(spacing: compact ? 2 : 4) {
            Text(title)
                .font(.system(size: compact ? 11 : 13, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.mutedText)
            HStack(spacing: 2) {
                ForEach(0..<3, id: \.self) { idx in
                    Image(systemName: idx < starCount ? "star.fill" : "star")
                        .font(.system(size: compact ? 12 : 16))
                        .foregroundStyle(idx < starCount ? Color.orange : AppTheme.gridCrosshair)
                }
            }
            Text(score.map { "\($0) 分" } ?? "--")
                .font(.system(size: compact ? 15 : 18, weight: .black, design: .rounded))
                .foregroundStyle(score == nil ? AppTheme.mutedText : AppTheme.successGreen)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, compact ? 4 : 8)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(score == nil ? AppTheme.paperBackground : AppTheme.successGreenLight)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke((score == nil ? AppTheme.gridCrosshair : AppTheme.successGreen).opacity(0.45), lineWidth: 1.5)
        )
    }

    // MARK: - Writing Area (maximizes square canvas with zero jumping)

    private func writingArea(availableSize: CGSize) -> some View {
        let feedbackH: CGFloat = isCompact ? 40 : 48
        let actionsH: CGFloat = isCompact ? 42 : 48
        let gap: CGFloat = isCompact ? 8 : 12
        let reservedVertical: CGFloat = feedbackH + actionsH + gap * 2 + 4
        let canvasSide = max(210, min(availableSize.width, availableSize.height - reservedVertical, 580))

        return VStack(spacing: gap) {
            // Fixed-height feedback bar + trace toggle
            HStack(spacing: isCompact ? 6 : 10) {
                Image(systemName: feedbackIsError ? "exclamationmark.triangle.fill" : (currentStrokeIndex >= currentEntry.strokeCount ? "star.fill" : "pencil.tip"))
                    .font(.system(size: isCompact ? 13 : 16))
                    .foregroundStyle(feedbackIsError ? AppTheme.hintOrange : (currentStrokeIndex >= currentEntry.strokeCount ? AppTheme.successGreen : AppTheme.navy))
                Text(feedbackMessage ?? (isCompact ? "從 ① 開始寫「\(currentEntry.symbol)」" : "從橘色亮點 ① 開始寫「\(currentEntry.symbol)」，寫完 1 秒後自動清空"))
                    .font(.system(size: isCompact ? 13 : 16, weight: .bold, design: .rounded))
                    .foregroundStyle(feedbackIsError ? AppTheme.hintOrange : (currentStrokeIndex >= currentEntry.strokeCount ? AppTheme.successGreen : AppTheme.ink))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 4)
                if isPad {
                    Button {
                        pencilOnly.toggle()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: pencilOnly ? "applepencil.tip" : "hand.draw")
                                .font(.system(size: 13, weight: .bold))
                            Text(pencilOnly ? "僅用筆" : "筆＋手")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                        }
                        .foregroundStyle(pencilOnly ? .white : AppTheme.navy)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(pencilOnly ? AppTheme.navy : AppTheme.navyLight))
                    }
                    .fixedSize()
                }

                HStack(spacing: 4) {
                    Toggle("描紅", isOn: $showTraceToggle)
                        .toggleStyle(.switch)
                        .labelsHidden()
                        .scaleEffect(isCompact ? 0.8 : 1.0)
                    Text("描紅")
                        .font(.system(size: isCompact ? 12 : 14, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.mutedText)
                }
                .fixedSize()
            }
            .padding(.horizontal, isCompact ? 10 : 14)
            .frame(height: feedbackH)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(feedbackIsError ? AppTheme.hintOrangeLight : (currentStrokeIndex >= currentEntry.strokeCount ? AppTheme.successGreenLight : Color.white))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke((feedbackIsError ? AppTheme.hintOrange : (currentStrokeIndex >= currentEntry.strokeCount ? AppTheme.successGreen : AppTheme.gridCrosshair)).opacity(0.6), lineWidth: 1)
            )

            // Huge locked-size square crosshair canvas
            StrokeCanvasView(
                entry: currentEntry,
                completedStrokes: $completedStrokes,
                currentStrokeIndex: $currentStrokeIndex,
                feedbackMessage: $feedbackMessage,
                feedbackIsError: $feedbackIsError,
                showTraceSymbol: showTraceToggle,
                showStrokeGuide: showTraceToggle,
                highlightErrorStroke: feedbackIsError,
                onStrokeEvaluated: handleStrokeEvaluated,
                onCompletedAllStrokes: handleCompletedWriting
            )
            .frame(width: canvasSide, height: canvasSide)

            // Bottom action buttons (fixed height, never overlaps symbol strip)
            HStack(spacing: isCompact ? 8 : 14) {
                Button {
                    goPrevious()
                } label: {
                    Label("上一個", systemImage: "arrow.left")
                        .font(.system(size: isCompact ? 14 : 17, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.navy)
                        .padding(.horizontal, isCompact ? 14 : 20)
                        .padding(.vertical, isCompact ? 9 : 11)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(AppTheme.navyLight))
                }
                .disabled(currentIndex == 0)
                .opacity(currentIndex == 0 ? 0.45 : 1)

                Button {
                    clearCanvasOnly()
                } label: {
                    Label(isCompact ? "重寫" : "清空重寫", systemImage: "arrow.counterclockwise")
                        .font(.system(size: isCompact ? 14 : 17, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.ink)
                        .padding(.horizontal, isCompact ? 14 : 20)
                        .padding(.vertical, isCompact ? 9 : 11)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.white))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(AppTheme.gridBorder, lineWidth: 1))
                }

                Button {
                    goNext()
                } label: {
                    Label(currentIndex + 1 < entries.count ? "下一個" : "完成", systemImage: "arrow.right")
                        .font(.system(size: isCompact ? 14 : 17, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, isCompact ? 16 : 22)
                        .padding(.vertical, isCompact ? 9 : 11)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(AppTheme.navy))
                }
            }
            .frame(height: actionsH)
        }
    }

    // MARK: - Bottom Quick-Jump Symbol Strip

    private var symbolStrip: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(entries.enumerated()), id: \.element.id) { index, item in
                        let isSelected = index == currentIndex
                        let isMastered = appState.masteryStore.isMastered(item.symbol)
                        Button {
                            currentIndex = index
                            resetForNewSymbol()
                            speech.speakPracticeIntro(word: item.word, symbol: item.symbol)
                        } label: {
                            ZStack(alignment: .topTrailing) {
                                Text(item.symbol)
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundStyle(isSelected ? .white : AppTheme.ink)
                                    .frame(width: 48, height: 48)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .fill(isSelected ? AppTheme.navy : Color.white)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(isSelected ? AppTheme.navy : AppTheme.gridCrosshair, lineWidth: 1.5)
                                    )
                                if isMastered {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 13))
                                        .foregroundStyle(AppTheme.successGreen)
                                        .background(Circle().fill(Color.white))
                                        .offset(x: 4, y: -4)
                                }
                            }
                        }
                        .id(item.id)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 4)
            }
            .onChange(of: currentIndex) { _, newValue in
                if entries.indices.contains(newValue) {
                    withAnimation {
                        proxy.scrollTo(entries[newValue].id, anchor: .center)
                    }
                }
            }
        }
        .frame(height: 58)
    }

    // MARK: - Actions

    private func reloadEntries() {
        var list = BopomofoData.entries(in: selectedCategory)
        if isShuffled {
            list.shuffle()
        }
        entries = list
        currentIndex = 0
        resetForNewSymbol()
    }

    private func handleStrokeEvaluated(_ result: StrokeValidationResult) {
        switch result {
        case .correct(let accuracy):
            strokeScores.append(accuracy)
        default:
            stageMistakes += 1
        }
    }

    private func computeCurrentScore() -> Int {
        guard !strokeScores.isEmpty else { return 0 }
        let avg = strokeScores.reduce(0, +) / Double(strokeScores.count)
        let base = avg * 100.0
        let penalty = Double(stageMistakes) * 8.0
        return Int(max(0.0, min(100.0, (base - penalty).rounded())))
    }

    private func handleCompletedWriting() {
        let score = computeCurrentScore()
        let finishedSymbol = currentEntry.symbol
        lastScore = score
        if let best = bestScore {
            bestScore = max(best, score)
        } else {
            bestScore = score
        }
        practiceCount += 1
        feedbackIsError = false
        feedbackMessage = "太棒了！「\(finishedSymbol)」得到 \(score) 分！1 秒後清空再寫一遍"
        speech.speak("太棒了！得到 \(score) 分！", rate: 0.43)

        // Cancel any previous timer and schedule a safe 1-second auto-clear for continuous practice
        cancelPendingAutoClear()
        let work = DispatchWorkItem { [finishedSymbol] in
            guard self.currentEntry.symbol == finishedSymbol else { return }
            self.clearCanvasOnly()
        }
        autoClearWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: work)
    }

    private func cancelPendingAutoClear() {
        autoClearWorkItem?.cancel()
        autoClearWorkItem = nil
    }

    private func clearCanvasOnly() {
        cancelPendingAutoClear()
        completedStrokes = []
        currentStrokeIndex = 0
        strokeScores = []
        stageMistakes = 0
        feedbackIsError = false
        feedbackMessage = nil
    }

    private func resetForNewSymbol() {
        clearCanvasOnly()
        lastScore = nil
        bestScore = nil
        practiceCount = 0
    }

    private func goPrevious() {
        guard currentIndex > 0 else { return }
        currentIndex -= 1
        resetForNewSymbol()
        speech.speakPracticeIntro(word: currentEntry.word, symbol: currentEntry.symbol)
    }

    private func goNext() {
        guard currentIndex + 1 < entries.count else {
            cancelPendingAutoClear()
            onClose?()
            return
        }
        currentIndex += 1
        resetForNewSymbol()
        speech.speakPracticeIntro(word: currentEntry.word, symbol: currentEntry.symbol)
    }
}
