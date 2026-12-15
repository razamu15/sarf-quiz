// What an Explain card holds between its title and its tip: two columns, or one list of the right answers.

/// The two kinds of Explain card, by what was picked in the row.
///
///     pickedAgainstRight   maʿrūf picked for يُكْتَبُ: You picked beside It is
///     rightAnswers         she alone picked for تَنْصُرُ: “Both are right. You found one of the two.”,
///                          then she and you (m), each with its word
///
/// Used by: WhyCard, which draws it; QuizModel.RowExplanation, which carries it.
public enum WhyCardContents: Equatable, Sendable {
    /// A wrong chip was picked: what was picked in one column and what is right in the other.
    ///
    /// - `pickedHead`, `picked`: `You picked` or `It would be`, and the wrong chips picked.
    /// - `rightHead`, `right`: `It is` or `Both are right`, and the right chips.
    /// - `words`: what the pick makes, or why it makes none, and the card's word; nil draws none.
    case pickedAgainstRight(pickedHead: String, picked: [ChipLabel], rightHead: String, right: [ChipLabel],
                            words: WhyCardWords?)
    /// Every pick was right and some right chips were left out: a line that says so, under
    /// the title, and every right answer.
    case rightAnswers(found: String, answers: [WhyCardRightAnswer])
}
