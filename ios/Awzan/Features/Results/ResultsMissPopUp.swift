// The pop-up a miss card's line opens over Results: the quiz's Explain card for that mistake, and the full table over it.

import SwiftUI

// FUTURE FIX, one Explain pop-up: this draws the card and the table over it as
// QuizWhySection does, which takes the quiz's RowExplanation and so only a parse row.
// Once QuizWhySection takes a title, contents, tip and table, Results can use it and
// this file goes.
/// One mistake's Explain card over the dimmed Results: its title, what was given beside
/// what is right, the tip, See the full table where the quiz's card has it, and Got it.
/// While the table is up the card is hidden under it, the table says the answer and marks
/// the picks, and Back to the mistake brings the card back.
///
///     Form · You picked Form II · It is Form I · the tip · [Got it]
///     Pronoun · You picked هُوَ · It is هُمَا (f) · the tip · [See the full table] [Got it]
///
/// Used by: the Results screen, while a miss's line is open.
struct ResultsMissPopUp: View {
    let explanation: ResultsModel.MissExplanation
    /// The full table, once opened from this card; nil while it is closed.
    let table: QuizPeekModel?
    let fullTableLabelling: ParadigmGridLabelling
    /// What See the full table does: the screen opens the marked chart over the card.
    let openTable: (QuizModel.WhyCardTable) -> Void
    /// What the screen does once the table has gone back down.
    let goBackFromTheTable: () -> Void
    /// What Got it and a tap on the dimmed screen do: the screen closes the card.
    let close: () -> Void

    /// Whether the table over the card is up, which hides the card; the table sets it as it
    /// rises and goes.
    @State private var isUnderTheTable = false

    var body: some View {
        ZStack {
            WhyCard(title: explanation.title, contents: explanation.contents, tip: explanation.tip,
                    openTable: explanation.table.map { table in
                        AnswerSheetButton(QuizCopy.seeTheFullTable) { openTable(table) }
                    },
                    close: AnswerSheetButton(QuizCopy.gotIt, action: close),
                    isUnderTheTable: isUnderTheTable)
            if let table, let answerLine = explanation.table?.answerLine {
                QuizTablePeekSection(peek: table, labelling: fullTableLabelling, backLabel: QuizCopy.backToTheMistake,
                                     ground: .whyCard(answerLine: answerLine, hideCard: { isUnderTheTable = $0 }),
                                     goBack: goBackFromTheTable)
            }
        }
    }
}
