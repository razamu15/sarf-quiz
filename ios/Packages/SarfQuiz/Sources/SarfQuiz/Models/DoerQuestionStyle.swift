// How a parse card asks who the doer is: one row of pronouns, or three rows of its gender, person and number.

// CHOICE: one value for the whole session, decided when its run starts and held
// by the run, so a card never learns where it came from.
/// How a parse card asks about the word's doer.
///
///     pronoun              Pronoun    he هُوَ · she هِيَ · you (m) أَنْتَ · …
///     genderPersonNumber   Gender · Person · Number   masculine · feminine · 1st · 2nd · 3rd · singular · …
///
/// Every reading the spelling admits is right either way: تَنْصُرُ is she and you
/// (m), so it takes both genders, the 2nd and 3rd persons, and the singular.
///
/// The student's setting is a `DoerQuestionChoice`, which resolves to one of these
/// for each pool; no card sees the choice itself.
///
/// Used by: relevance (which parse rows a pool asks), the quiz run (holds its
/// session's), the run starter, the quiz cover (a replay asks as its run did),
/// the counter (a count holds the one its choice resolved to).
public enum DoerQuestionStyle: String, CaseIterable, Codable, Sendable {
    case pronoun
    case genderPersonNumber
}
