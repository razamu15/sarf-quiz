// One value a pool fact takes, typed by the fact: a form, a tense, a mood, a voice, a doer, or a derived noun's kind or form.

import SarfCore

/// One value of one pool fact, in the fact's own domain type, so a value of the
/// Form row can never be mistaken for a derived noun's form.
///
///     .mood(.raf)                 the Iʿrāb row's marfūʿ
///     .derivedNounForm(.ii)       "Which form it is from": Form II
///
/// Used by: ChartCellFact.values(in:) and DerivedNounFact.values(in:), which list a
/// fact's values; NotAskedAnswer, for the one value a kind not asked always takes.
public enum PoolFactValue: Hashable, Sendable {
    case form(VerbForm)
    case tense(Tense)
    case mood(Mood)
    case voice(Voice)
    case pronounSlot(PronounSlot)
    case pronounGender(PronounGender)
    case pronounPerson(GrammaticalPerson)
    case pronounNumber(PronounNumber)
    case derivedNounType(DerivedNounType)
    /// The form of the verb a derived noun comes from.
    case derivedNounForm(VerbForm)
}
