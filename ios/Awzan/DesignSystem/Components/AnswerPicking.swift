// Whether a set of answers takes one pick or several, and so whether each answer shows a tick box.

import SwiftUI

/// How many answers a student may pick from one set. The screen says which, from
/// the question; it is never worked out from how many answers are right, so the
/// look can't give away that a word has two answers.
///
///     one    Tense                  a tap picks, no box
///     many   Who the doer can be    ☐ he هُوَ   ☑ she هِيَ   and Check
///
/// Used by: Chip's answer role, AnswerOptionButton and ParseRow, which draw the tick
/// box and tell VoiceOver from it; AnswerPickingTests.
public enum AnswerPicking: CaseIterable, Sendable {
    /// One answer: a tap answers, or replaces the pick in a parse row.
    case one
    /// Several answers: each has a tick box from the first draw, and Check submits.
    case many

    /// Whether an answer in this state shows a tick box: on a `many` set, until it
    /// is graded.
    ///
    /// Used by: ChipRole and AnswerOptionButton.
    public func showsTickBox(in state: AnswerState) -> Bool {
        switch self {
        case .one: false
        case .many: !state.isGraded
        }
    }

    /// What VoiceOver says an answer is: a toggle on a `many` set, a button on a
    /// `one` set, and selected while picked. A graded answer takes no taps and is
    /// neither.
    ///
    /// Used by: ChipRole and AnswerOptionButton.
    public func accessibilityTraits(in state: AnswerState) -> AccessibilityTraits {
        guard !state.isGraded else { return [] }
        let control: AccessibilityTraits = switch self {
        case .one: .isButton
        case .many: .isToggle
        }
        return state == .picked ? control.union(.isSelected) : control
    }
}
