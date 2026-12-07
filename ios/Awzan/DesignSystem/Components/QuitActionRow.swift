// The row at the foot of a running quiz: a Quit button at the left, and the main button taking the rest.

import SwiftUI

/// A row of an optional outlined Quit button and the screen's main button, which fills
/// what Quit leaves. With no main button, Quit stands alone at the left; with no Quit,
/// the main button has the row.
///
///     [ Quit ][=========== Check ===========]
///     [ Quit ]
///
/// CHOICE: one row for both places a quiz offers Quit, so the two cannot drift apart.
///
/// CHOICE: Quit is one optional value (its label and its action), so a row outside a
/// running quiz has none rather than a button that does nothing.
///
/// Used by: the Quiz screen's Check row, and AnswerSheet's Continue row.
public struct QuitActionRow<Main: View>: View {
    private let quit: AnswerSheetButton?
    private let main: Main

    /// - Parameters:
    ///   - quit: the Quit button; nil draws none.
    ///   - main: the screen's main button, in the primary style so it fills the row; an
    ///     `EmptyView` leaves Quit alone.
    public init(quit: AnswerSheetButton?, @ViewBuilder main: () -> Main) {
        self.quit = quit
        self.main = main()
    }

    public var body: some View {
        // FUTURE FIX, the row at the largest text: at the accessibility sizes Quit takes
        // so much of the row that the main button wraps mid-word ("Continu / e" on the
        // answer sheet). Stack Quit under the main button there, as AnswerSheetHead
        // stacks Full table, with a test of the rule.
        HStack(spacing: Midad.space3) {
            if let quit {
                Button(quit.label, action: quit.action)
                    .buttonStyle(.midadSecondaryNarrow)
            }
            main
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Previews

@MainActor private func quitRowSamples() -> some View {
    VStack(spacing: Midad.space4) {
        QuitActionRow(quit: AnswerSheetButton("Quit") {}) {
            Button("Check") {}.buttonStyle(.midadPrimary).disabled(true)
        }
        QuitActionRow(quit: AnswerSheetButton("Quit") {}) {
            Button("Continue") {}.buttonStyle(.midadPrimary)
        }
        QuitActionRow(quit: AnswerSheetButton("Quit") {}) { EmptyView() }
        QuitActionRow(quit: nil) {
            Button("Continue") {}.buttonStyle(.midadPrimary)
        }
    }
    .frame(width: 340)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("QuitActionRow · every case", traits: .sizeThatFitsLayout) { quitRowSamples() }

#Preview("QuitActionRow · Night", traits: .sizeThatFitsLayout) {
    quitRowSamples().preferredColorScheme(.dark)
}
