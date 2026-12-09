// Results' By question: each question kind the session judged, by its label, with a meter and right over answered.

import SarfQuiz
import SwiftUI

/// Accuracy per question kind, worst first, as the model orders it: each row
/// the kind's label, a meter, and right over answered. A parse card counts once
/// in each of its rows.
///
///     By question
///     Pronoun               ▬▬▬▭▭   3/5
///     Tense                 ▬▬▬▬▬   5/5
///
/// Used by: the Results screen, under the misses.
struct ResultsByQuestionSection: View {
    let rows: [CategoryAccuracy]
    /// A row's name, as the model words it.
    let rowName: (CategoryAccuracy) -> String

    // CHOICE: fixed columns at the design's widths, which no spacing token holds,
    // so every row's meter starts at the same place.
    /// The meter's column and the count's.
    private static let meterWidth: CGFloat = 54
    private static let countWidth: CGFloat = 34

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            SectionLabel(ResultsCopy.byQuestion)
            VStack(alignment: .leading, spacing: Midad.space2) {
                ForEach(rows, id: \.judgementCategory) { row in
                    HStack(spacing: Midad.space3) {
                        Text(rowName(row).bidiIsolated)
                            .typeStyle(.body)
                            .foregroundStyle(Midad.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Meter(Double(row.accuracy.correct) / Double(row.accuracy.answered), weight: .heavy)
                            .frame(width: Self.meterWidth)
                        Text(ResultsModel.rowCount(row.accuracy))
                            .typeStyle(.caption)
                            .monospacedDigit()
                            .foregroundStyle(Midad.inkMuted)
                            .frame(minWidth: Self.countWidth, alignment: .trailing)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }
}
