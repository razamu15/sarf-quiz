// The question in one sentence, as a heading above the prompt card.

import SwiftUI

/// The ask, as a left-aligned heading above the card.
///
///     Break down this word
///
/// Used by: the Quiz screen, until the question is answered; HistoryQuestionContent.
struct QuizAskSection: View {
    let sentence: String

    var body: some View {
        // CHOICE: `screenTitle` (serif 30/36, weight 500), the nearest style; the design sets the
        // heading at serif 24/30, weight 500.
        Text(sentence)
            .typeStyle(.screenTitle)
            .foregroundStyle(Midad.ink)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}
