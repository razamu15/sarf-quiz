// One option a question offers: what it stands for, which word it is, whether it is right, and any particle shown with it.

/// One option of a choice question, or one chip of a parse row, as it was
/// offered.
///
///     she  هِيَ          pronounSlot(.p3fs)   right
///     لَنْ تُنْصَرَ       word("تُنْصَرَ")      right    particle لَنْ    made from present passive manṣūb, she
///     تُنْصَرُ           word("تُنْصَرُ")      wrong                   made from present passive marfūʿ, she
///
/// Only SarfQuiz makes one.
///
/// Used by: Response.choice, AxisRow, the answer sheets, Results' "You said",
/// the distractor profile.
public struct AnswerOption: Hashable, Sendable, Codable {
    public let key: OptionKey

    // CHOICE: a word option keeps the cell or derived noun it was made from, so
    // which distractor was picked can be read without the lexicon.
    /// The word a word option is, as keys: the cell or derived noun it was made
    /// from. Nil on a chip, whose key already says what it is.
    /// A spelling two cells share names the one it was made from.
    public let wordSpec: WordSpec?

    // CHOICE: rightness is a fact of each option, not a list of right keys beside
    // the options, so a right answer is always one that was offered.
    /// A right answer to the question, whether or not it was picked.
    public let isCorrect: Bool

    // CHOICE: kept apart from the word, as the text shown, not a typed particle id.
    /// The particle printed before a governed verb in a meaning option, لَنْ or
    /// لَمْ, as shown. It is kept apart from the word so the screen can colour it
    /// once the answer is in. Nil when nothing governs the word.
    public let governingParticle: String?

    init(key: OptionKey, wordSpec: WordSpec?, isCorrect: Bool, governingParticle: String?) {
        self.key = key
        self.wordSpec = wordSpec
        self.isCorrect = isCorrect
        self.governingParticle = governingParticle
    }
}
