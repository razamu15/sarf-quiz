// What the answer sheet says about the word: the word itself, its pronoun in parts, where it comes from, its facts in a grid, and notes.

/// The sheet's account of the word, as the caller words it.
///
///     word           يُقَدِّمَانِ
///     pronounParts   masculine · dual · 3rd person       (one for each pronoun the word is)
///     source         root ق د م · verb قَدَّمَ يُقَدِّمُ · Form II
///     grid           Tense مُضَارِع present · Voice مَعْرُوف maʿrūf · Iʿrāb مَرْفُوع marfūʿ
///     notes          As in لَنْ يُقَدِّمَا — لَنْ makes it manṣūb.
///
/// Used by: AnswerSheet, which holds them; AnswerSheetDetails and AnswerSheetWordBlock, which draw them;
/// QuizModel.AnswerSheetContent and HistoryQuestionModel, which carry them; and
/// AnswerSheetTests.
public struct AnswerSheetFacts: Equatable, Sendable {
    /// The word, drawn large.
    public let word: String
    /// Each pronoun the word is, in parts, drawn under the word. Empty when the word
    /// has no pronoun, as a derived noun, or its parts are not known.
    public let pronounParts: [AnswerSheetPronounParts]
    /// The word's root and verb, drawn beside the word.
    public let source: AnswerSheetWordSource
    /// The facts, in the order they read, left to right and line by line.
    public let grid: [AnswerSheetFact]
    /// Sentences with Arabic in them, drawn small under the grid.
    public let notes: [String]

    public init(word: String, pronounParts: [AnswerSheetPronounParts], source: AnswerSheetWordSource,
                grid: [AnswerSheetFact], notes: [String]) {
        self.word = word
        self.pronounParts = pronounParts
        self.source = source
        self.grid = grid
        self.notes = notes
    }
}
