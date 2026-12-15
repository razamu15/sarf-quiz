// The pop-up a miss card's line opens over Results: the quiz's Explain card for that mistake, and the full table over it.

import SwiftUI

// FUTURE FIX, one Explain pop-up: this draws the card and the table over it as
// QuizWhySection does, which takes the quiz's RowExplanation and so only a parse row.
// Once QuizWhySection takes a title, contents, tip and chart, Results can use it and
// this file goes.
// CHOICE: every pop-up with a chart has See the full table, not only a row about the
// pronoun as in the quiz: on Results it is the only way into the table.
/// One mistake's Explain card over the dimmed Results: its title, what was given beside
/// what is right, the tip, See the full table when the word sits in a chart, and Got it.
/// While the table is up the card is a strip over it, or hidden where the two don't fit,
/// and Back to the mistake brings it back.
///
///     Form · You picked Form II · It is Form I · the tip · [See the full table] [Got it]
///
/// Used by: the Results screen, while a miss's line is open.
struct ResultsMissPopUp: View {
    let explanation: ResultsModel.MissExplanation
    /// The miss's chart; nil for a derived noun, which sits in none.
    let chart: QuizModel.FullTableChart?
    /// The full table, once opened from this card; nil while it is closed.
    let table: QuizPeekModel?
    let fullTableLabelling: ParadigmGridLabelling
    /// What See the full table does: the screen opens the chart over the card.
    let openTable: (QuizModel.FullTableChart) -> Void
    /// What the screen does once the table has gone back down.
    let goBackFromTheTable: () -> Void
    /// What Got it and a tap on the dimmed screen do: the screen closes the card.
    let close: () -> Void

    /// The card's size, as the table over it asks.
    @State private var cardSize = WhyCardSize.full
    /// The strip's height; nil until the card is first laid out.
    @State private var stripHeight: CGFloat?

    var body: some View {
        ZStack {
            WhyCard(title: explanation.title, contents: explanation.contents, tip: explanation.tip,
                    openTable: chart.map { chart in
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
