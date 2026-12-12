// What a fact on the answer sheet is a fact of: the word's root, its form, its tense, and so on.

/// What a `FeedbackFact` says about the word. The sheet places a fact by its
/// kind, not by its position or its text.
///
///     root   قدم           form    Form II
///     tense  مُضَارِع present        bab   نَصَرَ يَنْصُرُ fatḥa / ḍamma
///
/// A saved answer stores the raw value, so each is fixed. Kinds are only ever added:
/// an answer saved before one was added has none of it, and still reads.
///
/// Used by: FeedbackFact, the builders (make facts), the answer sheet (lays them out).
public enum FeedbackFactKind: String, Hashable, Sendable, Codable {
    /// The root's three letters, first letter first, in Arabic only: قدم.
    case root
    /// The verb form the word is in.
    case form
    /// Past, present or command.
    case tense
    /// Maʿrūf or majhūl.
    case voice
    /// The word's ending: one of the three moods, or mabnī.
    case irabState
    /// The pronoun the word was drawn as.
    case doer
    /// The gender of a pronoun the word is. A pronoun with none of its own, as أَنَا, has no such fact.
    case doerGender
    /// The number of a pronoun the word is: one, two, or three or more.
    case doerNumber
    /// The person of a pronoun the word is: 1st, 2nd or 3rd. A word that is several
    /// pronouns has a gender, number and person for each, and the person ends each one's.
    case doerPerson
    /// The vowels a Form I verb takes, named by a verb that has them.
    case bab
    /// What the verb means, in English.
    case meaning
    /// Ism fāʿil, ism mafʿūl or maṣdar.
    case derivedNounType
}
