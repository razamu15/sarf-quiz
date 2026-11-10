// A stand-in for Results inside the quiz cover: the score and Done, until the Results screen replaces it.

import SarfQuiz
import SwiftUI

// CHOICE: its two words live here, not in QuizCopy, so replacing it takes them too.
/// Results' stand-in: the words right out of the words answered, and Done, which
/// closes the cover.
///
///     7 / 10
///     [ Done ]
///
/// Used by: QuizCoverScreen, on the cover's Results page.
struct ResultsPagePlaceholder: View {
    let score: QuizScore
    /// The quiz cover's close.
    let done: @MainActor () -> Void

    var body: some View {
        VStack(spacing: Midad.space6) {
            Spacer()
            Text(verbatim: "\(score.correct) / \(score.answered)")
                .typeStyle(.screenTitle)
                .monospacedDigit()
                .foregroundStyle(Midad.ink)
            Spacer()
            Button("Done") { done() }
                .buttonStyle(.midadPrimary)
        }
        .padding(Midad.space4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Midad.ground)
    }
}
