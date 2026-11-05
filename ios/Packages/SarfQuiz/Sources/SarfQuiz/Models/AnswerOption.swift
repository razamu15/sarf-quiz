// One option a question offers: what it stands for, whether it is right, and any particle shown with it.

/// One option of a choice question, or one chip of a parse row, as it was
/// offered.
///
///     she  هِيَ          pronounSlot(.p3fs)   right
///     لَنْ تُنْصَرَ       word("تُنْصَرَ")      right    particle لَنْ
///     تُنْصَرُ           word("تُنْصَرُ")      wrong
///
/// Only SarfQuiz makes one.
///
/// Used by: Response.choice, AxisRow, the answer sheets, Results' "You said".
public struct AnswerOption: Hashable, Sendable, Codable {
    public let key: OptionKey

    /// A right answer to the question, whether or not it was picked.
    public let isCorrect: Bool

    /// The particle printed before a governed verb in a meaning option, لَنْ or
    /// لَمْ, as shown. It is kept apart from the word so the screen can colour it
    /// once the answer is in. Nil when nothing governs the word.
    public let governingParticle: String?

    init(key: OptionKey, isCorrect: Bool, governingParticle: String?) {
        self.key = key
        self.isCorrect = isCorrect
        self.governingParticle = governingParticle
    }
}
