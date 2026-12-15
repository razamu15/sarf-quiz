// Results' score line: the words right over the words answered, with the setup that produced it beside it.

import SwiftUI

/// The score as a plain fraction in tabular figures, and the setup beside it,
/// muted. A fact, not a trophy: no ring, no percentage. A quiz that was quit says so
/// on a muted line under it.
///
///     2 / 4  Sound verbs · Break down the word
///     You stopped after 4 of 10.
///
/// Used by: the Results screen, under its title.
struct ResultsScoreSection: View {
    /// `2 / 4`.
    let scoreFraction: String
    /// `Sound verbs · Break down the word`.
    let setupLabel: String
    /// `You stopped after 4 of 10.`, or nil for a quiz that was finished.
    let stoppedEarlyLine: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            scoreLine
            if let stoppedEarlyLine {
                Text(stoppedEarlyLine)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// The fraction, and the setup beside it.
    private var scoreLine: some View {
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
    }
}
