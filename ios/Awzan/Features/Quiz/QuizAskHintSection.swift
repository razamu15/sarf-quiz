// How to answer the question, in a quiet centred line under the prompt card.

import SwiftUI

/// The hint, in `inkMuted` body text under the card.
///
///     Pick an answer in every row, then tap Check.
///
/// Used by: the Quiz screen, until the question is answered.
struct QuizAskHintSection: View {
    let hint: String

    var body: some View {
        Text(hint)
            .typeStyle(.body)
            .foregroundStyle(Midad.inkMuted)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }
}
