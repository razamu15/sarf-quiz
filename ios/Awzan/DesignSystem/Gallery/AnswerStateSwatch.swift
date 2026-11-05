// A sample of one answer state on one surface, for checking AnswerState's looks by eye.

import SwiftUI

/// One answer in one state, drawn small: its fill, border, mark, word, strike and
/// text colours, with `she هِيَ` as the text. Not a component: the real option and
/// chip draw the same look at their own sizes.
///
/// CHOICE: its own file in Gallery/, so the bench and AnswerState's previews draw
/// the same swatch.
///
/// Used by: SharedPiecesBench, and AnswerState's previews through `table`.
struct AnswerStateSwatch: View {
    let state: AnswerState
    let surface: AnswerSurface

    @ScaledMetric(relativeTo: .footnote) private var markSize: CGFloat = 13

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        HStack(spacing: 6) {
            // An option's mark leads; a chip's trails.
            if surface == .option, let mark = state.mark { mark.image(size: markSize) }
            Text("she".bidiIsolated)
                .typeStyle(.label)
                // Each part keeps its one line; the grid makes room for the row.
                .fixedSize()
                .strikethrough(state.strikesEnglish)
                .foregroundStyle(state.englishInk(on: surface))
            if let word = state.word, let mark = state.mark {
                Text("· \(word)".bidiIsolated)
                    .typeStyle(.caption)
                    .fixedSize()
                    .foregroundStyle(mark.color)
            }
            if surface == .option { Spacer(minLength: 0) }
            Text("هِيَ".bidiIsolated)
                .typeStyle(.arabicLabel)
                .fixedSize()
                .foregroundStyle(state.arabicInk(on: surface))
            if surface == .chip, let mark = state.mark { mark.image(size: markSize) }
        }
        .padding(.horizontal, Midad.space2)
        .frame(minHeight: 34)
        .background(state.fill(on: surface), in: shape)
        .overlay(shape.strokeBorder(state.borderColor, style: state.borderStyle))
        .midadShadow(state.shadow(on: surface), in: shape)
    }

    private var radius: CGFloat {
        switch surface {
        case .option: Midad.radiusMd
        case .chip: Midad.radiusSm
        }
    }

    /// Every state on both surfaces, a row per state, named on the left.
    @MainActor static var table: some View {
        Grid(alignment: .leading, horizontalSpacing: 6, verticalSpacing: 6) {
            GridRow {
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                Text("option").typeStyle(.caption).foregroundStyle(Midad.inkMuted)
                Text("chip").typeStyle(.caption).foregroundStyle(Midad.inkMuted)
            }
            ForEach(AnswerState.allCases, id: \.self) { state in
                GridRow {
                    Text(String(describing: state))
                        .typeStyle(.caption)
                        .foregroundStyle(Midad.inkMuted)
                    AnswerStateSwatch(state: state, surface: .option)
                    AnswerStateSwatch(state: state, surface: .chip)
                }
            }
        }
    }
}
