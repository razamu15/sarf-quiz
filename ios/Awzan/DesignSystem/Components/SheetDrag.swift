// A finger dragging a bottom panel: the gesture, where on the panel it can start, and where a release settles the panel.

import SwiftUI

/// A drag on a SheetSurface: the gesture that follows the finger up and down, and how
/// much of the panel it can start from. The panel's owner keeps the finger's travel,
/// draws the panel where it puts it, and says what a release does.
///
///     the answer sheet   follows the finger between short and tall, settles at the nearer
///     the table peek     follows the finger down, and closes once let go past halfway
///
/// CHOICE: a release settles at the stop nearer to where it would carry the panel, as
/// far as a scroll view coasts at the finger's speed, rather than at a fixed distance
/// or speed to beat.
///
/// Used by: AnswerSheet and FullTablePeek, which make one; SheetSurface, which attaches
/// its gesture; SheetDragTests.
public struct SheetDrag {
    /// Where on the panel a drag can start.
    ///
    /// Used by: SheetSurface, which attaches the gesture there; AnswerSheet, which picks it.
    public enum Reach {
        /// Anywhere on it. A tap still reaches the buttons in it.
        case wholePanel
        /// Only the bar's strip, so a scroll view in the panel keeps its own drags.
        case barAlone
    }

    let reach: Reach
    let gesture: AnyGesture<Void>

    /// - Parameters:
    ///   - reach: where on the panel the drag can start.
    ///   - translation: the owner's gesture state. It follows the finger's travel, down
    ///     positive, and goes back to 0 when the finger lifts.
    ///   - ended: what a release does, given the travel and the finger's speed, down
    ///     positive, in points and points a second.
    @MainActor
    public init(
        reach: Reach,
        translation: GestureState<CGFloat>,
        ended: @escaping (_ translation: CGFloat, _ velocity: CGFloat) -> Void
    ) {
        self.reach = reach
        gesture = AnyGesture(
            // In the screen's space, since the panel moves under the finger.
            DragGesture(minimumDistance: Self.minimumDistance, coordinateSpace: .global)
                .updating(translation) { drag, translation, _ in translation = drag.translation.height }
                .onEnded { drag in ended(drag.translation.height, drag.velocity.height) }
                .map { _ in }
        )
    }

    /// How far a finger must move on the panel before it is a drag and not a tap.
    static let minimumDistance: CGFloat = 10

    /// How far past the finger a release carries the panel, for each point a second of
    /// speed: as far as a scroll view's normal deceleration (0.998 a millisecond) would,
    /// about half a second's travel.
    static let carryPerSpeed: CGFloat = 0.998 / (1 - 0.998) / 1000

    /// Whether a released panel settles at its other stop rather than back where it
    /// started: once the release would carry it past halfway there.
    ///
    ///     other stop 240 up (−240), dragged 60 up, let go still               →  false
    ///     other stop 240 up (−240), dragged 60 up, let go at 400 a second up  →  true
    ///     other stop 400 down, dragged 250 down, let go still                 →  true
    ///
    /// Used by: AnswerSheet, between short and tall; FullTablePeek, to close it; and
    /// SheetDragTests.
    static func settlesAtOtherStop(translation: CGFloat, velocity: CGFloat, otherStop: CGFloat) -> Bool {
        // Two stops at one place leave nowhere to go.
        guard otherStop != 0 else { return false }
        let carried = translation + velocity * carryPerSpeed
        return carried / otherStop > 0.5
    }

    /// How a released panel settles, and how a tap on a handle moves it: a spring, or
    /// at once under Reduce Motion.
    ///
    /// Used by: AnswerSheet and FullTablePeek; SheetDragTests.
    static func settleMotion(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .spring(duration: 0.3, bounce: 0.1)
    }
}
