// One tip as the answer sheet takes it: the name of the row it answers, when it answers one, and its line.

/// One tip on the answer sheet: the name of the missed row it answers, and the
/// tip's line. The sheet draws the name in semibold above the line.
///
///     Voice    A ḍamma on the prefix means majhūl. Any other vowel means maʿrūf. يُكْتَبُ · يَكْتُبُ
///     (none)   a Write the word miss, whose tip answers the whole question
///
/// Used by: AnswerSheet and AnswerSheetDetails, which draw it; QuizModel.answerSheetTips(for:),
/// which words it for the quiz's sheet and History's question screen; AnswerSheetTests.
public struct AnswerSheetTip: Equatable, Sendable {
    /// The missed row's name, as the card and the line under the verdict name it:
    /// `Who the doer can be`. Nil on a question with one verdict, which has no rows.
    public let rowName: String?
    /// The rule, then its Arabic example.
    public let line: TipLine

    public init(rowName: String?, line: TipLine) {
        self.rowName = rowName
        self.line = line
    }
}
