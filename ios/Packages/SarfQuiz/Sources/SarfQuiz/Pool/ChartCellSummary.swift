// How many real chart cells a pool holds, and which values they take.

import SarfCore

// CHOICE: a set is read in its type's case order before a pick or a chip row is
// made from it, so a seeded quiz is the same on every run.
/// The chart cells a pool holds: how many, and every value each fact takes
/// across them. A cell the engine has no word for is not counted.
///
///     sound verbs · I, II, X · madi, mudari · malum · raf
///       count 1,400 · forms I II X · tenses madi mudari · moods raf
///       voices malum · pronounSlots all 14
///
/// A set holds what occurs, so it can be smaller than the plan: a plan with
/// majhūl whose verbs are all intransitive still has one voice.
///
/// Used by: PoolContents, relevance (fewer than two values retires a row), the
/// parse rows (the Form, Tense, Iʿrāb and Voice chips).
public struct ChartCellSummary: Hashable, Sendable {
    /// How many real cells: words, one per parse card.
    public let count: Int
    public let forms: Set<VerbForm>
    public let tenses: Set<Tense>
    /// Only the muḍāriʿ's cells add one.
    public let moods: Set<Mood>
    public let voices: Set<Voice>
    public let pronounSlots: Set<PronounSlot>
}
