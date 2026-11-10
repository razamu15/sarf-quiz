// Which builder makes the next question: the parse card with every live row, or one live kind at random.

/// Picks the builder for one question and asks it: a parse card asks every live
/// row; any other session picks one live kind at random.
///
///     .parseCard(live: [form, tense, doer])           →   the parse builder, asking those three rows
///     .questionKinds(live: [derivedPick, derivedKind])  →   one of the two at random, then its builder
///
/// It decides nothing about the pool: relevance is handed in, so the rows the
/// session dropped stay dropped.
///
/// Used by: QuestionStream's next question, its one caller.
enum QuestionDispatch {
    /// One question of a kind relevance says is live, or nil when its builder finds
    /// no word. In a parse session, nil means no word fits every live row.
    ///
    /// Used by: QuestionStream.next(from:).
    static func question(from pool: WordPool, asking relevance: Relevance,
                         using random: inout some RandomSource) -> Question? {
        switch relevance {
        case .parseCard(let live, _):
            // A pool with no live row asks nothing; the parse builder is never asked for an empty card.
            if live.isEmpty { return nil }
            return parseQuestion(asking: live, from: pool, using: &random)

        case .questionKinds(let live, _):
            guard let rule = live.randomElement(using: &random) else { return nil }
            switch rule.category {
            case .produce:     return produceQuestion(from: pool, using: &random)
            case .fromMeaning: return fromMeaningQuestion(from: pool, using: &random)
            case .derivedPick: return derivedPickQuestion(from: pool, using: &random)
            case .derivedKind: return derivedKindQuestion(from: pool, using: &random)
            case .derivedForm: return derivedFormQuestion(from: pool, using: &random)
            // Relevance lists the parse rows of a parse session, never a parse kind.
            case .parse:
                preconditionFailure("a parse card has parse rows, not a question rule")
            }
        }
    }
}
