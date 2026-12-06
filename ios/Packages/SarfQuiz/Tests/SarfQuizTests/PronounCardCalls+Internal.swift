// The internal calls the tests make without naming a doer style: each asks the doer by pronoun.

import Foundation
@testable import SarfQuiz

extension QuestionStream {
    /// The next question, its doer asked by pronoun.
    ///
    /// Used by: the stream, dispatch and smoke tests, TipLookupSweepTests.
    mutating func next(from pool: WordPool) -> Question? {
        next(from: pool, doerQuestionStyle: .pronoun)
    }
}

extension QuizRun {
    /// A run made by hand, from a session that asks the doer by pronoun.
    ///
    /// Used by: QuizRunSamples, QuizCoverSamples and the run tests that make one by hand.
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

extension QuizRunStarter {
    /// A run of given questions, from a session that asked the doer by pronoun.
    ///
    /// Used by: the starter tests.
    @MainActor
    func start(asking questions: [Question], from pool: WordPool) -> QuizRun {
        start(asking: questions, from: pool, doerQuestionStyle: .pronoun)
    }
}
