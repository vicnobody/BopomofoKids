import SwiftUI
import UIKit

/// Transparent UIKit overlay that distinguishes Apple Pencil (`.pencil`) from finger/palm
/// (`.direct` / `.indirect`) touches — something SwiftUI's `DragGesture` cannot do.
///
/// Features:
/// - Automatically reports when an Apple Pencil touches the canvas so the app can
///   immediately lock out finger/palm touches (`pencilOnlyMode = true`).
/// - Cancels any in-progress finger/palm stroke if the Apple Pencil lands while a palm
///   is resting on the screen.
/// - Uses `coalescedTouches(for:)` for smooth 120Hz Apple Pencil input on iPad Pro.
struct PencilTouchCaptureView: UIViewRepresentable {
    var pencilOnly: Bool
    var onPencilDetected: () -> Void
    var onStrokeBegan: (CGPoint) -> Void
    var onStrokeMoved: ([CGPoint]) -> Void
    var onStrokeEnded: () -> Void
    var onStrokeCancelled: () -> Void

    func makeUIView(context: Context) -> TouchCanvasUIView {
        let view = TouchCanvasUIView()
        view.backgroundColor = .clear
        view.isMultipleTouchEnabled = true
        view.isExclusiveTouch = true
        updateHandlers(on: view)
        return view
    }

    func updateUIView(_ uiView: TouchCanvasUIView, context: Context) {
        uiView.pencilOnly = pencilOnly
        updateHandlers(on: uiView)
    }

    private func updateHandlers(on view: TouchCanvasUIView) {
        view.onPencilDetected = onPencilDetected
        view.onStrokeBegan = onStrokeBegan
        view.onStrokeMoved = onStrokeMoved
        view.onStrokeEnded = onStrokeEnded
        view.onStrokeCancelled = onStrokeCancelled
    }

    final class TouchCanvasUIView: UIView {
        var pencilOnly: Bool = false
        var onPencilDetected: (() -> Void)?
        var onStrokeBegan: ((CGPoint) -> Void)?
        var onStrokeMoved: (([CGPoint]) -> Void)?
        var onStrokeEnded: (() -> Void)?
        var onStrokeCancelled: (() -> Void)?

        private weak var activeTouch: UITouch?

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
            // Prioritize Apple Pencil if present — synchronously lock out fingers/palms right away
            if let pencilTouch = touches.first(where: { $0.type == .pencil }) {
                self.pencilOnly = true
                onPencilDetected?()
                // If a palm/finger started right before the Pencil landed, discard it cleanly
                if let current = activeTouch, current.type != .pencil {
                    activeTouch = nil
                    onStrokeCancelled?()
                }
                if activeTouch == nil {
                    activeTouch = pencilTouch
                    onStrokeBegan?(pencilTouch.location(in: self))
                }
                return
            }

            // Ignore finger/palm touches whenever pencil-only mode is active
            guard !pencilOnly else { return }

            if activeTouch == nil, let fingerTouch = touches.first(where: { $0.type == .direct }) {
                activeTouch = fingerTouch
                onStrokeBegan?(fingerTouch.location(in: self))
            }
        }

        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
            guard let active = activeTouch, touches.contains(active) else { return }
            if pencilOnly && active.type != .pencil {
                activeTouch = nil
                onStrokeCancelled?()
                return
            }
            let coalesced = event?.coalescedTouches(for: active) ?? [active]
            let pts = coalesced.map { $0.location(in: self) }
            onStrokeMoved?(pts)
        }

        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
            guard let active = activeTouch, touches.contains(active) else { return }
            let lastPts = (event?.coalescedTouches(for: active) ?? [active]).map { $0.location(in: self) }
            onStrokeMoved?(lastPts)
            activeTouch = nil
            onStrokeEnded?()
        }

        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
            guard let active = activeTouch, touches.contains(active) else { return }
            activeTouch = nil
            onStrokeCancelled?()
        }
    }
}
