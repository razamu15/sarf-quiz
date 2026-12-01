// One group of a breakdown as its typed value: Form VII, ajwaf_waw, the root قول.

import SarfCore
import SarfQuiz

/// One group of a breakdown, as its typed value, one case per dimension.
///
///     by form       form(.vii)
///     by verbType   verbType(.ajwafWaw)
///     by root       root("قول")
///
/// Used by: BreakdownRow, BreakdownGroupReading, StatsService.accuracy(by:in:),
/// the verb type fold.
enum BreakdownGroup: Hashable, Sendable {
    case judgementCategory(JudgementCategory)
    case form(VerbForm)
    case verbType(VerbType)
    case voice(Voice)
    case tense(Tense)
    case mood(Mood)
    case pronounSlot(PronounSlot)
    case bab(Bab)
    /// The root as saved. A root since taken out of the lexicon is still a group of its own.
    case root(String)
}
