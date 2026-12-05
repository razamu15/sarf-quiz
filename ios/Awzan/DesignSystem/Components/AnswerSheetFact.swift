// One fact on the answer sheet's line: an Arabic word with its English under it.

/// One fact the sheet's line shows, as the caller words it. Either half can be nil: a
/// fact with no Arabic shows its English alone.
///
///     AnswerSheetFact(arabic: "مَرْفُوع", english: "marfūʿ")
///
/// Used by: AnswerSheetFacts, which holds them; AnswerSheetDetails, which draws them;
/// QuizModel.answerSheetFacts(of:), which makes them; and AnswerSheetTests.
public struct AnswerSheetFact: Equatable, Sendable {
    public let arabic: String?
    public let english: String?

    public init(arabic: String?, english: String?) {
        self.arabic = arabic
        self.english = english
    }
}
