// Counting a Practice setup: one walk of its pool, then what the pool asks and how many questions it gives.

import SarfCore

extension SetupCounter {
    /// Counts a plan at once, on the thread that asks: walks its pool, then works
    /// out what the pool asks and how many questions it gives.
    /// The first-open plan walks 1,400 cells in about 3 ms.
    ///
    ///     count(firstOpenPlan)    50 verbs · 1,400 cells · form, tense, doer live · words(1400)
    ///
    /// Used by: the Practice model, once, for the first-open draft; recount(_:).
    public func count(_ plan: QuizPlan) -> CountedSetup {
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        // Practice drops no row; only a quiz run does.
        return CountedSetup(
            pool: pool,
            relevance: Relevance(of: pool, droppedForSession: []),
            questionCount: QuestionCount(of: pool))
    }

    /// Counts a plan off the main actor. Cancelled before its walk starts, it
    /// throws and walks nothing. Once the walk starts, it runs to the end.
    ///
    /// Used by: the Practice model, after every change to the draft.
    @concurrent
    public func recount(_ plan: QuizPlan) async throws(CancellationError) -> CountedSetup {
        // A newer change has already replaced this one.
        if Task.isCancelled { throw CancellationError() }
        return count(plan)
    }
}
