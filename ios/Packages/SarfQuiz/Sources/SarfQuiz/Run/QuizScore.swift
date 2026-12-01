// How many words a run got right, out of how many it answered.

/// The words right out of the words answered: 7 of 10. A parse card counts as
/// right only if every row is right.
///
/// Used by: QuizRun.score, the quiz bar of an endless run (✓ 7 ✕ 3), Results'
/// score (7 / 10), the app's saved session summaries.
public struct QuizScore: Hashable, Sendable {
    public let correct: Int
    public let answered: Int

    // CHOICE: public, so a saved session's score, counted from its saved rows, is the
    // same type as a run's.
    /// Used by: QuizRun.score, the app's saved session summaries.
    public init(correct: Int, answered: Int) {
        self.correct = correct
        self.answered = answered
    }

    /// The words answered wrong.
    ///
    /// Used by: the quiz bar of an endless run (its ✕).
    public var wrong: Int { answered - correct }
}
