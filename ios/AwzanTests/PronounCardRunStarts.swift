// The runs the app's tests start or make without naming a doer style: each asks the doer by pronoun.

import Foundation
@testable import SarfQuiz

// CHOICE: these live in the tests, never in SarfQuiz or the app, so no caller in
// the app can leave the doer style out and get the pronoun card without saying so.

extension QuizRun {
    // The app's debug build has the same start, for its previews; this one, in the
    // tests' own module, is the one the tests call.
    /// A drawn run whose cards ask the doer by pronoun.
    ///
    /// Used by: ResultsRuns, QuizModelRuns, HistoryRecorderTests, AppModelHistoryStoreTests.
    static func start(drawingFrom pool: WordPool, as sessionKind: SessionKind, recorder: any SessionRecorder,
                      random: some RandomSource, now: @escaping () -> Date) -> QuizRun? {
        start(drawingFrom: pool, as: sessionKind, doerQuestionStyle: .pronoun, recorder: recorder, random: random,
              now: now)
    }

    /// A run of given questions, from a session that asked the doer by pronoun.
    ///
    /// Used by: QuizModelRuns, HistoryRecorderTests.
    static func start(asking questions: [Question], from pool: WordPool, recorder: any SessionRecorder,
                      now: @escaping () -> Date) -> QuizRun {
        start(asking: questions, from: pool, doerQuestionStyle: .pronoun, recorder: recorder, now: now)
    }

    /// A run made by hand, from a session that asks the doer by pronoun.
    ///
    /// Used by: ResultsAnswers, QuizModelRuns.
    convenience init(
        sessionKind: SessionKind, pool: WordPool, source: QuestionSource, questions: [Question],
        currentIndex: Int, submission: Submission, answers: [Answer], endedAt: Date?,
        recorder: any SessionRecorder, now: @escaping () -> Date
    ) {
        self.init(sessionKind: sessionKind, pool: pool, doerQuestionStyle: .pronoun, source: source,
                  questions: questions, currentIndex: currentIndex, submission: submission, answers: answers,
                  endedAt: endedAt, recorder: recorder, now: now)
    }
}
