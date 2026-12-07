// What counts a Practice setup: it walks the plan's pool and decides what the pool asks, tied to no actor.

import SarfCore

// CHOICE: in SarfQuiz, in its own file, holding only what the walk needs. It
// calls the pool and relevance and nothing else, so it is tied to no actor and
// its tests run headless.
// ACCEPTED TRADE-OFF: a recount that a newer change replaces still walks to the
// end, and its count is dropped. The widest pool walks in about 80 to 150 ms in a
// release build, and the walk has no way to stop part way.
/// Counts Practice setups. For a plan, it finds the pool the plan admits, what
/// that pool is worth asking, and how many questions it gives. Tests and previews
/// make the first count at once, on the thread that asks; the app makes it, and
/// every later one, off the main actor.
///
///     counter.count(firstOpenPlan)        words(1400), at once
///     try await counter.recount(plan)     after a change, off the main actor
///
/// Used by: the Practice model (the app makes one from its lexicon and service,
/// and hands it over).
public struct SetupCounter: Sendable {
    /// The verbs a plan's pool is walked over.
    let lexicon: LexiconService
    /// The service every counted word comes from.
    let conjugation: ConjugationService

    public init(lexicon: LexiconService, conjugation: ConjugationService) {
        self.lexicon = lexicon
        self.conjugation = conjugation
    }
}
