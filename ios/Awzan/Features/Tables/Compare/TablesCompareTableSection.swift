// The two charts side by side, once a comparison is open.

import SwiftUI

/// The left and right charts' words for each pronoun, with the differing letters
/// marked. Only the differing rows while that tick is on. Nothing when a chart is
/// missing: the bar's summary says why.
///
/// Used by: the Tables screen, while comparing.
struct TablesCompareTableSection: View {
    let model: TablesModel

    var body: some View {
        if let comparison = model.comparison, let compared = model.chartComparison {
            let rows = compared.shownRows(differingOnly: comparison.showsDifferingRowsOnly)
            if !rows.isEmpty {
                ComparisonTable(
                    leftHeading: compared.leftHeading,
                    rightHeading: compared.rightHeading,
                    rows: rows.map(\.comparisonRow),
                    absentWords: TablesCompareCopy.noWord)
            }
        }
    }
}

#if DEBUG
#Preview("TablesCompareTableSection · majhūl, amr", traits: .sizeThatFitsLayout) {
    VStack(spacing: Midad.space6) {
        TablesCompareTableSection(model: .preview(showing: "كتب", comparing: .init(voice: .majhul)))
        TablesCompareTableSection(model: .preview(showing: "كتب", tense: .mudari, mood: .jazm,
                                                  comparing: .init(tense: .amr)))
    }
    .padding(Midad.space4)
    .background(Midad.ground)
}
#endif
