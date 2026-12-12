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
/// the card is a strip over it, or hidden where the two don't fit, and Back brings it back.
///
/// Used by: QuizPopUpLayer, while an Explain card is open.
struct QuizWhySection: View {
    let explanation: QuizModel.RowExplanation
    /// The full table, once opened from this card; nil while it is closed.
    let table: QuizPeekModel?
    let fullTableLabelling: ParadigmGridLabelling
    /// What See the full table does: the screen opens the chart over the card.
    let openTable: (QuizModel.FullTableChart) -> Void
    /// What the screen does once the table has gone back down.
    let goBackFromTheTable: () -> Void
    /// What Got it and a tap on the dimmed quiz do: the screen closes the card.
    let close: () -> Void

    /// The card's size, as the table over it asks.
    @State private var cardSize = WhyCardSize.full
    /// The strip's height; nil until the card is first laid out.
    @State private var stripHeight: CGFloat?

    var body: some View {
        ZStack {
            WhyCard(title: explanation.rowName, contents: explanation.contents, tip: explanation.tip,
                    openTable: explanation.fullTable.map { chart in
                        AnswerSheetButton(QuizCopy.seeTheFullTable) { openTable(chart) }
                    },
                    close: AnswerSheetButton(QuizCopy.gotIt, action: close),
                    size: cardSize, measuredStrip: { stripHeight = $0 })
            if let table {
                QuizTablePeekSection(peek: table, labelling: fullTableLabelling, backLabel: QuizCopy.backToTheMistake,
                                     ground: .whyCard(stripHeight: stripHeight, resize: { cardSize = $0 }),
                                     goBack: goBackFromTheTable)
            }
        }
    }
}
