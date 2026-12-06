// The full-width layer behind a comparison row: its tint, its bottom hairline and its one accessibility element.

import SwiftUI

/// A rectangle as wide and tall as the row. A row that differs fills it with the tint; the
/// bottom hairline separates rows. When it has a spoken label it is the row's single
/// VoiceOver element, so its focus box is the whole row.
///
/// Used by: ComparisonTable, as the first cell of the heading row and of every row.
struct ComparisonRowDecor: View {
    private let tint: Color?
    private let hasRule: Bool
    private let spokenLabel: String?

    /// - Parameters:
    ///   - tint: the row's fill, or nil for none.
    ///   - hasRule: whether the hairline is drawn under the row.
    ///   - spokenLabel: what VoiceOver reads for the row; nil for the heading row, which
    ///     is left to its own texts.
    init(tint: Color?, hasRule: Bool, spokenLabel: String?) {
        self.tint = tint
        self.hasRule = hasRule
        self.spokenLabel = spokenLabel
    }

    var body: some View {
        Rectangle()
            .fill(tint ?? .clear)
            .overlay(alignment: .bottom) {
                if hasRule { Rectangle().fill(Midad.line).frame(height: 1) }
            }
            .modifier(RowElement(spokenLabel: spokenLabel))
    }

    private struct RowElement: ViewModifier {
        let spokenLabel: String?

        @ViewBuilder func body(content: Content) -> some View {
            if let spokenLabel {
                content.accessibilityElement(children: .ignore).accessibilityLabel(spokenLabel)
            } else {
                content.accessibilityHidden(true)
            }
        }
    }
}
