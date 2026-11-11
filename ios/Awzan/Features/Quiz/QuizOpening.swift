// What came of a tab's Start putting the quiz cover up.

/// What came of `openQuiz`: the cover went up, the pool gave no question, or a
/// cover was already up, put there by another tab's Start while this one waited.
///
///     Practice's Start, ten words              opened
///     a pool of no words                       gaveNoQuestion
///     Home's walk lands after Practice's Start anotherQuizShowing
///
/// Used by: AppModel.openQuiz, which answers it; Home's drills and Practice's
/// Start, which act on it; the debug launch; AppModelOpenQuizTests.
enum QuizOpening: Equatable {
    /// The cover is up on a new run.
    case opened
    /// The pool gave no question: nothing is shown, and the caller says why.
    case gaveNoQuestion
    /// A cover was already up: this Start is stale, and does nothing.
    case anotherQuizShowing
}
