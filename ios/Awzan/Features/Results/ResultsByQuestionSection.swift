// Results' By question: each question kind the session judged, by its label, with a meter and right over answered.

import SarfQuiz
import SwiftUI

/// Accuracy per question kind, worst first, as the model orders it: each row
/// the kind's label, a bar, and right over answered. A parse card counts once
/// in each of its rows. The labels share a column as wide as the longest, and the
/// bars fill what is left, so every bar starts and ends at the same place.
///
///     By question
///     Pronoun   ▬▬▬▬▬▬▬▬▭▭▭▭▭   3/5
///     Tense     ▬▬▬▬▬▬▬▬▬▬▬▬▬   5/5
///
/// Used by: the Results screen, under its head.
struct ResultsByQuestionSection: View {
    let rows: [CategoryAccuracy]
    /// A row's name, as the model words it.
    let rowName: (CategoryAccuracy) -> String

    // CHOICE: the count's column is the design's width, which no spacing token holds,
    // so a two-digit count doesn't move its bar.
    /// The count's column.
    private static let countWidth: CGFloat = 34

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            SectionLabel(ResultsCopy.byQuestion)
            Grid(alignment: .leading, horizontalSpacing: Midad.space3, verticalSpacing: Midad.space2) {
                ForEach(rows, id: \.judgementCategory) { row in
                    GridRow {
                        Text(rowName(row).bidiIsolated)
                            .typeStyle(.body)
                            .foregroundStyle(Midad.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Meter(row.accuracy.share, weight: .heavy)
                            .frame(maxWidth: .infinity)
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
