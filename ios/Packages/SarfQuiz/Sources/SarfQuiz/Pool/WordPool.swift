// Every word a plan admits, found in one walk: which verbs, how many words, and the values they take.

import SarfCore

// CHOICE: a plain value, made by a synchronous init tied to no actor, from the
// plan, the lexicon and the service alone. It takes no list of playable types:
// the plan already names them.
/// The words one plan admits. It is made once, by one walk over the lexicon,
/// and every builder starts from it.
///
///     plan        identify · madi, mudari · malum · raf · I, II, X · salim
///     candidates  50 verbs: كتب I, كتب II, كتب X, نصر I, …
///     contents    chartCells: 1,400 cells, forms I II X, tenses madi mudari, …
///
/// It holds values only, so it can be made off the main thread and handed back.
///
/// Used by: relevance (what is worth asking), the four builders (what to draw
/// from), the live recount (the setup bar's count), the drills (whether a preset
/// has words).
public struct WordPool: Sendable {
    /// The plan the pool was made from.
    public let plan: QuizPlan

    /// Every verb in a form the plan names, in lexicon order. Form IX is left
    /// out: it has no words. For the derived-noun quiz, only the verbs with a noun of
    /// a kind the plan ticks.
    public let candidates: [RootInForm]

    /// What the walk found.
    public let contents: PoolContents

    // CHOICE: the pool keeps the service it was made with, so a builder compares
    // the drawn word with words from the same source.
    /// The service every word in the pool came from.
    let conjugation: ConjugationService

    // CHOICE: internal. The walk makes a pool; tests make one by hand.
    init(plan: QuizPlan, candidates: [RootInForm], contents: PoolContents, conjugation: ConjugationService) {
        self.plan = plan
        self.candidates = candidates
        self.contents = contents
        self.conjugation = conjugation
    }

    // CHOICE: read off the plan, never stored beside it.
    /// The charts a word is drawn from: the plan's.
    ///
    /// Used by: the draw, the from-meaning builder (its wrong options come from
    /// these charts too), the parse card's rows and readings (every cell that
    /// spells the drawn word).
    public var charts: [ChartShape] { plan.charts }

    /// How many words the pool holds: real chart cells, or derived nouns for the
    /// derived-noun quiz.
    ///
    /// Used by: the setup bar's count, the drills (a preset with none is greyed out).
    public var wordCount: Int {
        switch contents {
        case .chartCells(let cells):   return cells.count
        case .derivedNouns(let nouns): return nouns.count
        }
    }
}
