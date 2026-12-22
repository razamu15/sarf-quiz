// What the student has looked at since a question was checked.

import SarfQuiz

/// Whether the student has looked at one question's mistakes: by opening the answer sheet,
/// or by opening every missed row's Explain card.
///
/// Used by: the Quiz screen, for which of the sheet's buttons is gold.
struct QuizSeenMistakes {
    /// Whether the sheet has been opened on this question.
    var hasOpenedTheSheet = false
    /// The missed rows whose Explain card has been opened on this question.
    var openedRows: Set<ParseAxis> = []

    /// Whether everything there is to look at has been seen; `explained` are the rows with an Explain card.
    ///
    /// Used by: the Quiz screen's dock.
    func isEverything(explained: Set<ParseAxis>) -> Bool {
        hasOpenedTheSheet || (!explained.isEmpty && openedRows.isSuperset(of: explained))
    }
}
