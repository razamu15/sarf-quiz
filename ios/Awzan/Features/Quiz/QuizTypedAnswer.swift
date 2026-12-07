// The field a Write the word answer is typed into: what is typed so far, and its verdict once checked.

import SwiftUI

/// The answer field of a Write the word question, on the system's own keyboard.
/// Every change goes to the model as it is typed; Return checks, as Check does,
/// once something is typed. Once checked it shows the word, right or wrong.
///
///     يَنْصُ   before Check
///     يَنْصُرَ  checked, wrong
///
/// Used by: the Quiz screen, for a typed question.
struct QuizTypedAnswer: View {
    /// What is typed so far, as the model holds it.
    let text: String
    /// Nil until checked, then whether the word was right.
    let isCorrect: Bool?
    /// The screen's focus for the field, so the keyboard rises as the question shows.
    let isFocused: FocusState<Bool>.Binding
    /// What a change to the text does: the model's enterText. The field also calls
    /// it as it lets go of the keyboard, with the text unchanged.
    let enter: (String) -> Void
    /// What Return does: the model's check.
    let submit: () -> Void

    var body: some View {
        TypedAnswerField(
            QuizCopy.typedFieldLabel, placeholder: QuizCopy.typedFieldPlaceholder,
            text: Binding(get: { text }, set: { enter($0) }),
            isFocused: isFocused, isRight: isCorrect, onSubmit: submit)
            // The focus ring draws 4pt outside the box; this keeps it on screen when the
            // field is scrolled to sit just above Check.
            .padding(.bottom, Midad.space1)
    }
}
