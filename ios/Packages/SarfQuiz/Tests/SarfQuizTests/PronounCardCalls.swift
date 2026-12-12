// The public calls the tests make without naming a doer style: each asks the doer by pronoun.

import Foundation
import SarfQuiz   // not @testable: each call goes through the app's own door

// CHOICE: these live in the tests, never in SarfQuiz, so no caller in the app can
// leave the doer style out and get the pronoun card without saying so.

extension Relevance {
    /// What the pool asks, its doer asked by pronoun.
    ///
    /// Used by: the relevance, dispatch, count and tip tests.
    init(of pool: WordPool, droppedForSession: Set<ParseAxis>) {
        self.init(of: pool, droppedForSession: droppedForSession, doerQuestionStyle: .pronoun)
    }
}

extension QuizRun {
    /// A drawn run whose cards ask the doer by pronoun.
    ///
    /// Used by: the run, start, answering and cover tests.
    static func start(drawingFrom pool: WordPool, as sessionKind: SessionKind, recorder: any SessionRecorder,
                      random: some RandomSource, now: @escaping () -> Date) -> QuizRun? {
        start(drawingFrom: pool, as: sessionKind, doerQuestionStyle: .pronoun, recorder: recorder, random: random,
              now: now)
    }

    /// A run of given questions, from a session that asked the doer by pronoun.
    ///
    /// Used by: the run and cover tests.
    static func start(asking questions: [Question], from pool: WordPool, recorder: any SessionRecorder,
                      now: @escaping () -> Date) -> QuizRun {
        start(asking: questions, from: pool, doerQuestionStyle: .pronoun, recorder: recorder, now: now)
    }
}

extension QuizRunStarter {
    /// A drawn run whose cards ask the doer by pronoun.
    ///
    /// Used by: the starter and cover tests, CoverPublicAccessTests.
    @MainActor
    func start(drawingFrom pool: WordPool, as sessionKind: SessionKind) -> QuizRun? {
        start(drawingFrom: pool, as: sessionKind, doerQuestionStyle: .pronoun)
    }
}

extension SetupCounter {
    /// A plan's count, its doer asked by pronoun.
    ///
    /// Used by: the count and smoke tests.
    func count(_ plan: QuizPlan) -> CountedSetup {
        count(plan, doerQuestionChoice: .pronoun)
    }

    /// A plan's count off the main actor, its doer asked by pronoun.
    ///
    /// Used by: the count tests.
    func recount(_ plan: QuizPlan) async throws(CancellationError) -> CountedSetup {
        try await recount(plan, doerQuestionChoice: .pronoun)
    }
}
