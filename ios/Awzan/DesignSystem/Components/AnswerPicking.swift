// Whether a set of answers takes one pick or several, and so whether each answer shows a tick box.

import SwiftUI

/// How many answers a student may pick from one set. The screen says which, from
/// the question; it is never worked out from how many answers are right, so the
/// look can't give away that a word has two answers.
///
/// CHOICE: the design system has its own one-or-many, and the screen maps SarfQuiz's
/// SelectionRule onto it, because a component takes no SarfQuiz type.
///
///     one    Tense                  a tap picks, no box
///     many   Pronoun    ☐ he هُوَ   ☑ she هِيَ   and Check
///
/// Used by: Chip's answer role and AnswerOptionButton, which draw the tick box and
/// tell VoiceOver from it; QuizModel.AnswerArea.choice and ShownParseRow,
/// which map a question's SelectionRule onto it; AnswerPickingTests.
public enum AnswerPicking: CaseIterable, Sendable {
    /// One answer: a tap answers, or replaces the pick in a parse row.
    case one
    /// Several answers: each has a tick box from the first draw, and Check submits.
    case many

    /// Whether an option in this state shows a tick box: on a `many` set, until it
    /// is graded. A chip keeps its box after Check (ChipRole.showsTickBox).
    ///
    /// Used by: AnswerOptionButton; AnswerPickingTests.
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
    /// CHOICE: a `many` answer is a toggle, as a checklist's box is, not the button
    /// that says whether it is selected, as Tables' chips are.
    ///
    /// Used by: ChipRole and AnswerOptionButton; AnswerPickingTests.
    public func accessibilityTraits(in state: AnswerState) -> AccessibilityTraits {
        guard !state.isGraded else { return [] }
        let control: AccessibilityTraits = switch self {
        case .one: .isButton
        case .many: .isToggle
        }
        return state == .picked ? control.union(.isSelected) : control
    }
}
