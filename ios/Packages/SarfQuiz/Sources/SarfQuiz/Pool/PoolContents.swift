// What a pool's walk found: chart cells, or derived nouns.

// CHOICE: one case per kind of word, each with its own facts, not one bag of
// every fact with the ones that don't apply left empty.
/// What a pool holds. The derived-noun quiz asks about derived nouns, which have
/// no chart; every other quiz asks about chart cells.
///
///     identify, produce, fromMeaning   chartCells    تَنْصُرُ, نَصَرُوا, …
///     derived                          derivedNouns  نَاصِر, مَنْصُور, نَصْر, …
///
/// Used by: WordPool, relevance (it counts the facts), the parse rows (their chips).
public enum PoolContents: Hashable, Sendable {
    case chartCells(ChartCellSummary)
    case derivedNouns(DerivedNounSummary)
}
