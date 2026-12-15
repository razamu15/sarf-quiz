// How a quiz run ended: every question answered, or the student quit with some left.

/// How a run ended. Results reads it to say a quiz was stopped early.
///
///     finished    See results on the last question, or End quiz on an endless run
///     quit        Quit, confirmed, before the last question
///
/// Used by: QuizRun.end(_:), which stores it; QuizCover's finish() and quit(); Results.
public enum QuizRunEnding: Sendable, Equatable {
    case finished
    case quit
}
