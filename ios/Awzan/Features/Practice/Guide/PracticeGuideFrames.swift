// Where each part the Practice tour can light is drawn now, in screen space.

import Observation
import SwiftUI

// CHOICE: frames in screen space, not SwiftUI anchors: the Practice page is hosted by
// the tab pager, and an anchor does not cross from it to the tour's layer over the tabs.
/// Where each tour target sits on screen now. The Practice screen reports them as it
/// lays out; the tour's layer, drawn over the tab pager, cuts its hole there.
/// A target off screen has no frame.
///
///     frames[.card(.verbs)]   the Which verbs card, as drawn now
///
/// Used by: RootView (holds one), the Practice screen and its floating row (report),
/// PracticeGuideLayer (reads).
@MainActor @Observable
final class PracticeGuideFrames {
    private(set) var frames: [PracticeGuideTarget: CGRect] = [:]
    /// Where the Practice page ends on screen, which is where the tab bar starts. The
    /// tour covers the page down to here and leaves the tab bar alone.
    private(set) var pageBottom: CGFloat?

    /// Used by: the Practice screen.
    func placePageBottom(at y: CGFloat) {
        pageBottom = y
    }

    /// Used by: practiceGuideFrame(_:in:), PracticeStartRowSection.
    func place(_ target: PracticeGuideTarget, at frame: CGRect) {
        frames[target] = frame
    }

    /// Used by: practiceGuideFrame(_:in:), PracticeStartRowSection.
    func forget(_ target: PracticeGuideTarget) {
        frames[target] = nil
    }
}

extension View {
    /// Reports this view's frame on screen as a tour target, and forgets it when the
    /// view goes.
    ///
    ///     DisclosureCard(…).practiceGuideFrame(.card(.verbs), in: guideFrames)
    ///
    /// Used by: the Practice screen's cards, and PracticeStartRowSection's ? and length and Start.
    func practiceGuideFrame(_ target: PracticeGuideTarget, in frames: PracticeGuideFrames) -> some View {
        onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frames.place(target, at: $0) }
            .onDisappear { frames.forget(target) }
    }
}
