// The five rows of a parse card; each one's id is saved with every parse answer.

// CHOICE: a typed id. The iʿrāb row's id stays `mood`; its label is the glossary's.
/// The five things a parse card asks about one word, in the order the card shows
/// them, top to bottom.
///
///     form    I … X
///     tense   māḍī · muḍāriʿ · amr
///     mood    marfūʿ · manṣūb · majzūm · mabnī      labelled Iʿrāb
///     voice   maʿrūf · majhūl
///     doer    the pronoun slots
///
/// The raw values are saved with every parse answer. The row labels are the
/// glossary's.
///
/// Used by: AxisRow, AxisJudgement, Submission, JudgementCategory, the axis
/// registry, the glossary.
public enum ParseAxis: String, CaseIterable, Codable, Sendable {
    case form, tense, mood, voice, doer
}
