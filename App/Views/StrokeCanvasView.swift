import SwiftUI
import BopomofoCore

/// Interactive crosshair (田字格) handwriting canvas designed for Apple Pencil and finger input
/// on iPad Pro. Validates each stroke against `StrokeValidator` and highlights the expected
/// stroke with an orange guide whenever the learner makes a mistake.
struct StrokeCanvasView: View {
    let entry: BopomofoEntry
    @Binding var completedStrokes: [[CGPoint]]
    @Binding var currentStrokeIndex: Int
    @Binding var feedbackMessage: String?
    @Binding var feedbackIsError: Bool
    var showTraceSymbol: Bool
    var showStrokeGuide: Bool
    var highlightErrorStroke: Bool
    /// When true (Exam Mode), strokes are NEVER rejected or hinted with orange guides;
    /// every stroke stays on the canvas and is graded silently so the quiz gives a direct score.
    var examMode: Bool = false
    var onStrokeEvaluated: ((StrokeValidationResult) -> Void)?
    var onCompletedAllStrokes: (() -> Void)?

    @State private var activePoints: [CGPoint] = []
    @State private var rejectedStroke: [CGPoint] = []
    @State private var pulsePhase: Bool = false
    /// Automatically flips to true on the first Apple Pencil touch on iPad so resting palms/fingers
    /// are completely ignored. Always disabled on iPhone (no Apple Pencil hardware).
    @AppStorage("com.bopomofokids.pencilOnly") private var pencilOnly: Bool = false

    private var effectivePencilOnly: Bool {
        UIDevice.current.userInterfaceIdiom == .pad && pencilOnly
    }

    private let validator = StrokeValidator()

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size

            ZStack {
                // 1. Warm crisp paper background + crosshair grid
                Canvas { context, canvasSize in
                    drawGrid(context: &context, size: canvasSize)
                }

                // 2. Faint reference character (描紅) — uses standard PingFang TC sans-serif so
                // glyph geometry matches our audited normalized stroke coordinates on iPadOS.
                if showTraceSymbol {
                    Text(entry.symbol)
                        .font(.system(size: min(size.width, size.height) * 0.70, weight: .regular))
                        .foregroundStyle(AppTheme.navy.opacity(0.14))
                        .allowsHitTesting(false)
                }

                // 3. Background stroke guide layer (hidden completely in examMode)
                if !examMode {
                    Canvas { context, canvasSize in
                        if showStrokeGuide, (currentStrokeIndex + 1) < entry.strokes.count {
                            // Draw upcoming strokes very faintly so the full stroke structure stays visible
                            for idx in (currentStrokeIndex + 1)..<entry.strokes.count {
                                drawGuideStroke(entry.strokes[idx], context: &context, size: canvasSize, emphasize: false, faintUpcoming: true)
                            }
                        }
                        if (showStrokeGuide || highlightErrorStroke),
                           currentStrokeIndex < entry.strokes.count {
                            let expected = entry.strokes[currentStrokeIndex]
                            drawGuideStroke(expected, context: &context, size: canvasSize, emphasize: highlightErrorStroke, faintUpcoming: false)
                        }
                    }
                    .allowsHitTesting(false)

                    let dotSize: CGFloat = min(size.width, size.height) < 320 ? 22 : 26
                    let pulseMin: CGFloat = dotSize + 6
                    let pulseMax: CGFloat = dotSize + 20
                    // Start dot badge overlay (①, ②, ...) also behind active user ink
                    if (showStrokeGuide || highlightErrorStroke),
                       currentStrokeIndex < entry.strokes.count {
                        let expected = entry.strokes[currentStrokeIndex]
                        let startPt = expected.startPoint.scaled(to: size)
                        ZStack {
                            Circle()
                                .fill(AppTheme.hintOrange.opacity(highlightErrorStroke ? 0.30 : 0.18))
                                .frame(width: pulsePhase ? pulseMax : pulseMin, height: pulsePhase ? pulseMax : pulseMin)
                            Circle()
                                .fill(AppTheme.hintOrange.opacity(0.92))
                                .frame(width: dotSize, height: dotSize)
                            Text("\(expected.id)")
                                .font(.system(size: dotSize * 0.54, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                        }
                        .position(startPt)
                        .allowsHitTesting(false)
                    }
                }

                // 4. Foreground user ink layer (always on top of the orange guide)
                Canvas { context, canvasSize in
                    for stroke in completedStrokes {
                        drawSmoothStroke(stroke, color: AppTheme.navy, lineWidth: max(10, canvasSize.width * 0.032), context: &context)
                    }

                    if !rejectedStroke.isEmpty {
                        drawSmoothStroke(rejectedStroke, color: AppTheme.hintOrange.opacity(0.45), lineWidth: max(8, canvasSize.width * 0.025), context: &context)
                    }

                    if !activePoints.isEmpty {
                        drawSmoothStroke(activePoints, color: AppTheme.ink, lineWidth: max(10, canvasSize.width * 0.032), context: &context)
                    }
                }
                .allowsHitTesting(false)
                // 5. Transparent UIKit touch capture layer (Apple Pencil priority + palm/finger rejection)
                PencilTouchCaptureView(
                    pencilOnly: effectivePencilOnly,
                    onPencilDetected: {
                        if UIDevice.current.userInterfaceIdiom == .pad, !pencilOnly {
                            pencilOnly = true
                        }
                    },
                    onStrokeBegan: { point in
                        guard currentStrokeIndex < entry.strokes.count else { return }
                        rejectedStroke = []
                        activePoints = [point]
                    },
                    onStrokeMoved: { points in
                        guard currentStrokeIndex < entry.strokes.count, !activePoints.isEmpty else { return }
                        activePoints.append(contentsOf: points)
                    },
                    onStrokeEnded: {
                        guard !activePoints.isEmpty else { return }
                        let drawn = activePoints
                        activePoints = []
                        evaluate(drawnPoints: drawn, in: size)
                    },
                    onStrokeCancelled: {
                        activePoints = []
                    }
                )
            }
            .contentShape(Rectangle())
            .onAppear {
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    pulsePhase = true
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(feedbackIsError ? AppTheme.hintOrange : AppTheme.gridBorder, lineWidth: feedbackIsError ? 3 : 2)
        )
        .shadow(color: Color.black.opacity(0.06), radius: 14, x: 0, y: 5)
    }

    private func evaluate(drawnPoints: [CGPoint], in size: CGSize) {
        let normalized = drawnPoints.map { StrokePoint.from($0, in: size) }
        let result = validator.validate(
            userPoints: normalized,
            against: entry,
            strokeIndex: currentStrokeIndex
        )

        onStrokeEvaluated?(result)

        if examMode {
            // Silent exam scoring: keep every stroke on the canvas with zero hints or rejections
            completedStrokes.append(drawnPoints)
            currentStrokeIndex += 1
            feedbackIsError = false
            if currentStrokeIndex >= entry.strokeCount {
                onCompletedAllStrokes?()
            }
            return
        }

        if result.isCorrect {
            completedStrokes.append(drawnPoints)
            currentStrokeIndex += 1
            feedbackIsError = false
            feedbackMessage = currentStrokeIndex >= entry.strokeCount
                ? "太棒了！「\(entry.symbol)」寫完成囉！"
                : "很棒！接著寫第 \(currentStrokeIndex + 1) 筆吧！"
            if currentStrokeIndex >= entry.strokeCount {
                onCompletedAllStrokes?()
            }
        } else {
            rejectedStroke = drawnPoints
            feedbackIsError = true
            feedbackMessage = result.feedbackMessage
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
                if rejectedStroke == drawnPoints {
                    rejectedStroke = []
                }
            }
        }
    }

    // MARK: - Canvas Drawing Helpers

    private func drawGrid(context: inout GraphicsContext, size: CGSize) {
        let w = size.width
        let h = size.height

        // Dashed center vertical & horizontal crosshair (田字格)
        var crossPath = Path()
        crossPath.move(to: CGPoint(x: w / 2, y: 0))
        crossPath.addLine(to: CGPoint(x: w / 2, y: h))
        crossPath.move(to: CGPoint(x: 0, y: h / 2))
        crossPath.addLine(to: CGPoint(x: w, y: h / 2))

        context.stroke(
            crossPath,
            with: .color(AppTheme.gridCrosshair),
            style: StrokeStyle(lineWidth: 1.5, dash: [8, 8])
        )

        // Subtle diagonal lines (米字格 feel)
        var diagPath = Path()
        diagPath.move(to: CGPoint(x: 0, y: 0))
        diagPath.addLine(to: CGPoint(x: w, y: h))
        diagPath.move(to: CGPoint(x: w, y: 0))
        diagPath.addLine(to: CGPoint(x: 0, y: h))

        context.stroke(
            diagPath,
            with: .color(AppTheme.gridCrosshair.opacity(0.45)),
            style: StrokeStyle(lineWidth: 1, dash: [6, 10])
        )
    }

    private func drawGuideStroke(
        _ stroke: StrokeDefinition,
        context: inout GraphicsContext,
        size: CGSize,
        emphasize: Bool,
        faintUpcoming: Bool = false
    ) {
        let pts = stroke.points.map { $0.scaled(to: size) }
        guard pts.count >= 2 else { return }

        var path = Path()
        path.move(to: pts[0])
        if pts.count == 2 {
            path.addLine(to: pts[1])
        } else {
            // Angle-aware smoothing: keep crisp corners (e.g. ㄍ, ㄣ, ㄑ, ㄥ, ㄞ, ㄇ) sharp,
            // while smoothly rounding gentle arcs (e.g. ㄛ, ㄜ, ㄉ, ㄌ, ㄦ).
            for i in 1..<(pts.count - 1) {
                let prev = pts[i - 1]
                let curr = pts[i]
                let next = pts[i + 1]
                let v1 = CGPoint(x: prev.x - curr.x, y: prev.y - curr.y)
                let v2 = CGPoint(x: next.x - curr.x, y: next.y - curr.y)
                let len1 = hypot(v1.x, v1.y)
                let len2 = hypot(v2.x, v2.y)
                let cosAngle = (len1 > 0 && len2 > 0)
                    ? max(-1.0, min(1.0, (v1.x * v2.x + v1.y * v2.y) / (len1 * len2)))
                    : -1.0
                let angleDeg = acos(cosAngle) * 180.0 / .pi

                if angleDeg > 145.0 {
                    let mid = CGPoint(x: (curr.x + next.x) / 2, y: (curr.y + next.y) / 2)
                    path.addQuadCurve(to: mid, control: curr)
                } else {
                    path.addLine(to: curr)
                }
            }
            if let last = pts.last {
                path.addLine(to: last)
            }
        }

        let color = faintUpcoming
            ? AppTheme.hintOrange.opacity(0.16)
            : AppTheme.hintOrange.opacity(emphasize ? 0.90 : 0.48)
        let width = faintUpcoming
            ? max(5, size.width * 0.012)
            : (emphasize ? max(8, size.width * 0.022) : max(6, size.width * 0.016))

        context.stroke(
            path,
            with: .color(color),
            style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round, dash: emphasize ? [] : [12, 10])
        )

        guard !faintUpcoming else { return }

        // Draw small arrowhead near the end of the guide
        let p1 = pts[pts.count - 2]
        let p2 = pts[pts.count - 1]
        let angle = atan2(p2.y - p1.y, p2.x - p1.x)
        let arrowLen = max(14, size.width * 0.045)
        var arrow = Path()
        arrow.move(to: CGPoint(x: p2.x - arrowLen * cos(angle - .pi / 6), y: p2.y - arrowLen * sin(angle - .pi / 6)))
        arrow.addLine(to: p2)
        arrow.addLine(to: CGPoint(x: p2.x - arrowLen * cos(angle + .pi / 6), y: p2.y - arrowLen * sin(angle + .pi / 6)))
        context.stroke(
            arrow,
            with: .color(color),
            style: StrokeStyle(lineWidth: width * 0.75, lineCap: .round, lineJoin: .round)
        )
    }

    private func drawSmoothStroke(
        _ points: [CGPoint],
        color: Color,
        lineWidth: CGFloat,
        context: inout GraphicsContext
    ) {
        guard !points.isEmpty else { return }
        var path = Path()
        if points.count == 1 {
            let p = points[0]
            path.addEllipse(in: CGRect(x: p.x - lineWidth / 2, y: p.y - lineWidth / 2, width: lineWidth, height: lineWidth))
            context.fill(path, with: .color(color))
            return
        }
        path.move(to: points[0])
        for i in 1..<points.count {
            let mid = CGPoint(
                x: (points[i - 1].x + points[i].x) / 2,
                y: (points[i - 1].y + points[i].y) / 2
            )
            path.addQuadCurve(to: mid, control: points[i - 1])
        }
        if let last = points.last {
            path.addLine(to: last)
        }
        context.stroke(
            path,
            with: .color(color),
            style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
        )
    }
}
