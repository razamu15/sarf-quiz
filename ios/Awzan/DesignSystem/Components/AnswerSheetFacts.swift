// What the answer sheet says about the word: the word itself, where it comes from, its facts in a grid, and notes.

/// The sheet's account of the word, as the caller words it.
///
///     word          يُقَدِّمَانِ
///     sourceLines   Root ق د م · Verb قَدَّمَ يُقَدِّمُ · Form II · Form I قَدُمَ يَقْدُمُ · “to be old / ancient”
///     grid          Tense مُضَارِع present · Iʿrāb مَرْفُوع marfūʿ · Voice مَعْرُوف maʿrūf · Pronoun هُمَا they two (m)
///     notes         Form II (tafʿīl) takes no bāb.
///
/// Used by: AnswerSheet, which holds them; AnswerSheetDetails, which draws them;
/// QuizModel.AnswerSheetContent and HistoryQuestionModel, which carry them; and
/// AnswerSheetTests.
public struct AnswerSheetFacts: Equatable, Sendable {
    /// The word, drawn large.
    public let word: String
    /// The labelled lines under the word, in the order they read: its root when it is
    /// known, its verb, and its root's Form I verb when it has one.
    public let sourceLines: [AnswerSheetSourceLine]
    /// The facts, in the order they read, left to right and line by line.
    public let grid: [AnswerSheetFact]
    /// Sentences with Arabic in them, drawn small under the grid.
    public let notes: [String]

    public init(word: String, sourceLines: [AnswerSheetSourceLine], grid: [AnswerSheetFact], notes: [String]) {
        self.word = word
        self.sourceLines = sourceLines
        self.grid = grid
        self.notes = notes
    }
}
