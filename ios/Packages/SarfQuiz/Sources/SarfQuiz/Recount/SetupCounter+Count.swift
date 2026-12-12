// Counting a Practice setup: one walk of its pool, then what the pool asks and how many questions it gives.

import SarfCore

extension SetupCounter {
    /// Counts a plan at once, on the thread that asks: walks its pool, then works
    /// out what the pool asks and how many questions it gives. The choice is
    /// resolved from the pool walked, and a card asks the doer as that style says.
    /// The first-open plan walks 1,400 cells in about 3 ms.
    ///
    ///     count(firstOpenPlan, doerQuestionChoice: .pronoun)
    ///                                                form, tense, doer live · words(1400)
    ///     count(firstOpenPlan, doerQuestionChoice: .genderPersonNumber)
    ///                                                form, tense, gender, person, number live
    ///
    /// Used by: the Practice model, once, for a first-open draft counted at once; recount(_:doerQuestionChoice:).
    public func count(_ plan: QuizPlan, doerQuestionChoice: DoerQuestionChoice) -> CountedSetup {
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        let doerQuestionStyle = doerQuestionChoice.resolved(for: pool)
        // Practice drops no row; only a quiz run does.
        return CountedSetup(
            pool: pool,
            doerQuestionChoice: doerQuestionChoice,
            doerQuestionStyle: doerQuestionStyle,
            relevance: Relevance(of: pool, droppedForSession: [], doerQuestionStyle: doerQuestionStyle),
            questionCount: QuestionCount(of: pool))
    }

    /// Counts a plan off the main actor. Cancelled before its walk starts, it
    /// throws and walks nothing. Once the walk starts, it runs to the end.
    ///
    /// Used by: the Practice model, after every change to the draft or to the doer question choice.
    @concurrent
    public func recount(_ plan: QuizPlan, doerQuestionChoice: DoerQuestionChoice)
        async throws(CancellationError) -> CountedSetup {
        // A newer change has already replaced this one.
        if Task.isCancelled { throw CancellationError() }
        return count(plan, doerQuestionChoice: doerQuestionChoice)
    }
}
