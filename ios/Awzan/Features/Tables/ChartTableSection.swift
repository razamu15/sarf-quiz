// The table: one row for each pronoun.

import SwiftUI

/// The chart's words, in the order of a sarf chart, once "View the table" has
/// been pressed. Nothing before that.
///
/// Used by: the Tables screen.
struct ChartTableSection: View {
    let model: TablesModel

    var body: some View {
        if case .open(_, let rows)? = model.chart {
            ParadigmList(rows.map(\.paradigmRow))
        }
    }
}

#if DEBUG
#Preview("ChartTableSection · past, command", traits: .sizeThatFitsLayout) {
    VStack(spacing: Midad.space6) {
        ChartTableSection(model: .preview(showing: "نصر", tableOpen: true))
        ChartTableSection(model: .preview(showing: "نصر", tense: .amr, tableOpen: true))
    }
    .padding(Midad.space4)
    .background(Midad.ground)
}
#endif
