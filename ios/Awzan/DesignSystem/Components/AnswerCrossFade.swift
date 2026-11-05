// The 120ms cross-fade between an answer's states, dropped under reduced motion.

import SwiftUI

public extension View {
    /// Cross-fades the view when its answer state changes: picked, then graded.
    /// Reduced motion drops the transition and puts nothing in its place. Nil, for
    /// a view that is not an answer, changes without a fade.
    ///
    ///     .answerCrossFade(state)
    ///
    /// Used by: AnswerOptionButton, and Chip in its answer role.
    func answerCrossFade(_ state: AnswerState?) -> some View {
        modifier(AnswerCrossFade(state: state))
    }
}

/// Animates a change of `state` over 120ms, unless reduced motion is on.
///
/// CHOICE: options and answer chips fade; a choosing chip and the typed field change
/// at once, as the design gives them no transition.
///
/// Used by: `.answerCrossFade(_:)`, and AnswerCrossFadeTests.
struct AnswerCrossFade: ViewModifier {
    let state: AnswerState?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.animation(Self.animation(for: state, reduceMotion: reduceMotion), value: state)
    }

    /// The fade: 120ms easing out for an answer, none for a view that is not one,
    /// and none under reduced motion.
    ///
    /// Used by: the body; AnswerCrossFadeTests.
    nonisolated static func animation(for state: AnswerState?, reduceMotion: Bool) -> Animation? {
        guard state != nil, !reduceMotion else { return nil }
        return .easeOut(duration: 0.12)
    }
}
