// How a question is answered, and what counts as right: one of three modes.

/// How the student answers, with the right answers marked. Grading switches on
/// this mode, never on the quiz type.
///
///     choice   pick from options             derivedPick · derivedKind · derivedForm · fromMeaning
///     typed    type the word                 produce
///     parse    a row of chips per axis       parse
///
/// Used by: Question, grade(), the answer sheets, the quiz run.
public enum Response: Hashable, Sendable, Codable {
    /// The options in the order shown. The rule is the kind's, copied when the
    /// question was made.
    case choice(selectionRule: SelectionRule, options: [AnswerOption])

    // CHOICE: one accepted spelling, not a list of them.
    /// The engine's own spelling, fully vowelled. It is the only answer accepted.
    case typed(acceptedWord: String)

    /// One row per axis the pool still asks, in card order.
    case parse(rows: [AxisRow])
}
