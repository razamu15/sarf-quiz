// The gold Explain button at the end of a missed parse row's head.

import SwiftUI

/// A small filled button in the main button's gold, with the word and an arrow, that opens
/// the row's Explain card.
///
///     Voice ✕                                [ Explain › ]
///
/// CHOICE: 28pt high, so the row's head keeps its height; its tap area reaches 8pt past it
/// on every side.
///
/// Used by: AxisGroup, in a row's head when it is given one.
struct AxisGroupWhyButton: View {
    let button: AnswerSheetButton

    @ScaledMetric(relativeTo: .footnote) private var arrowSize: CGFloat = 11
    @ScaledMetric(relativeTo: .footnote) private var height = Self.height

    /// The button's height before Dynamic Type, which every row's head keeps room for.
    ///
    /// Used by: the body; AxisGroup.
    static let height: CGFloat = 28

    var body: some View {
        Button(action: button.action) {
            HStack(spacing: Midad.space1) {
                Text(button.label.bidiIsolated)
                    .typeStyle(.label)
                Image(systemName: "chevron.right")
                    .font(.system(size: arrowSize, weight: .bold))
                    .accessibilityHidden(true)
            }
            .foregroundStyle(Midad.onAction)
            .padding(.leading, Midad.space3)
            .padding(.trailing, Midad.space2)
            .frame(minHeight: height)
            .background(Midad.action, in: RoundedRectangle(cornerRadius: Midad.radiusSm, style: .continuous))
            .contentShape(Rectangle().inset(by: -Midad.space2))
        }
        .buttonStyle(.plain)
        .fixedSize()
    }
}
