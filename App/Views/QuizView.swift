import SwiftUI
import BopomofoCore

/// Adaptive Quiz Mode supporting 3 question types:
/// 1. 聽音選字 — Plays word & Zhuyin via Meijia TTS; pick the matching symbol.
/// 2. 看詞手寫 — Pure exam mode: NO stroke hints or orange guides; grades silently and gives a direct 0–100 score.
/// 3. 看字唸音 — Shows a Bopomofo symbol, records the student's spoken `zh-TW` pronunciation, and scores it via `PronunciationMatcher`.
struct QuizView: View {
    @EnvironmentObject private var speech: SpeechService
    @EnvironmentObject private var appState: AppState
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @StateObject private var recognizer = SpeechRecognitionService()

    private var isCompact: Bool { horizontalSizeClass == .compact }

    var onClose: () -> Void
    var onPracticeMissed: ([BopomofoEntry]) -> Void

    enum QuizFormat: String, CaseIterable, Identifiable {
        case listenAndPick = "聽音選字"
        case handwrite = "看詞手寫"
        case speakSymbol = "看字唸音"
        case mixed = "混合題型"
        var id: String { rawValue }
    }

    enum QuestionKind: Equatable {
        case listenAndPick
        case handwrite
        case speakSymbol
    }

    enum QuizPhase {
        case setup
        case active
        case summary
    }

    struct QuizQuestion: Identifiable {
        let id = UUID()
        let entry: BopomofoEntry
        let kind: QuestionKind
        let choices: [BopomofoEntry]
    }

    @State private var phase: QuizPhase = .setup
    @State private var questionCount: Int = 10
    @State private var selectedFormat: QuizFormat = .mixed
    @State private var selectedCategory: BopomofoCategory? = nil
    @State private var includeMastered: Bool = true
    @State private var showResetAlert: Bool = false

    @State private var questions: [QuizQuestion] = []
    @State private var currentIndex: Int = 0
    @State private var correctAnswers: Int = 0
    @State private var questionScores: [Int] = []
    @State private var missedEntries: [BopomofoEntry] = []
    @State private var newlyMastered: [BopomofoEntry] = []

    // Active question states
    @State private var selectedChoiceSymbol: String? = nil
    @State private var questionAnswered: Bool = false
    @State private var lastWasCorrect: Bool = false
    @State private var currentQuestionScore: Int? = nil

    // Handwriting exam states (silent grading, zero hints)
    @State private var completedStrokes: [[CGPoint]] = []
    @State private var currentStrokeIndex: Int = 0
    @State private var writeStrokeScores: [Double] = []
    @State private var feedbackMessage: String? = nil
    @State private var feedbackIsError: Bool = false

    private var currentQuestion: QuizQuestion? {
        guard questions.indices.contains(currentIndex) else { return nil }
        return questions[currentIndex]
    }

    private var availableUnmasteredCount: Int {
        BopomofoData.entries(in: selectedCategory).filter { !appState.masteryStore.isMastered($0.symbol) }.count
    }

    private var averageScore: Int {
        guard !questionScores.isEmpty else { return 0 }
        let total = questionScores.reduce(0, +)
        return Int((Double(total) / Double(questionScores.count)).rounded())
    }

    var body: some View {
        VStack(spacing: isCompact ? 10 : 16) {
            headerBar

            switch phase {
            case .setup:
                setupView
            case .active:
                if let q = currentQuestion {
                    activeQuestionView(q)
                }
            case .summary:
                summaryView
            }
        }
        .padding(.horizontal, isCompact ? 12 : 24)
        .padding(.top, isCompact ? 10 : 20)
        .padding(.bottom, isCompact ? 12 : 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            AppTheme.paperBackground.ignoresSafeArea()
        }
        .onDisappear {
            recognizer.stopListening(triggerCallback: false)
        }
    }

    private var headerBar: some View {
        HStack {
            Button {
                recognizer.stopListening(triggerCallback: false)
                onClose()
            } label: {
                Label(isCompact ? "返回" : "回首頁", systemImage: "chevron.left")
                    .font(.system(size: isCompact ? 14 : 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppTheme.navy)
                    .padding(.horizontal, isCompact ? 10 : 14)
                    .padding(.vertical, isCompact ? 6 : 8)
                    .background(Capsule().fill(AppTheme.navyLight))
            }
            .fixedSize()

            Spacer()

            if phase == .active {
                Text("第 \(currentIndex + 1) / \(questions.count) 題")
                    .font(.system(size: isCompact ? 15 : 18, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.navy)
                    .monospacedDigit()
            } else {
                Text("考試模式")
                    .font(.system(size: isCompact ? 17 : 20, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.navy)
            }

            Spacer()

            Label(isCompact ? "\(appState.masteryStore.masteredCount)/37" : "已熟練 \(appState.masteryStore.masteredCount)/37", systemImage: "star.fill")
                .font(.system(size: isCompact ? 13 : 15, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.successGreen)
                .padding(.horizontal, isCompact ? 10 : 12)
                .padding(.vertical, isCompact ? 6 : 7)
                .background(Capsule().fill(AppTheme.successGreenLight))
                .fixedSize()
        }
    }

    // MARK: - Setup

    private var setupView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: isCompact ? 14 : 24) {
                if !isCompact { Spacer(minLength: 0) }

                VStack(spacing: isCompact ? 16 : 22) {
                    Text("準備好了嗎？開始小測驗！")
                        .font(.system(size: isCompact ? 22 : 30, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.navy)

                    Text("手寫考試不給提示，寫完直接評分；唸音題請大聲唸出畫面上的注音。已經會的注音仍會低機率複習喔！")
                        .font(.system(size: isCompact ? 14 : 17, design: .rounded))
                        .foregroundStyle(AppTheme.mutedText)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 660)

                    // Question count
                    VStack(alignment: .leading, spacing: 8) {
                        Text("題目數量")
                            .font(.system(size: isCompact ? 15 : 17, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.ink)
                        HStack(spacing: isCompact ? 8 : 12) {
                            ForEach([5, 10, 15], id: \.self) { count in
                                selectableChip(title: "\(count) 題", selected: questionCount == count) {
                                    questionCount = count
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: isCompact ? .leading : .center)

                    // Format
                    VStack(alignment: .leading, spacing: 8) {
                        Text("題型")
                            .font(.system(size: isCompact ? 15 : 17, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.ink)
                        if isCompact {
                            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                                ForEach(QuizFormat.allCases) { format in
                                    selectableChip(title: format.rawValue, selected: selectedFormat == format, fullWidth: true) {
                                        selectedFormat = format
                                    }
                                }
                            }
                        } else {
                            HStack(spacing: 10) {
                                ForEach(QuizFormat.allCases) { format in
                                    selectableChip(title: format.rawValue, selected: selectedFormat == format) {
                                        selectedFormat = format
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: isCompact ? .leading : .center)

                    // Category
                    VStack(alignment: .leading, spacing: 8) {
                        Text("範圍")
                            .font(.system(size: isCompact ? 15 : 17, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.ink)
                        HStack(spacing: isCompact ? 6 : 12) {
                            selectableChip(title: "全部", selected: selectedCategory == nil) {
                                selectedCategory = nil
                            }
                            ForEach(BopomofoCategory.allCases) { cat in
                                selectableChip(title: cat.title, selected: selectedCategory == cat) {
                                    selectedCategory = cat
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: isCompact ? .leading : .center)

                    // Include mastered toggle (low probability by default)
                    Toggle(isOn: $includeMastered) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("已熟練的注音也偶爾複習（低機率）")
                                .font(.system(size: isCompact ? 14 : 17, weight: .bold, design: .rounded))
                                .foregroundStyle(AppTheme.ink)
                            Text(includeMastered
                                 ? "會的詞語也會出現，但機率比不熟的低很多"
                                 : "目前還有 \(availableUnmasteredCount) 個尚未熟練的注音可出題")
                                .font(.system(size: isCompact ? 12 : 14, design: .rounded))
                                .foregroundStyle(AppTheme.mutedText)
                        }
                    }
                    .tint(AppTheme.navy)
                    .padding(.horizontal, 4)

                    HStack(spacing: isCompact ? 10 : 16) {
                        Button {
                            showResetAlert = true
                        } label: {
                            Label(isCompact ? "重置經驗" : "重置學習經驗", systemImage: "arrow.counterclockwise")
                                .font(.system(size: isCompact ? 15 : 17, weight: .bold, design: .rounded))
                                .foregroundStyle(AppTheme.hintOrange)
                                .padding(.horizontal, isCompact ? 14 : 20)
                                .padding(.vertical, isCompact ? 13 : 16)
                                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(AppTheme.hintOrangeLight))
                        }

                        Button {
                            startQuiz()
                        } label: {
                            Label("開始考試", systemImage: "play.fill")
                                .font(.system(size: isCompact ? 18 : 22, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(maxWidth: isCompact ? .infinity : 280)
                                .padding(.vertical, isCompact ? 13 : 16)
                                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(AppTheme.navy))
                        }
                        .disabled(!includeMastered && availableUnmasteredCount == 0)
                    }
                    .padding(.top, 4)
                }
                .padding(isCompact ? 18 : 32)
                .frame(maxWidth: 760)
                .handbookCard()
                .alert("確定要重置所有學習經驗嗎？", isPresented: $showResetAlert) {
                    Button("取消", role: .cancel) {}
                    Button("重置", role: .destructive) {
                        appState.masteryStore.resetAll()
                        appState.refresh()
                    }
                } message: {
                    Text("所有注音的答對次數與熟練度都會歸零，重新開始計算。")
                }

                if !isCompact { Spacer(minLength: 0) }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func selectableChip(title: String, selected: Bool, fullWidth: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: isCompact ? 14 : 16, weight: .bold, design: .rounded))
                .foregroundStyle(selected ? .white : AppTheme.navy)
                .padding(.horizontal, isCompact ? 12 : 18)
                .padding(.vertical, isCompact ? 9 : 11)
                .frame(maxWidth: fullWidth ? .infinity : nil)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(selected ? AppTheme.navy : AppTheme.navyLight))
        }
    }

    // MARK: - Active Question

    private func activeQuestionView(_ q: QuizQuestion) -> some View {
        VStack(spacing: 18) {
            ProgressView(value: Double(currentIndex + (questionAnswered ? 1 : 0)), total: Double(max(questions.count, 1)))
                .tint(AppTheme.navy)
                .frame(maxWidth: 640)

            switch q.kind {
            case .listenAndPick:
                multipleChoiceQuestionView(q)
            case .handwrite:
                handwritingQuestionView(q)
            case .speakSymbol:
                speakingQuestionView(q)
            }

            // Fixed-height bottom slot for Next Question button
            HStack {
                if questionAnswered {
                    Button {
                        advanceQuestion()
                    } label: {
                        Label(currentIndex + 1 < questions.count ? "下一題" : "查看成績", systemImage: "arrow.right.circle.fill")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 14)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(AppTheme.navy))
                    }
                }
            }
            .frame(height: 54)

            Spacer(minLength: 0)
        }
    }

    // MARK: - 1. 聽音選字

    private func multipleChoiceQuestionView(_ q: QuizQuestion) -> some View {
        VStack(spacing: isCompact ? 14 : 24) {
            VStack(spacing: isCompact ? 10 : 12) {
                Text("聽聲音，選出正確的注音符號")
                    .font(.system(size: isCompact ? 18 : 24, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.ink)

                HStack(spacing: isCompact ? 10 : 14) {
                    Button {
                        speech.speakQuizPrompt(word: q.entry.word, symbol: q.entry.symbol, isHandwriting: false)
                    } label: {
                        Label(isCompact ? "再聽一次" : "再聽一次題目", systemImage: "speaker.wave.3.fill")
                            .font(.system(size: isCompact ? 15 : 19, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, isCompact ? 14 : 22)
                            .padding(.vertical, isCompact ? 10 : 14)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(AppTheme.navy))
                    }

                    Text("\(q.entry.emoji) \(q.entry.word)")
                        .font(.system(size: isCompact ? 19 : 24, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.navy)
                        .padding(.horizontal, isCompact ? 14 : 20)
                        .padding(.vertical, isCompact ? 9 : 12)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(AppTheme.navyLight))
                }
            }
            .padding(isCompact ? 16 : 24)
            .handbookCard()

            LazyVGrid(columns: [GridItem(.flexible(), spacing: isCompact ? 12 : 20), GridItem(.flexible(), spacing: isCompact ? 12 : 20)], spacing: isCompact ? 12 : 20) {
                ForEach(q.choices) { choice in
                    choiceButton(for: choice, target: q.entry)
                }
            }
            .frame(maxWidth: 680)
        }
    }

    private func choiceButton(for choice: BopomofoEntry, target: BopomofoEntry) -> some View {
        let isCorrect = choice.symbol == target.symbol
        let isSelected = selectedChoiceSymbol == choice.symbol

        let bg: Color = {
            if !questionAnswered { return Color.white }
            if isCorrect { return AppTheme.successGreenLight }
            if isSelected { return AppTheme.hintOrangeLight }
            return Color.white.opacity(0.6)
        }()

        let border: Color = {
            if !questionAnswered { return AppTheme.gridCrosshair }
            if isCorrect { return AppTheme.successGreen }
            if isSelected { return AppTheme.hintOrange }
            return AppTheme.gridCrosshair.opacity(0.4)
        }()

        return Button {
            guard !questionAnswered else { return }
            selectedChoiceSymbol = choice.symbol
            recordOutcome(entry: target, isCorrect: isCorrect, score: isCorrect ? 100 : 0)
        } label: {
            VStack(spacing: isCompact ? 6 : 8) {
                Text(choice.symbol)
                    .font(.system(size: isCompact ? 56 : 76, weight: .bold))
                    .foregroundStyle(questionAnswered && isCorrect ? AppTheme.successGreen : AppTheme.navy)
                Text(questionAnswered && isCorrect ? "\(choice.emoji) \(choice.word)" : " ")
                    .font(.system(size: isCompact ? 15 : 18, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.successGreen)
            }
            .frame(maxWidth: .infinity, minHeight: isCompact ? 124 : 165)
            .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(bg))
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(border, lineWidth: questionAnswered && (isCorrect || isSelected) ? 3.5 : 1.5))
            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 2. 看詞手寫 (Exam Mode: NO hints, direct score!)

    private func handwritingQuestionView(_ q: QuizQuestion) -> some View {
        GeometryReader { proxy in
            let isLandscape = proxy.size.width > proxy.size.height
            let infoCard = handwritingInfoCard(q)
            let canvasSide: CGFloat = (isLandscape && !isCompact)
                ? min(440, proxy.size.height - 68)
                : min(440, proxy.size.width - (isCompact ? 16 : 40), max(210, proxy.size.height - (isCompact ? 245 : 300)))

            let canvasSection = VStack(spacing: 12) {
                StrokeCanvasView(
                    entry: q.entry,
                    completedStrokes: $completedStrokes,
                    currentStrokeIndex: $currentStrokeIndex,
                    feedbackMessage: $feedbackMessage,
                    feedbackIsError: $feedbackIsError,
                    showTraceSymbol: false,
                    showStrokeGuide: false,
                    highlightErrorStroke: false,
                    examMode: true,
                    onStrokeEvaluated: { result in
                        guard !questionAnswered else { return }
                        if case .correct(let accuracy) = result {
                            writeStrokeScores.append(accuracy)
                        } else {
                            writeStrokeScores.append(0.0)
                        }
                    },
                    onCompletedAllStrokes: {
                        guard !questionAnswered else { return }
                        gradeHandwriting(target: q.entry)
                    }
                )
                .frame(width: canvasSide, height: canvasSide)
                .allowsHitTesting(!questionAnswered)

                HStack(spacing: 12) {
                    Button {
                        completedStrokes = []
                        currentStrokeIndex = 0
                        writeStrokeScores = []
                        feedbackMessage = nil
                    } label: {
                        Label("清空重寫", systemImage: "arrow.counterclockwise")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.ink)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(AppTheme.gridBorder, lineWidth: 1))
                    }
                    .disabled(questionAnswered)
                    .opacity(questionAnswered ? 0.45 : 1)

                    Button {
                        gradeHandwriting(target: q.entry)
                    } label: {
                        Label("交卷看分數", systemImage: "checkmark.circle.fill")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(AppTheme.navy))
                    }
                    .disabled(questionAnswered || completedStrokes.isEmpty)
                    .opacity(questionAnswered || completedStrokes.isEmpty ? 0.45 : 1)
                }
                .frame(height: 44)
            }

            if isLandscape && !isCompact {
                HStack(spacing: 24) {
                    infoCard.frame(width: 340)
                    canvasSection
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: isCompact ? 10 : 16) {
                    infoCard.frame(maxWidth: 520)
                    canvasSection
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    private func handwritingInfoCard(_ q: QuizQuestion) -> some View {
        VStack(spacing: isCompact ? 8 : 14) {
            Text("請直接手寫出注音（考試不提示）")
                .font(.system(size: isCompact ? 14 : 18, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.mutedText)

            HStack(spacing: isCompact ? 10 : 14) {
                Text(q.entry.emoji)
                    .font(.system(size: isCompact ? 42 : 60))
                VStack(alignment: .leading, spacing: 2) {
                    Text(q.entry.word)
                        .font(.system(size: isCompact ? 26 : 36, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.ink)
                    Text("共 \(q.entry.strokeCount) 筆 · 已畫 \(completedStrokes.count) 筆")
                        .font(.system(size: isCompact ? 13 : 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(AppTheme.mutedText)
                }
                if isCompact {
                    Spacer()
                    Button {
                        speech.speakQuizPrompt(word: q.entry.word, symbol: q.entry.symbol, isHandwriting: true)
                    } label: {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(AppTheme.navy))
                    }
                }
            }

            if !isCompact {
                Button {
                    speech.speakQuizPrompt(word: q.entry.word, symbol: q.entry.symbol, isHandwriting: true)
                } label: {
                    Label("再聽一次讀音", systemImage: "speaker.wave.2.fill")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 11)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(AppTheme.navy))
                }
            }

            // Fixed-height score reveal slot (no layout shift!)
            VStack(spacing: 2) {
                if questionAnswered, let score = currentQuestionScore {
                    Text("得分：\(score) 分（標準注音：\(q.entry.symbol)）")
                        .font(.system(size: isCompact ? 16 : 19, weight: .black, design: .rounded))
                        .foregroundStyle(lastWasCorrect ? AppTheme.successGreen : AppTheme.hintOrange)
                    Text(lastWasCorrect ? "寫得不錯，這題過關！" : "再多練習筆順會更漂亮喔！")
                        .font(.system(size: isCompact ? 12 : 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(AppTheme.mutedText)
                } else {
                    Text("寫完會自動直接給分數")
                        .font(.system(size: isCompact ? 13 : 15, weight: .medium, design: .rounded))
                        .foregroundStyle(AppTheme.mutedText)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: isCompact ? 48 : 62)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(questionAnswered ? (lastWasCorrect ? AppTheme.successGreenLight : AppTheme.hintOrangeLight) : AppTheme.paperBackground)
            )
        }
        .padding(isCompact ? 14 : 22)
        .handbookCard()
    }

    // MARK: - 3. 看字唸音 (Speaking Quiz with `zh-TW` Speech Recognition)

    private func speakingQuestionView(_ q: QuizQuestion) -> some View {
        GeometryReader { proxy in
            let isLandscape = proxy.size.width > proxy.size.height

            let practiceCard = VStack(spacing: 16) {
                Text("看注音，大聲唸出正確的發音！")
                    .font(.system(size: isLandscape ? 22 : 20, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.ink)

                Text(q.entry.symbol)
                    .font(.system(size: isLandscape ? 140 : (isCompact ? 96 : 112), weight: .bold))
                    .foregroundStyle(questionAnswered ? (lastWasCorrect ? AppTheme.successGreen : AppTheme.hintOrange) : AppTheme.navy)
                    .frame(width: isLandscape ? 210 : (isCompact ? 156 : 180), height: isLandscape ? 196 : (isCompact ? 140 : 164))
                    .background(RoundedRectangle(cornerRadius: 30, style: .continuous).fill(Color.white))
                    .overlay(
                        RoundedRectangle(cornerRadius: 30, style: .continuous)
                            .stroke(recognizer.isListening ? AppTheme.hintOrange : AppTheme.gridCrosshair, lineWidth: recognizer.isListening ? 4 : 2)
                    )
                    .shadow(color: Color.black.opacity(0.05), radius: 12, x: 0, y: 4)

                // Live status & transcript slot (fixed height)
                VStack(spacing: 6) {
                    if questionAnswered, let score = currentQuestionScore {
                        Text("\(score) 分！\(feedbackMessage ?? "")")
                            .font(.system(size: 18, weight: .black, design: .rounded))
                            .foregroundStyle(lastWasCorrect ? AppTheme.successGreen : AppTheme.hintOrange)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.8)
                        Text("標準注音：\(q.entry.symbol)")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(AppTheme.mutedText)
                    } else if recognizer.isListening {
                        Text(recognizer.transcript.isEmpty ? "正在聽你唸⋯⋯" : "聽到：「\(recognizer.transcript)」")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.hintOrange)
                        HStack(spacing: 8) {
                            HStack(spacing: 3) {
                                ForEach(0..<10, id: \.self) { idx in
                                    let active = recognizer.audioLevel >= Float(idx + 1) / 10.0
                                    Capsule()
                                        .fill(active ? AppTheme.hintOrange : AppTheme.hintOrange.opacity(0.2))
                                        .frame(width: 5, height: active ? 14 : 6)
                                }
                            }
                            .frame(height: 16)
                            Text("講完安靜 1 秒自動停止")
                                .font(.system(size: 14, design: .rounded))
                                .foregroundStyle(AppTheme.mutedText)
                        }
                    } else {
                        Text(recognizer.statusMessage ?? "準備好後，按下面的麥克風大聲唸出來！")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(recognizer.permissionDenied ? AppTheme.hintOrange : AppTheme.mutedText)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity)
                .frame(height: 82)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(questionAnswered ? (lastWasCorrect ? AppTheme.successGreenLight : AppTheme.hintOrangeLight) : AppTheme.paperBackground)
                )

                HStack(spacing: 10) {
                    if !questionAnswered {
                        Button {
                            if recognizer.isListening {
                                recognizer.stopListening(triggerCallback: true)
                            } else {
                                speech.stop()
                                recognizer.startListening(
                                    maxDuration: 4.5,
                                    contextualStrings: PronunciationMatcher.allContextualStrings
                                ) { candidates in
                                    gradeSpeaking(candidates: candidates, target: q.entry)
                                }
                            }
                        } label: {
                            Label(recognizer.isListening ? "停止並評分" : "開始唸注音", systemImage: recognizer.isListening ? "stop.circle.fill" : "mic.fill")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 28)
                                .padding(.vertical, 14)
                                .background(Capsule().fill(recognizer.isListening ? AppTheme.hintOrange : AppTheme.navy))
                        }
                    } else {
                        Button {
                            speech.stop()
                            recognizer.playLastRecording()
                        } label: {
                            Label(isCompact ? "剛剛唸的" : "聽剛剛唸的", systemImage: "waveform.circle.fill")
                                .font(.system(size: isCompact ? 13 : 16, weight: .bold, design: .rounded))
                                .foregroundStyle(AppTheme.navy)
                                .padding(.horizontal, isCompact ? 10 : 14)
                                .padding(.vertical, isCompact ? 10 : 12)
                                .background(Capsule().fill(AppTheme.navyLight))
                        }
                        .disabled(!recognizer.hasRecording)
                        .opacity(recognizer.hasRecording ? 1 : 0.45)

                        Button {
                            recognizer.stopPlayback()
                            let tip = ArticulationSpec.spec(for: q.entry.symbol).spokenTip
                            speech.speakSymbolWithTip(q.entry.symbol, tip: tip)
                        } label: {
                            Label(isCompact ? "標準發音" : "聽標準發音", systemImage: "speaker.wave.2.fill")
                                .font(.system(size: isCompact ? 13 : 16, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .padding(.horizontal, isCompact ? 10 : 14)
                                .padding(.vertical, isCompact ? 10 : 12)
                                .background(Capsule().fill(AppTheme.navy))
                        }

                        Button {
                            retrySpeaking(target: q.entry)
                        } label: {
                            Label(isCompact ? "再唸一次" : "再唸一次", systemImage: "arrow.counterclockwise")
                                .font(.system(size: isCompact ? 13 : 16, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .padding(.horizontal, isCompact ? 10 : 14)
                                .padding(.vertical, isCompact ? 10 : 12)
                                .background(Capsule().fill(AppTheme.hintOrange))
                        }
                    }
                }
            }
            .padding(isCompact ? 16 : 24)
            .handbookCard()

            let guideCard = Group {
                if questionAnswered {
                    PronunciationGuideView(symbol: q.entry.symbol) {
                        recognizer.stopPlayback()
                        let tip = ArticulationSpec.spec(for: q.entry.symbol).spokenTip
                        speech.speakSymbolWithTip(q.entry.symbol, tip: tip)
                    }
                    .transition(.opacity)
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "mouth")
                            .font(.system(size: 40, weight: .semibold))
                            .foregroundStyle(AppTheme.mutedText.opacity(0.45))
                        Text("唸完後顯示發音動畫教學")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.mutedText)
                        Text("先靠自己試試看怎麼唸喔！")
                            .font(.system(size: 14, design: .rounded))
                            .foregroundStyle(AppTheme.mutedText.opacity(0.8))
                    }
                    .frame(maxWidth: .infinity, minHeight: isCompact ? 180 : 356)
                    .padding(18)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(Color.white.opacity(0.55))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(AppTheme.gridCrosshair, style: StrokeStyle(lineWidth: 1.5, dash: [6, 6]))
                    )
                }
            }
            .animation(.easeInOut(duration: 0.25), value: questionAnswered)

            if isLandscape && !isCompact {
                HStack(alignment: .center, spacing: 20) {
                    practiceCard
                        .frame(maxWidth: 620)
                    guideCard
                        .frame(width: min(390, max(320, proxy.size.width * 0.36)))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: isCompact ? 12 : 16) {
                        practiceCard
                            .frame(maxWidth: 560)
                        guideCard
                            .frame(maxWidth: 560)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 2)
                }
            }
        }
    }

    // MARK: - Summary

    private var summaryView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: isCompact ? 16 : 22) {
                if !isCompact { Spacer(minLength: 0) }

                VStack(spacing: isCompact ? 16 : 20) {
                    Text("測驗完成！")
                        .font(.system(size: isCompact ? 26 : 32, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.navy)

                    HStack(spacing: isCompact ? 28 : 36) {
                        VStack(spacing: 4) {
                            Text("\(correctAnswers) / \(questions.count)")
                                .font(.system(size: isCompact ? 38 : 52, weight: .black, design: .rounded))
                                .foregroundStyle(correctAnswers == questions.count ? AppTheme.successGreen : AppTheme.navy)
                            Text("通過題數")
                                .font(.system(size: isCompact ? 13 : 15, weight: .bold, design: .rounded))
                                .foregroundStyle(AppTheme.mutedText)
                        }

                        VStack(spacing: 4) {
                            Text("\(averageScore) 分")
                                .font(.system(size: isCompact ? 38 : 52, weight: .black, design: .rounded))
                                .foregroundStyle(averageScore >= 75 ? AppTheme.successGreen : AppTheme.hintOrange)
                            Text("平均分數")
                                .font(.system(size: isCompact ? 13 : 15, weight: .bold, design: .rounded))
                                .foregroundStyle(AppTheme.mutedText)
                        }
                    }

                    if !newlyMastered.isEmpty {
                        VStack(spacing: 10) {
                            Text("🎉 新熟練的注音（之後改為低機率偶爾複習）")
                                .font(.system(size: isCompact ? 14 : 17, weight: .bold, design: .rounded))
                                .foregroundStyle(AppTheme.successGreen)
                                .multilineTextAlignment(.center)
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 52), spacing: 10)], spacing: 10) {
                                ForEach(newlyMastered) { entry in
                                    Text(entry.symbol)
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundStyle(AppTheme.successGreen)
                                        .frame(width: 52, height: 52)
                                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(AppTheme.successGreenLight))
                                }
                            }
                        }
                    }

                    if !missedEntries.isEmpty {
                        VStack(spacing: 12) {
                            Text("需要多練習的注音")
                                .font(.system(size: isCompact ? 15 : 17, weight: .bold, design: .rounded))
                                .foregroundStyle(AppTheme.hintOrange)
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 64), spacing: 10)], spacing: 10) {
                                ForEach(missedEntries) { entry in
                                    VStack(spacing: 3) {
                                        Text(entry.symbol)
                                            .font(.system(size: 26, weight: .bold))
                                            .foregroundStyle(AppTheme.hintOrange)
                                        Text(entry.word)
                                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                                            .foregroundStyle(AppTheme.mutedText)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(AppTheme.hintOrangeLight))
                                }
                            }

                            Button {
                                onPracticeMissed(missedEntries)
                            } label: {
                                Label("馬上去練習這些注音", systemImage: "pencil.and.outline")
                                    .font(.system(size: isCompact ? 16 : 18, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 12)
                                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(AppTheme.hintOrange))
                            }
                        }
                    }

                    HStack(spacing: isCompact ? 12 : 16) {
                        Button {
                            phase = .setup
                        } label: {
                            Label("再考一次", systemImage: "arrow.counterclockwise")
                                .font(.system(size: isCompact ? 16 : 18, weight: .bold, design: .rounded))
                                .foregroundStyle(AppTheme.navy)
                                .padding(.horizontal, isCompact ? 18 : 22)
                                .padding(.vertical, isCompact ? 12 : 14)
                                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(AppTheme.navyLight))
                        }

                        Button {
                            onClose()
                        } label: {
                            Label("回首頁", systemImage: "house.fill")
                                .font(.system(size: isCompact ? 16 : 18, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .padding(.horizontal, isCompact ? 18 : 22)
                                .padding(.vertical, isCompact ? 12 : 14)
                                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(AppTheme.navy))
                        }
                    }
                    .padding(.top, 4)
                }
                .padding(isCompact ? 20 : 32)
                .frame(maxWidth: 720)
                .handbookCard()

                if !isCompact { Spacer(minLength: 0) }
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Logic

    private func startQuiz() {
        let round = appState.masteryStore.generateQuizRound(
            count: questionCount,
            includeMastered: includeMastered,
            category: selectedCategory
        )
        guard !round.isEmpty else { return }

        questions = round.enumerated().map { idx, entry in
            let kind: QuestionKind = {
                switch selectedFormat {
                case .listenAndPick: return .listenAndPick
                case .handwrite: return .handwrite
                case .speakSymbol: return .speakSymbol
                case .mixed:
                    switch idx % 3 {
                    case 0: return .listenAndPick
                    case 1: return .handwrite
                    default: return .speakSymbol
                    }
                }
            }()
            return QuizQuestion(
                entry: entry,
                kind: kind,
                choices: appState.masteryStore.makeChoices(for: entry, count: 4)
            )
        }

        currentIndex = 0
        correctAnswers = 0
        questionScores = []
        missedEntries = []
        newlyMastered = []
        resetQuestionState()
        phase = .active
        speakCurrentQuestionPrompt()
    }

    private func gradeHandwriting(target: BopomofoEntry) {
        guard !questionAnswered else { return }
        // Divide sum of stroke accuracy scores by EXPECTED stroke count so missing strokes lower the score
        let expected = max(1, target.strokeCount)
        let earned = writeStrokeScores.prefix(expected).reduce(0.0, +)
        let score = Int(max(0.0, min(100.0, (earned / Double(expected) * 100.0).rounded())))
        let passed = score >= 75
        feedbackMessage = passed ? "得分 \(score) 分！" : "得分 \(score) 分"
        feedbackIsError = !passed
        recordOutcome(entry: target, isCorrect: passed, score: score)
    }

    private func gradeSpeaking(candidates: [String], target: BopomofoEntry) {
        guard !questionAnswered else { return }
        let match = PronunciationMatcher.evaluateCandidates(candidates: candidates, target: target)
        feedbackMessage = match.feedback
        feedbackIsError = !match.isCorrect
        recordOutcome(entry: target, isCorrect: match.isCorrect, score: match.score)
    }

    private func recordOutcome(entry: BopomofoEntry, isCorrect: Bool, score: Int) {
        questionAnswered = true
        lastWasCorrect = isCorrect
        currentQuestionScore = score
        questionScores.append(score)

        let outcome = appState.masteryStore.recordResult(symbol: entry.symbol, isCorrect: isCorrect)
        appState.refresh()

        if isCorrect {
            correctAnswers += 1
            speech.speak(score >= 90 ? "太棒了！\(score) 分！" : "過關囉！\(score) 分！", rate: 0.43)
            if outcome.becameMastered && !newlyMastered.contains(where: { $0.symbol == entry.symbol }) {
                newlyMastered.append(entry)
            }
        } else {
            if !missedEntries.contains(where: { $0.symbol == entry.symbol }) {
                missedEntries.append(entry)
            }
            speech.speakScoreWithSymbol(score: score, symbol: entry.symbol)
        }
    }

    private func advanceQuestion() {
        recognizer.stopListening(triggerCallback: false)
        if currentIndex + 1 < questions.count {
            currentIndex += 1
            resetQuestionState()
            speakCurrentQuestionPrompt()
        } else {
            phase = .summary
        }
    }

    private func retrySpeaking(target: BopomofoEntry) {
        speech.stop()
        recognizer.stopPlayback()
        // Allow re-attempting the current speaking question without losing progress on prior questions
        if questionAnswered {
            if lastWasCorrect && correctAnswers > 0 {
                correctAnswers -= 1
            } else if !lastWasCorrect {
                missedEntries.removeAll { $0.symbol == target.symbol }
            }
            if !questionScores.isEmpty {
                questionScores.removeLast()
            }
            questionAnswered = false
            lastWasCorrect = false
            currentQuestionScore = nil
            feedbackMessage = nil
            feedbackIsError = false
        }
        recognizer.startListening(
            maxDuration: 4.5,
            contextualStrings: PronunciationMatcher.allContextualStrings
        ) { candidates in
            gradeSpeaking(candidates: candidates, target: target)
        }
    }

    private func resetQuestionState() {
        recognizer.stopListening(triggerCallback: false)
        recognizer.clearRecording()
        recognizer.statusMessage = nil
        selectedChoiceSymbol = nil
        questionAnswered = false
        lastWasCorrect = false
        currentQuestionScore = nil
        completedStrokes = []
        currentStrokeIndex = 0
        writeStrokeScores = []
        feedbackMessage = nil
        feedbackIsError = false
    }

    private func speakCurrentQuestionPrompt() {
        guard let q = currentQuestion else { return }
        // Do NOT spoil the answer on speaking questions!
        guard q.kind != .speakSymbol else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            self.speech.speakQuizPrompt(
                word: q.entry.word,
                symbol: q.entry.symbol,
                isHandwriting: q.kind == .handwrite
            )
        }
    }
}
