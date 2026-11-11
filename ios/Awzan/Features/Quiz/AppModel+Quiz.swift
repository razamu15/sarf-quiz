// How a tab puts the quiz cover up: a run is started first, so the cover never opens empty.

import SarfQuiz

extension AppModel {
    // CHOICE: gaveNoQuestion when the start gives none, and the caller says what
    // the student sees; never a stop, since a pool with words can still give none.
    /// Starts a run drawn from `pool` and puts the quiz cover up over the tabs.
    /// Nothing is shown when the pool gives no question. With a cover already up
    /// it does nothing: Home's and Practice's Starts wait for their words, and
    /// another tab's Start can put a cover up in the meantime.
    ///
    ///     openQuiz(drawingFrom: counted.pool, as: .custom)              Practice's Start, for 10
    ///     openQuiz(drawingFrom: soundVerbs.pool, as: .preset(.salim))   Home's Sound verbs drill
    ///
    /// Used by: Practice's Start, Home's drills, the debug launch that opens a quiz.
    func openQuiz(drawingFrom pool: WordPool, as sessionKind: SessionKind) -> QuizOpening {
        guard quizCover == nil else { return .anotherQuizShowing }
        guard let run = quizRunStarter.start(drawingFrom: pool, as: sessionKind) else { return .gaveNoQuestion }
        quizCover = QuizCover(run: run, starter: quizRunStarter, closeCover: { [weak self] in self?.quizCover = nil })
        return .opened
    }
}
