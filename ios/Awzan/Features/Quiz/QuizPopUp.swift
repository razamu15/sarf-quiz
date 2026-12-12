// What is open over the question: a missed row's Explain card, that card with the full table over it, or the table alone.

import SarfQuiz

/// The one thing open over the quiz.
///
///     Explain on Pronoun, then See the full table, then Back
///     whyCard(doer)  →  tableOverWhyCard(doer, peek)  →  whyCard(doer)
///
///     Full table on the answer sheet, then Back
///     table(peek)  →  nil
///
/// Used by: the Quiz screen, which keeps it, nil when nothing is open; QuizPopUpLayer, which
/// draws it; QuizPopUpTests.
enum QuizPopUp {
    case whyCard(ParseAxis)
    /// The table, opened from a row's card, which is still up.
    case tableOverWhyCard(ParseAxis, QuizPeekModel)
    /// The table, opened from the answer sheet.
    case table(QuizPeekModel)

    /// The row whose Explain card is open, under the table or not; nil for the table alone.
    ///
    /// Used by: QuizPopUpLayer, to fade a card in and out.
    var whyAxis: ParseAxis? {
        switch self {
        case .whyCard(let axis), .tableOverWhyCard(let axis, _): axis
        case .table:                                             nil
        }
    }

    /// The table over a row's card; nil with no table, and for the table alone.
    ///
    /// Used by: QuizPopUpLayer, for the card to draw over itself.
    var tableOverTheCard: QuizPeekModel? {
        switch self {
        case .tableOverWhyCard(_, let peek): peek
        case .whyCard, .table:               nil
        }
    }

    /// What is left once the table has gone back down: the card it was opened from, or
    /// nothing.
    ///
    /// Used by: QuizPopUpLayer, for the table's Back.
    var withoutTheTable: QuizPopUp? {
        switch self {
        case .whyCard(let axis), .tableOverWhyCard(let axis, _): .whyCard(axis)
        case .table:                                             nil
        }
    }
}
