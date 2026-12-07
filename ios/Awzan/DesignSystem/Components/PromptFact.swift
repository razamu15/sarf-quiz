// One named fact of the word a prompt card asks for: its name, then its value in English and Arabic.

/// One row of a prompt card's fact list: what the fact is, and its value, English
/// first, then an optional Arabic half.
///
///     Tense   present  مُضَارِع
///     Form    I
///
/// Used by: PromptCardContent's `spec`, which PromptFactList draws; QuizSpecPrompt.facts,
/// which makes them; PromptCardTests, PromptFactListTests, QuizSpecPromptTests and
/// QuizPromptSectionTests; and the gallery's QuizComponentsBench.
public struct PromptFact: Equatable, Sendable {
    /// What the fact is: `Tense`.
    public let label: String
    /// Its value in English: `present`.
    public let english: String
    /// Its value in Arabic, if it has one: `مُضَارِع`.
    public let arabic: String?

    public init(_ label: String, english: String, arabic: String?) {
        self.label = label
        self.english = english
        self.arabic = arabic
    }
}
