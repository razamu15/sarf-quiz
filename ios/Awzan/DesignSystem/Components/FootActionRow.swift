// The row at the foot of a running quiz: an outlined button at the left, and the main button taking the rest.

import SwiftUI

/// A row of an optional outlined button and the screen's main button, which fills what
/// the first leaves. With no main button, the outlined one stands alone at the left; with
/// no outlined one, the main button has the row.
///
///     [ Quit ][=========== Check ===========]
///     [ Continue ][====== See 3 mistakes ======]
///     [ Quit ]
///
/// At the accessibility text sizes the two don't fit side by side, so the outlined button
/// goes under the main one, both the width of the row.
///
/// CHOICE: one row for every foot in a quiz, so they cannot drift apart.
///
/// Used by: QuizCheckRow, and AnswerSheet's foot; FootActionRowTests.
public struct FootActionRow<Main: View>: View {
    private let side: AnswerSheetButton?
    private let main: Main

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// - Parameters:
    ///   - side: the outlined button; nil draws none.
    ///   - main: the screen's main button, in the primary style so it fills the row; an
    ///     `EmptyView` leaves the outlined one alone.
    public init(side: AnswerSheetButton?, @ViewBuilder main: () -> Main) {
        self.side = side
        self.main = main()
    }

    public var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(spacing: Midad.space2) {
                main
                if let side {
                    Button(side.label, action: side.action)
                        .buttonStyle(.midadSecondary)
                }
            }
        } else {
            HStack(spacing: Midad.space3) {
                if let side {
                    Button(side.label, action: side.action)
                        .buttonStyle(.midadSecondaryNarrow)
                }
                main
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Previews

@MainActor private func footRowSamples() -> some View {
    VStack(spacing: Midad.space4) {
        FootActionRow(side: AnswerSheetButton("Quit") {}) {
            Button("Check") {}.buttonStyle(.midadPrimary).disabled(true)
        }
        FootActionRow(side: AnswerSheetButton("Continue") {}) {
            Button("See 3 mistakes") {}.buttonStyle(.midadPrimary)
        }
        FootActionRow(side: AnswerSheetButton("Quit") {}) { EmptyView() }
        FootActionRow(side: nil) {
            Button("Continue") {}.buttonStyle(.midadPrimary)
        }
    }
    .frame(width: 340)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("FootActionRow · every case", traits: .sizeThatFitsLayout) { footRowSamples() }

#Preview("FootActionRow · Night", traits: .sizeThatFitsLayout) {
    footRowSamples().preferredColorScheme(.dark)
}

#Preview("FootActionRow · largest text", traits: .sizeThatFitsLayout) {
    footRowSamples().environment(\.dynamicTypeSize, .accessibility5)
}
