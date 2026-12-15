// A finger dragging a bottom panel: the gesture, where on the panel it can start, and where a release settles the panel.

import SwiftUI

/// A drag on a SheetSurface with nothing in it that scrolls: the gesture that follows
/// the finger up and down, from anywhere on the panel; and, for any dragged panel, where
/// a release settles it and how. The panel's owner keeps the finger's travel, draws the
/// panel where it puts it, and says what a release does.
///
///     the table peek     follows the finger down, and closes once let go past halfway
///     the answer sheet   settles as this says, after its own AnswerSheetPan
///
/// CHOICE: a release settles at the stop nearer to where it would carry the panel, as
/// far as a scroll view coasts at the finger's speed, rather than at a fixed distance
/// or speed to beat.
///
/// Used by: FullTablePeek, which makes one; SheetSurface, which attaches its gesture;
/// AnswerSheet and AnswerSheetDragTracker, for how a release settles; SheetDragTests.
public struct SheetDrag {
    let gesture: AnyGesture<Void>

    /// - Parameters:
    ///   - translation: the owner's gesture state. It follows the finger's travel, down
    ///     positive, and goes back to 0 when the finger lifts.
    ///   - ended: what a release does, given the travel and the finger's speed, down
    ///     positive, in points and points a second.
    @MainActor
    public init(
        translation: GestureState<CGFloat>,
        ended: @escaping (_ translation: CGFloat, _ velocity: CGFloat) -> Void
    ) {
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
    /// Used by: AnswerSheetDragTracker, between short and tall; FullTablePeek, to close
    /// it; and SheetDragTests.
    static func settlesAtOtherStop(translation: CGFloat, velocity: CGFloat, otherStop: CGFloat) -> Bool {
        // Two stops at one place leave nowhere to go.
        guard otherStop != 0 else { return false }
        let carried = translation + velocity * carryPerSpeed
        return carried / otherStop > 0.5
    }

    /// The spring the answer sheet settles with between its heights: 0.3s, a tenth of bounce.
    ///
    /// Used by: settleMotion(reduceMotion:), settleSpring(travel:); SheetDragTests.
    static let settleSpring = Spring(duration: 0.3, bounce: 0.1)

    /// How far the answer sheet typically moves between short and tall, in points: the
    /// distance at which `settleSpring` is as long as it is.
    ///
    /// Used by: settleSpring(travel:); SheetDragTests.
    static let referenceTravel: CGFloat = 300

    /// The longest a panel's spring runs, however far it goes.
    ///
    /// Used by: settleSpring(travel:); SheetDragTests.
    static let longestSettleDuration: TimeInterval = 0.55

    /// The sheet's spring stretched for a panel that goes farther, so it keeps the same
    /// feel at a longer way: the duration grows with the square root of the distance over
    /// `referenceTravel`, and never runs shorter than the sheet's, nor longer than
    /// `longestSettleDuration`.
    ///
    ///     travel 300 (the sheet)   0.30s
    ///     travel 760 (the table)   0.48s
    ///
    /// Used by: settleMotion(reduceMotion:velocity:travel:); SheetDragTests.
    static func settleSpring(travel: CGFloat) -> Spring {
        let ratio = max(1, Double(travel / referenceTravel))
        let duration = min(longestSettleDuration, settleSpring.duration * ratio.squareRoot())
        return Spring(duration: duration, bounce: settleSpring.bounce)
    }

    /// How a released panel settles, and how a tap on a pull bar moves it: a spring, or
    /// at once under Reduce Motion.
    ///
    /// Used by: AnswerSheet; SheetDragTests.
    static func settleMotion(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .spring(duration: settleSpring.duration, bounce: settleSpring.bounce)
    }

    /// The spring for a panel that goes `travel` points, starting at the speed the finger
    /// let go at so a flick carries on without slowing at the release; at once under
    /// Reduce Motion. `velocity` is a fraction of the way to go, a second: 800pt to go,
    /// let go at 1600pt a second, is 2. A nil `travel`, not yet measured, is the sheet's
    /// own spring.
    ///
    /// Used by: FullTablePeek, for how it rises, goes back down and springs back up;
    /// SheetDragTests.
    static func settleMotion(reduceMotion: Bool, velocity: Double, travel: CGFloat?) -> Animation? {
        guard !reduceMotion else { return nil }
        let spring = travel.map { settleSpring(travel: $0) } ?? settleSpring
        return .interpolatingSpring(spring, initialVelocity: velocity)
    }
}
