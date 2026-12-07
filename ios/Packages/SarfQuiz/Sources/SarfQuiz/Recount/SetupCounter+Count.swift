// Counting a Practice setup: one walk of its pool, then what the pool asks and how many questions it gives.

import SarfCore

extension SetupCounter {
    /// Counts a plan at once, on the thread that asks: walks its pool, then works
    /// out what the pool asks and how many questions it gives. A card that asks the
    /// doer as `doerQuestionStyle` says has the rows that style has.
    /// The first-open plan walks 1,400 cells in about 3 ms.
    ///
    ///     count(firstOpenPlan)                                    form, tense, doer live · words(1400)
    ///     count(firstOpenPlan, doerQuestionStyle: .genderPersonNumber)
    ///                                                              form, tense, gender, person, number live
    ///
    /// Used by: the Practice model, once, for a first-open draft counted at once; recount(_:doerQuestionStyle:).
    public func count(_ plan: QuizPlan, doerQuestionStyle: DoerQuestionStyle) -> CountedSetup {
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        // Practice drops no row; only a quiz run does.
        return CountedSetup(
            pool: pool,
            doerQuestionStyle: doerQuestionStyle,
            relevance: Relevance(of: pool, droppedForSession: [], doerQuestionStyle: doerQuestionStyle),
            questionCount: QuestionCount(of: pool))
    }

    /// Counts a plan off the main actor. Cancelled before its walk starts, it
    /// throws and walks nothing. Once the walk starts, it runs to the end.
    ///
    /// Used by: the Practice model, after every change to the draft or to the doer style.
    @concurrent
    public func recount(_ plan: QuizPlan, doerQuestionStyle: DoerQuestionStyle)
        async throws(CancellationError) -> CountedSetup {
        // A newer change has already replaced this one.
        if Task.isCancelled { throw CancellationError() }
        return count(plan, doerQuestionStyle: doerQuestionStyle)
    }
}
