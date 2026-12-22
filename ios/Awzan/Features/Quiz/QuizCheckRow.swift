// The foot of a question still being answered: Quit, and Check beside it.

import SwiftUI

/// Quit at the left, and Check taking the rest under the thumb. A one-pick question
/// has no Check, so Quit stands alone.
///
///     [ Quit ][=========== Check ===========]
///
/// Used by: the Quiz screen's dock, until the question is checked.
struct QuizCheckRow: View {
    let checkButton: QuizModel.CheckButton
    let check: () -> Void
    /// What the bar's ✕ does.
    let quit: () -> Void

    var body: some View {
        FootActionRow(side: AnswerSheetButton(QuizCopy.quit, action: quit)) {
            switch checkButton {
            case .hidden:
                EmptyView()
            case .disabled:
                button.disabled(true)
            case .enabled:
                button
            }
        }
        .padding(.horizontal, Midad.space4)
        .padding(.vertical, Midad.space2)
        .background(Midad.ground)
    }

    private var button: some View {
        Button(QuizCopy.check, action: check)
            .buttonStyle(.midadPrimary)
            .quizGuideAnchor(.checkButton)
    }
}
