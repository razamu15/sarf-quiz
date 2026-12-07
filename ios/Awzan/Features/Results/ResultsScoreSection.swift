// Results' score line: the words right over the words answered, with the setup that produced it beside it.

import SwiftUI

/// The score as a plain fraction in tabular figures, and the setup beside it,
/// muted. A fact, not a trophy: no ring, no percentage.
///
///     2 / 4  Sound verbs · Break down the word
///
/// Used by: the Results screen, under its title.
struct ResultsScoreSection: View {
    /// `2 / 4`.
    let scoreFraction: String
    /// `Sound verbs · Break down the word`.
    let setupLabel: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Midad.space3) {
            Text(scoreFraction)
                .typeStyle(.numeral)
                .foregroundStyle(Midad.ink)
                .fixedSize()
            Text(setupLabel.bidiIsolated)
                .typeStyle(.body)
                .foregroundStyle(Midad.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
