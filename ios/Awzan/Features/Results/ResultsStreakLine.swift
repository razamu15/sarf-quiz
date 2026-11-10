// Results' streak line: one muted line, not a badge, or nothing when there is no streak to tell.

import SwiftUI

/// The streak in one centred, muted line: no badge, no flame. Nil draws nothing.
///
///     Added to your streak — five days.
///
/// Used by: the Results screen, after the vocabulary.
struct ResultsStreakLine: View {
    /// The line, or nil when the streak couldn't be read or is 0.
    let line: String?

    var body: some View {
        if let line {
            Text(line)
                // FUTURE FIX, hint type style: the design sets the line at 13/18
                // regular, which no type token holds, so it borrows `caption`.
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkMuted)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
    }
}
