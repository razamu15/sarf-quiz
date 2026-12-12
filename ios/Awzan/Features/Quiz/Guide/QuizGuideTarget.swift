// What on the Quiz screen a callout can point at, each a named anchor the screen sets.

/// A part of the Quiz screen a callout points at. The screen marks each with
/// `quizGuideAnchor(_:)`, and the callout finds it there, at whatever size it is drawn.
///
///     firstParseRow   the parse card's first row: Form
///     checkButton     Check, beside Quit
///     firstWhyRow     the first missed row that has an Explain button
///     answerSheet     the sheet docked at the bottom once checked
///     promptCard      the card at the top: a Write the word card's facts
///     typedField      the field a written word is typed into
///
/// Used by: QuizGuideCallout (what it points at), the Quiz screen and its sections
/// (which mark them), QuizGuideLayer (which finds them); QuizGuideWordingTests.
enum QuizGuideTarget: Hashable, Sendable {
    case firstParseRow
    case checkButton
    case firstWhyRow
    case answerSheet
    case promptCard
    case typedField
}
