// Whether a question takes one pick or several.

/// How many options a student may pick. The axis or the kind of question
/// declares it. It is never worked out from how many options are right, so the
/// screen can't give away that a word has two answers.
///
///     one    a tap replaces the pick            Tense
///     many   a tap toggles, with a tick box     Who the doer can be
///
/// Copied onto each question when it is made, so a saved question is asked
/// again the way it was asked.
///
/// Used by: AxisRow, Response.choice, the answer sheets, the quiz run.
public enum SelectionRule: String, CaseIterable, Codable, Sendable {
    case one, many
}
