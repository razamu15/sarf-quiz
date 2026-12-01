// A finger dragging the answer sheet, as a UIKit pan that works beside the details' own scroll.

import SwiftUI
import UIKit

/// The answer sheet's drag: a UIKit pan on the whole sheet that runs together with the
/// details' scroll, and an AnswerSheetDragTracker that decides, touch by touch, which of
/// the two the finger moves. It reports the sheet's offset as the finger moves and what
/// the release does.
///
/// CHOICE: a UIKit pan, which can run beside the details' scroll and decide between
/// them; a SwiftUI drag on the sheet is cancelled once the scroll view's own pan starts.
///
/// CHOICE: the pan beats the sheet's buttons once the finger has moved, as UIKit's pan
/// does, so a drag that starts on Continue moves the sheet; a tap still reaches them.
///
/// Used by: AnswerSheet, on its whole panel.
struct AnswerSheetPan: UIGestureRecognizerRepresentable {
    /// Whether the sheet rests tall.
    let restsTall: Bool
    /// How far apart the sheet's two heights are; nil when it has no other height to go
    /// to, or they aren't measured yet, and then the pan never starts.
    let travel: CGFloat?
    let detailsScroll: AnswerSheetDetailsScroll
    /// The sheet's offset from where it rests, down positive, as the finger moves it.
    let moved: (CGFloat) -> Void
    /// What letting go, or a cancelled drag, does.
    let ended: (AnswerSheetDragTracker.Release) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator {
        Coordinator()
    }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.delegate = context.coordinator
        pan.maximumNumberOfTouches = 1
        return pan
    }

    func updateUIGestureRecognizer(_ pan: UIPanGestureRecognizer, context: Context) {
        context.coordinator.canStart = travel.map { $0 > 0 } ?? false
        context.coordinator.detailsScroll = detailsScroll
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        let coordinator = context.coordinator
        let translation = pan.translation(in: nil).y
        switch pan.state {
        case .began:
            guard let travel, travel > 0 else { return }
            // Where the finger first came down, in the window.
            let location = pan.location(in: nil)
            let start = CGPoint(x: location.x - pan.translation(in: nil).x, y: location.y - translation)
            // A short sheet's details are out of sight, so a finger there is on the sheet.
            let scrolled = restsTall ? detailsScroll.scrolledBy(atWindowPoint: start) : nil
            let tracker = AnswerSheetDragTracker(restsTall: restsTall, travel: travel, translation: translation,
                                                 detailsScrolledBy: scrolled)
            coordinator.tracker = tracker
            coordinator.start = start
            if scrolled != nil, case .sheet = tracker.mover { detailsScroll.stopAtTop() }
            moved(tracker.sheetOffset(translation: translation))
        case .changed:
            guard var tracker = coordinator.tracker, let start = coordinator.start else { return }
            let scrolled = restsTall ? detailsScroll.scrolledBy(atWindowPoint: start) : nil
            if tracker.move(translation: translation, detailsScrolledBy: scrolled) { detailsScroll.stopAtTop() }
            coordinator.tracker = tracker
            moved(tracker.sheetOffset(translation: translation))
        case .ended:
            guard let tracker = coordinator.tracker else { return }
            coordinator.tracker = nil
            ended(tracker.release(translation: translation, velocity: pan.velocity(in: nil).y))
        case .cancelled, .failed:
            guard let tracker = coordinator.tracker else { return }
            coordinator.tracker = nil
            ended(tracker.cancel())
        default:
            break
        }
    }

    /// The pan's delegate, and the drag it is following.
    ///
    /// Used by: AnswerSheetPan.
    @MainActor
    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        /// Whether the sheet has another height to go to, so a pan may start.
        var canStart = false
        var detailsScroll: AnswerSheetDetailsScroll?
        /// The drag under way; nil between drags.
        var tracker: AnswerSheetDragTracker?
        /// Where the drag under way first came down, in the window.
        var start: CGPoint?

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            canStart
        }

        // The pan runs beside the details' scroll and decides between them; any other
        // gesture keeps the usual rule that one wins.
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            detailsScroll?.isScrollGesture(other) ?? false
        }
    }
}
