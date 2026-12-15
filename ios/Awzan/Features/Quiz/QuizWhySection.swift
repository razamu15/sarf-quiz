// One missed parse row's Explain card over the quiz, as the model words it, and the full table over the card.

import SwiftUI

/// The Explain card of one missed row, over the whole quiz: the row's name, You picked and
/// It is with their chips and words, or why the pick has none, the tip, and Got it. With
/// nothing picked wrong, the row's right answers, found and missed, in place of the two.
///
///     Voice · You picked maʿrūf يَكْتُبُ · It is majhūl يُكْتَبُ · the prefix tip · Got it
///     Pronoun · Both are right … · she هِيَ تَنْصُرُ · you (m) أَنْتَ تَنْصُرُ · the هِيَ and أَنْتَ tip · Got it
///
/// A row about the pronoun has a second button, See the full table. While the table is up
/// the card is hidden under it, the table says the answer in one line and marks the row's
/// picks in its cells, and Back brings the card back.
///
/// Used by: QuizPopUpLayer, while an Explain card is open.
struct QuizWhySection: View {
    let explanation: QuizModel.RowExplanation
    /// The full table, once opened from this card; nil while it is closed.
    let table: QuizPeekModel?
    let fullTableLabelling: ParadigmGridLabelling
    /// What See the full table does: the screen opens the marked chart over the card.
    let openTable: (QuizModel.WhyCardTable) -> Void
    /// What the screen does once the table has gone back down.
    let goBackFromTheTable: () -> Void
    /// What Got it and a tap on the dimmed quiz do: the screen closes the card.
    let close: () -> Void

    /// Whether the table over the card is up, which hides the card; the table sets it as it
    /// rises and goes.
    @State private var isUnderTheTable = false

    var body: some View {
        ZStack {
            WhyCard(title: explanation.rowName, contents: explanation.contents, tip: explanation.tip,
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
