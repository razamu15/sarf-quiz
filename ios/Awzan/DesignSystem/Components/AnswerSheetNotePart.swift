// One stretch of the line under the answer sheet's verdict: its own words, or an axis name set in semibold.

/// One stretch of the line under the verdict, as the caller words it. The sheet sets
/// each axis name in semibold and leaves the words around them plain.
///
///     [.plain("Four rows right · "), .axisName("Who the doer can be"), .plain(" missed.")]
///         →  Four rows right · **Who the doer can be** missed.
///
/// Used by: AnswerSheet, which draws the note from them; QuizCopy.rowsMissed, which
/// words a parse card's note in them; QuizModel.AnswerSheetContent.verdictNote; and
/// AnswerSheetTests.
public enum AnswerSheetNotePart: Equatable, Sendable {
    /// Words drawn as the rest of the line is: `Four rows right · `, ` and `.
    case plain(String)
    /// The name of a parse card's row, drawn in semibold: `Who the doer can be`.
    case axisName(String)
}
