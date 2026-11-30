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
/// parse rows (the Form, Tense, Iʿrāb, Voice, Gender, Person and Number chips).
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

// CHOICE: read off the slots each time, never stored beside them: each slot
// states its own gender, person and number.
extension ChartCellSummary {
    /// The genders the cells' slots are said in: masculine, feminine and common
    /// for a chart of all fourteen.
    ///
    /// Used by: relevance (the Gender row retires on one), the Gender row's chips.
    public var pronounGenders: Set<PronounGender> { Set(pronounSlots.map(\.gender)) }

    /// The persons the cells' slots are said in: the second alone for the command.
    ///
    /// Used by: relevance (the Person row retires on one), the Person row's chips.
    public var pronounPersons: Set<GrammaticalPerson> { Set(pronounSlots.map(\.person)) }

    /// The numbers the cells' slots are said in.
    ///
    /// Used by: relevance (the Number row retires on one), the Number row's chips.
    public var pronounNumbers: Set<PronounNumber> { Set(pronounSlots.map(\.number)) }
}
