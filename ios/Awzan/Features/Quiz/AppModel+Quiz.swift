// How a tab puts the quiz cover up: a run is started first, so the cover never opens empty.

import SarfQuiz

extension AppModel {
    // CHOICE: false when the start gives no question, and the caller says what
    // the student sees; never a stop, since a pool with words can still give none.
    // ACCEPTED TRADE-OFF: the stop for a cover already up has no exit test. The
    // app's tests run on the simulator, which has none.
    /// Starts a run drawn from `pool` and puts the quiz cover up over the tabs.
    /// False, with nothing shown, when the pool gives no question. Stops if a
    /// cover is already up: no tab can be tapped under one.
    ///
    ///     openQuiz(drawingFrom: counted.pool, as: .custom)              Practice's Start, for 10
    ///     openQuiz(drawingFrom: soundVerbs.pool, as: .preset(.salim))   Home's Sound verbs drill
    ///
    /// Used by: Practice's Start, Home's drills, the debug launch that opens a quiz.
    func openQuiz(drawingFrom pool: WordPool, as sessionKind: SessionKind) -> Bool {
        guard quizCover == nil else { preconditionFailure("openQuiz with a cover already up") }
        guard let run = quizRunStarter.start(drawingFrom: pool, as: sessionKind) else { return false }
        quizCover = QuizCover(run: run, starter: quizRunStarter, closeCover: { [weak self] in self?.quizCover = nil })
        return true
    }
}
