// What a fact on the answer sheet is a fact of: the word's root, its form, its tense, and so on.

/// What a `FeedbackFact` says about the word. The sheet places a fact by its
/// kind, not by its position or its text.
///
///     root   قدم           form    Form II               formIVerb   قَدُمَ يَقْدُمُ to be old / ancient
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
    /// The Form I verb of the root of a word in Forms II to X: its citation in Arabic,
    /// and its meaning in English. Only when the lexicon has the root in Form I.
    case formIVerb
    /// Past, present or command.
    case tense
    /// Maʿrūf or majhūl.
    case voice
    /// The word's ending: one of the three moods, or mabnī.
    case irabState
    /// The pronoun the word is for.
    case doer
    /// The vowels a Form I verb takes, named by a verb that has them.
    case bab
    /// What the verb means, in English.
    case meaning
    /// Ism fāʿil, ism mafʿūl or maṣdar.
    case derivedNounType
}
