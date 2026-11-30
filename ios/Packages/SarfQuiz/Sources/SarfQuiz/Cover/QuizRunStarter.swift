// What every quiz run the app starts is handed: a new recorder for each, the random source and the clock.

import Foundation

// CHOICE: one value, made once at launch, handed to the app model and to every
// cover, so a run from Practice, Home or Results starts the same way.
/// What every quiz run the app starts is handed, and the two ways to start one.
///
///     makeRecorder   a new history recorder for each run; one that keeps nothing in tests
///     random         the system's generator; a seeded one in tests
///     now            the system clock; a stopped one in tests
///
/// Used by: AppModel (opens the cover with it), QuizCover (Same setup again,
/// Drill these again).
public struct QuizRunStarter {
    /// Makes the recorder for one run. Each run gets its own, which opens that
    /// run's session and closes it.
    let makeRecorder: @MainActor () -> any SessionRecorder

    // CHOICE: one source for every run. The system's keeps no state; a seeded
    // one makes every run of a test draw alike.
    /// Where each run's random picks come from.
    let random: any RandomSource

    /// The clock each run reads its dates from.
    let now: () -> Date

    /// Used by: AppModel (the one starter, made at launch), the tests.
    public init(makeRecorder: @escaping @MainActor () -> any SessionRecorder, random: any RandomSource,
                now: @escaping () -> Date) {
        self.makeRecorder = makeRecorder
        self.random = random
        self.now = now
    }
}

extension QuizRunStarter {
    /// A run drawn from `pool`, saved as `sessionKind`, its parse cards asking the
    /// doer as `doerQuestionStyle` says, with a recorder of its own. Nil when the
    /// pool gives no question.
    ///
    ///     start(drawingFrom: counted.pool, as: .endless, doerQuestionStyle: .pronoun)   Practice's Start, length ∞
    ///     start(drawingFrom: run.pool, as: .replay, doerQuestionStyle: run.doerQuestionStyle)   Same setup again
    ///
    /// Used by: AppModel.openQuiz (Practice's Start, Home's drills),
    /// QuizCover.sameSetupAgain.
    @MainActor
    public func start(drawingFrom pool: WordPool, as sessionKind: SessionKind,
                      doerQuestionStyle: DoerQuestionStyle) -> QuizRun? {
        // Read into a local first: Swift opens the existential for the run's generic start only from a local.
        let random = self.random
        return QuizRun.start(drawingFrom: pool, as: sessionKind, doerQuestionStyle: doerQuestionStyle,
                             recorder: makeRecorder(), random: random, now: now)
    }

    /// A run of these questions, asked exactly as they were, with a recorder of
    /// its own. It is saved as drillTheMisses, with the pool's plan, and keeps the
    /// doer style of the session they came from.
    ///
    /// Used by: QuizCover.drillAgain.
    @MainActor
    func start(asking questions: [Question], from pool: WordPool, doerQuestionStyle: DoerQuestionStyle) -> QuizRun {
        QuizRun.start(asking: questions, from: pool, doerQuestionStyle: doerQuestionStyle,
                      recorder: makeRecorder(), now: now)
    }
}
