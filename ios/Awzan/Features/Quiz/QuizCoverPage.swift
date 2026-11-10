// Which page the quiz cover shows: a run's questions, or the Results of a run that has ended.

import SarfQuiz

// CHOICE: each page carries its run, so the run on screen is read off the page
// and never kept beside it.
/// The page the quiz cover shows. Results replaces the questions inside the
/// same cover, and a replay puts a new run's questions in it again.
///
///     quiz(run)      the third of ten parse cards, تَنْصُرُ on screen
///     results(run)   the same run once it has ended: 2 / 4, and its two misses
///
/// Used by: QuizCover (the page it shows), the cover's screen (which screen to
/// draw).
enum QuizCoverPage {
    /// The run's questions, one at a time. The run goes on.
    case quiz(QuizRun)

    /// Results, for a run that has ended with at least one answer.
    case results(QuizRun)

    /// The run this page shows.
    ///
    /// Used by: QuizCover.run, the cover's screen.
    var run: QuizRun {
        switch self {
        case .quiz(let run):    return run
        case .results(let run): return run
        }
    }
}
