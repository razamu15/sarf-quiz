// The UIKit scroll view under the answer sheet's details, which a drag on the sheet reads and stops.

import UIKit

/// The scroll view that holds the answer sheet's details, as UIKit has it, so a drag on
/// the sheet can tell whether the finger is on the details, how far they are scrolled,
/// and stop them at their top when the sheet takes the drag. A probe in the details finds
/// it once they are on screen.
///
/// CHOICE: the drag reads the scroll view itself rather than a scroll position SwiftUI
/// reports, because it must know where the details stand at the very touch it decides on,
/// and stop their scroll within that touch.
///
/// Used by: AnswerSheet, which makes one and hands it to AnswerSheetDetailsScrollProbe
/// and AnswerSheetPan.
@MainActor
final class AnswerSheetDetailsScroll {
    /// The probe's view, inside the scroll view's content. Nil until the details are on
    /// screen.
    weak var probe: UIView?

    /// The scroll view round the probe; nil when it has none.
    var scrollView: UIScrollView? {
        var view = probe?.superview
        while let current = view, !(current is UIScrollView) { view = current.superview }
        return view as? UIScrollView
    }

    /// How far the details are scrolled from their top, when a finger put down at `point`,
    /// in the window, is on them and they have more than their room to scroll through;
    /// nil otherwise.
    ///
    /// Used by: AnswerSheetPan, as a drag starts and as it moves.
    func scrolledBy(atWindowPoint point: CGPoint) -> CGFloat? {
        guard let scrollView, scrollView.window != nil else { return nil }
        let visible = scrollView.convert(scrollView.bounds, to: nil)
        let inset = scrollView.adjustedContentInset
        // Half a point allows for rounding.
        let scrolls = scrollView.contentSize.height > scrollView.bounds.height - inset.top - inset.bottom + 0.5
        guard visible.contains(point), scrolls else { return nil }
        return scrollView.contentOffset.y + inset.top
    }

    /// Ends the details' own drag, if one is under way, and puts them back at their top.
    ///
    /// Used by: AnswerSheetPan, when the sheet takes a drag that started on the details.
    func stopAtTop() {
        guard let scrollView else { return }
        // Switching a recognizer off and on cancels the gesture it is following.
        scrollView.panGestureRecognizer.isEnabled = false
        scrollView.panGestureRecognizer.isEnabled = true
        scrollView.setContentOffset(CGPoint(x: scrollView.contentOffset.x, y: -scrollView.adjustedContentInset.top),
                                    animated: false)
    }

    /// Whether a recognizer is the details' own scroll gesture.
    ///
    /// Used by: AnswerSheetPan, which lets the two run together and decides between them.
    func isScrollGesture(_ recognizer: UIGestureRecognizer) -> Bool {
        guard let scrollView else { return false }
        return recognizer === scrollView.panGestureRecognizer
    }
}
