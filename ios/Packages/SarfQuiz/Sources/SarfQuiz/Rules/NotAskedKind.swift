// A row or kind a setup does not ask, with the one answer every word would give it, or none.

import SarfCore

/// A retired row or kind beside what the pool says it always is, so a screen can
/// say "Iʿrāb · always marfūʿ" instead of a reason.
///
///     mood    fewerThanTwoAnswers   always(.mood(.raf), holdsFor: .onlyTense(.mudari))
///     mood    fewerThanTwoAnswers   noAnswerInPool      the māḍī alone
///
/// Used by: CountedSetup.notAskedKinds, which makes them; the app's "This setup
/// asks" block, which names each.
public struct NotAskedKind: Hashable, Sendable {
    /// The retired row or kind, exactly as relevance gives it.
    public let retiredRule: RetiredRule
    public let answer: NotAskedAnswer
}

/// What every word in the pool answers to a kind that is not asked.
///
///     always(.voice(.malum), holdsFor: .everyWord)    Voice · always maʿrūf
///     noAnswerInPool                                   Iʿrāb, with no muḍāriʿ ticked
///
/// Used by: NotAskedKind.
public enum NotAskedAnswer: Hashable, Sendable {
    /// Every word the fact is read from gives this one value.
    case always(PoolFactValue, holdsFor: AnswerScope)
    /// No word in the pool has the fact at all, so there is no value to name.
    case noAnswerInPool
}

/// The words a value holds for.
///
///     everyWord              Voice · always maʿrūf
///     onlyTense(.mudari)     Iʿrāb · muḍāriʿ always marfūʿ, beside māḍī words
///
/// Used by: NotAskedAnswer, and ChartCellFact.scope(in:), which decides it.
public enum AnswerScope: Hashable, Sendable {
    case everyWord
    case onlyTense(Tense)
}
