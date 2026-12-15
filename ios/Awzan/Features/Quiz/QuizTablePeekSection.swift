// The Full table peek over the quiz, from what its model holds.

import SwiftUI

/// The table, with the quiz's words for its note and its heads.
///
/// Used by: QuizPopUpLayer, for the answer sheet's Full table; QuizWhySection, for an Explain
/// card's See the full table; ResultsMissPopUp, the same over Results.
struct QuizTablePeekSection: View {
    let peek: QuizPeekModel
    let labelling: ParadigmGridLabelling
    /// `Back to the question`, or `Back to the mistake` from an Explain card.
    let backLabel: String
    /// The quiz, or the Explain card it was opened from.
    let ground: FullTablePeekGround
    /// What the screen does once the table has gone back down.
    let goBack: () -> Void

    var body: some View {
        FullTablePeek(citation: peek.citation, chartLabel: peek.chartLabel, note: peek.note.map(QuizCopy.fullTableNote),
                      layout: peek.layout, cells: peek.cells, columnHeads: QuizCopy.peekColumnHeads,
                      rowHeads: QuizCopy.peekRowHeads, labelling: labelling, backLabel: backLabel, over: ground,
                      onBack: goBack)
    }
}
