// The small Explain button in a missed parse row's head, beside its ✕.

import SwiftUI

/// A small capsule with a lightbulb and the word, outlined and lettered in
/// `selectLine`, that opens the row's Explain card.
///
///     Voice                                  (💡 Explain) ✕
///
/// CHOICE: 28pt high, as the design draws it, so the row's head keeps its height; its
/// tap area reaches 8pt past it on every side.
///
/// Used by: AxisGroup, in a row's head when it is given one.
struct AxisGroupWhyButton: View {
    let button: AnswerSheetButton

    @ScaledMetric(relativeTo: .footnote) private var lightbulbSize: CGFloat = 14
    @ScaledMetric(relativeTo: .footnote) private var height: CGFloat = 28

    var body: some View {
        Button(action: button.action) {
            HStack(spacing: Midad.space1) {
                Image(systemName: "lightbulb")
                    .font(.system(size: lightbulbSize, weight: .semibold))
                    .accessibilityHidden(true)
                Text(button.label.bidiIsolated)
                    .typeStyle(.label)
            }
            .foregroundStyle(Midad.selectLine)
            .padding(.leading, Midad.space2)
            .padding(.trailing, Midad.space3)
            .frame(minHeight: height)
            .background(Midad.raised, in: Capsule())
            .overlay(Capsule().strokeBorder(Midad.selectLine, lineWidth: 1.5))
            .contentShape(Rectangle().inset(by: -Midad.space2))
        }
        .buttonStyle(.plain)
        .fixedSize()
    }
}
