// How many derived nouns a pool holds, and which values they take.

import SarfCore

/// The derived nouns a pool holds: how many, which kinds occur, and which forms
/// they come from. A noun a verb doesn't have is not counted.
///
///     sound verbs · I, II, X
///       count 141 · derivedNounTypes ismFail ismMaful masdar · forms I II X
///
///     خرج in Form I makes two: خَارِج and خُرُوج. It has no ism mafʿūl.
///
/// Read a set in its type's case order before building a list from it.
///
/// Used by: PoolContents, relevance (fewer than two values retires a kind of
/// question).
public struct DerivedNounSummary: Hashable, Sendable {
    /// How many derived nouns: words, one per question.
    public let count: Int
    public let derivedNounTypes: Set<DerivedNounType>
    /// The forms of the verbs that make at least one noun.
    public let forms: Set<VerbForm>
}
