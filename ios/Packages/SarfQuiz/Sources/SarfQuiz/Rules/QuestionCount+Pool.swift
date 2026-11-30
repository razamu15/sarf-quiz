// Counting a pool's questions: its words for a parse session, its words × live kinds otherwise.

extension QuestionCount {
    /// How many questions this pool can give: its words for a parse session, its
    /// words × live kinds otherwise. It works out the pool's relevance itself,
    /// with nothing dropped.
    ///
    ///     sound verbs · I, II, X · madi, mudari · malum · raf, parsed    words(1400)
    ///     the same verbs as derived nouns, three kinds live               questions(141 × 3 = 423)
    ///
    /// Used by: the live recount (the setup bar's count, and whether Start is enabled).
    public init(of pool: WordPool) {
        // CHOICE: the unit is read off which case relevance is, so whether this is
        // a parse session is decided in one place.
        // CHOICE: counted on the card that asks the doer by pronoun. A pool whose slots
        // differ asks the doer row, or at least one of Gender, Person and Number, so
        // the count is the same either way.
        switch Relevance(of: pool, droppedForSession: [], doerQuestionStyle: .pronoun) {
        case .parseCard(let live, _):
            // A card with no rows asks nothing.
            guard !live.isEmpty else {
                self = .words(0)
                return
            }
            // One card per word, whatever its rows: never words × rows.
            self = .words(pool.wordCount)
        case .questionKinds(let live, _):
            // No kind live makes zero.
            self = .questions(pool.wordCount * live.count)
        }
    }
}
