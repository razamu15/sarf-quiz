// The question in one sentence under the prompt card, and how to answer it.

import SwiftUI

/// The ask, as a headline under the card, and its hint on a quieter line under it.
///
///     Parse this word
///     Answer every row.
///
/// Used by: the Quiz screen, until the question is answered.
struct QuizAskSection: View {
    let ask: QuizModel.Ask

    var body: some View {
        VStack(spacing: 0) {
            Text(ask.sentence)
                .typeStyle(.headline)
                .foregroundStyle(Midad.ink)
            if let hint = ask.hint {
                // CHOICE: `caption` (12/16), the nearest style; the design sets the hint at 13/18.
                Text(hint)
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
