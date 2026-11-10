// Results' misses: the heading that counts them, and a card for each, in the order asked.

import SwiftUI

/// The words to look at again, first on the screen: the heading counts the
/// cards, and each wrong answer has one, in the order asked. The screen leaves
/// the section out when nothing was missed.
///
///     Two to look at again
///     [شَرِبَتْ card]
///     [يَظْهَرُ card]
///
/// Used by: the Results screen, under the score.
struct ResultsMissesSection: View {
    /// `Two to look at again`.
    let heading: String
    let misses: [ResultsModel.Miss]
    /// What a card's *See the table* does: open the peek on its chart.
    let seeTheTable: (QuizModel.FullTableChart) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            SectionLabel(heading)
            // The same question missed twice the same way is two cards, so each is told by its place.
            ForEach(Array(misses.enumerated()), id: \.offset) { _, miss in
                ResultsMissCard(miss: miss, seeTheTable: seeTheTable)
            }
        }
    }
}
