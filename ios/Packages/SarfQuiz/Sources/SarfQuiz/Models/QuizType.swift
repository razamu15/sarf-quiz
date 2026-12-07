// The four kinds of quiz.

/// The four quiz types. A session asks one of them.
///
///     identify      Break down the word: one word, every part of it named at once
///     produce       Write the word: given its grammar, write the verb
///     derived       Derived nouns: the doer, the done-to, the act
///     fromMeaning   Match the meaning: an English meaning, pick the verb
///
/// The raw values are saved with every answer, so a case can be renamed but its
/// raw value can't. The names students see (`identify` is "Break down the word") are
/// in the glossary, not here.
///
/// Used by: QuizPlan.
public enum QuizType: String, CaseIterable, Codable, Sendable {
    case identify, produce, derived, fromMeaning
}
