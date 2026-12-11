// One fact in the answer sheet's grid: its row's name, an Arabic word, and its English under it.

/// One fact the sheet's grid shows, as the caller words it: the name of the parse row it
/// answers, then its Arabic and its English. Any part can be nil: a fact with no Arabic
/// shows its English alone, and one that answers no row has no name over it.
///
///     AnswerSheetFact(label: "Iʿrāb", arabic: "مَرْفُوع", english: "marfūʿ")
///     AnswerSheetFact(label: nil, arabic: "اسْم فَاعِل", english: "doer noun")
///
/// Used by: AnswerSheetFacts, which holds them; AnswerSheetFactGrid, which draws them;
/// QuizModel.answerSheetFacts(of:doerRowName:), which makes them; and AnswerSheetTests.
public struct AnswerSheetFact: Equatable, Sendable {
    /// The parse row's name, as the card names it: `Iʿrāb`. Nil for a fact no row asks.
    public let label: String?
    public let arabic: String?
    public let english: String?

    public init(label: String?, arabic: String?, english: String?) {
        self.label = label
        self.arabic = arabic
        self.english = english
    }
}
