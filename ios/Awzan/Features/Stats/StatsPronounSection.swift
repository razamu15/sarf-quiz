// The stats segment's pronoun chart: how often the doer was read right, by the pronoun it really was.

import SwiftUI

/// The doer row by pronoun, as a conjugation table: each pronoun tinted by how often its
/// doer was read right, or a line saying how the chart fills in.
///
///     By pronoun                   % right, by pronoun
///              plural   dual    singular
///     3rd m    هُمْ 83%  هُمَا 71%  هُوَ 88%
///
/// Used by: StatsSegment.
struct StatsPronounSection: View {
    /// The section's heading, worded with the word on the doer's row.
    let heading: String
    let rows: [PronounChart.Row]
    /// How the chart fills in, while no doer row has an answer.
    let emptyLine: String?
    /// How many doer rows were left out for holding a pronoun this version doesn't know.
    let unknownLine: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            SectionLabel(heading, note: StatsWording.pronounHeadingDetail)
            VStack(alignment: .leading, spacing: Midad.space3) {
                if emptyLine == nil {
                    PronounChart(numberHeads: [StatsWording.singular, StatsWording.dual, StatsWording.plural],
                                 rows: rows, key: StatsWording.accuracyKey)
                }
                Hint(emptyLine)
                Hint(unknownLine)
            }
        }
    }
}
