// One pronoun of the answer sheet's word, said in parts: its gender, its number and its person.

/// The parts of one pronoun the sheet's word is, as the caller words them. A word
/// written the same for several pronouns has one of these for each.
///
///     هُمَا (m)   masculine · dual · 3rd person
///     أَنَا        singular · 1st person          (no gender of its own)
///
/// Used by: AnswerSheetFacts, which holds them; AnswerSheetWordBlock, which draws them
/// under the word; QuizModel.answerSheetFacts(of:doerRowName:), which makes them.
public struct AnswerSheetPronounParts: Equatable, Sendable {
    /// `masculine`; nil for a pronoun with no gender of its own.
    public let gender: String?
    /// `dual`
    public let number: String
    /// `3rd person`, or `3rd` where the caller needs the line short.
    public let person: String

    public init(gender: String?, number: String, person: String) {
        self.gender = gender
        self.number = number
        self.person = person
    }
}
