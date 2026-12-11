// One stretch of the answer sheet's line naming the wrong rows: its own words, or an axis name set in semibold.

/// One stretch of the line naming a parse card's wrong rows, as the caller words it.
/// The sheet sets each axis name in semibold and leaves the words around them plain.
///
///     [.axisName("Voice"), .plain(" and "), .axisName("Pronoun"), .plain(" incorrect.")]
///         →  **Voice** and **Pronoun** incorrect.
///
/// Used by: AnswerSheetDetails and History's verdict, which draw the line from them;
/// QuizCopy.incorrectRows, which words it; QuizModel.AnswerSheetContent.incorrectRows;
/// and AnswerSheetTests.
public enum AnswerSheetNotePart: Equatable, Sendable {
    /// Words drawn as the rest of the line is: ` and `, ` incorrect.`
    case plain(String)
    /// The name of a parse card's row, drawn in semibold: `Pronoun`.
    case axisName(String)
}
