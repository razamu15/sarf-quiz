// What the answer sheet says about the word: the word itself, where it comes from, its facts in one line, and notes.

/// The sheet's account of the word, as the caller words it.
///
///     word      تَكْتُبُ
///     source    from كَتَبَ يَكْتُبُ · Form I
///     line      مُضَارِع present · مَعْرُوف maʿrūf · مَرْفُوع marfūʿ · هِيَ she
///     notes     It follows نَصَرَ يَنْصُرُ, fatḥa / ḍamma.
///
/// Used by: AnswerSheet, which holds them; AnswerSheetDetails, which draws them;
/// QuizModel.AnswerSheetContent and HistoryQuestionModel, which carry them; and
/// AnswerSheetTests.
public struct AnswerSheetFacts: Equatable, Sendable {
    /// The word, drawn large.
    public let word: String
    /// A short sentence, with its Arabic in it, saying which verb the word is from.
    public let source: String
    /// The facts, in the order they read, first on the right.
    public let line: [AnswerSheetFact]
    /// Sentences with Arabic in them, drawn small under the line.
    public let notes: [String]

    public init(word: String, source: String, line: [AnswerSheetFact], notes: [String]) {
        self.word = word
        self.source = source
        self.line = line
        self.notes = notes
    }
}
