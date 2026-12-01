// The stats segment's weak spots: the weakest few rows by form, Drill these now for the weakest, and Reset weak spots.

import SarfQuiz
import SwiftUI

// CHOICE: Reset weak spots is drawn only while there is a weak spot: with none
// listed there is nothing for it to clear.
/// The weak spots as bars, weakest first, or how one appears; Drill these now,
/// which drills the weakest alone, with the line under it saying which, or why it
/// is off; and Reset weak spots, a secondary button of the same width.
///
///     Voice · Form VII   12 of 31 right   39%
///     [ Drill these now ]   Drills Voice · Form VII, the weakest.
///     [ Reset weak spots ]
///
/// Used by: StatsSegment.
struct StatsWeakSpotsSection: View {
    let bars: [AccuracyBar]
    /// How weak spots appear, while there are none.
    let emptyLine: String?
    /// How many answers were left out for holding a value this version doesn't know.
    let unknownLine: String?
    /// The date weak spots count from, once reset.
    let countingLine: String?
    /// Drill these now; nil while there is no weak spot.
    let drill: StatsModel.WorstSpotDrill?
    /// Under Drill these now: which spot it drills, or why it is off.
    let drillLine: String?
    let drillTheWorstSpot: () -> Void
    let askToReset: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            SectionLabel(StatsWording.weakSpotsHeading)
            VStack(alignment: .leading, spacing: Midad.space3) {
                if !bars.isEmpty {
                    AccuracyBarGroup(bars)
                }
                Hint(emptyLine)
                Hint(unknownLine)
                Hint(countingLine)
                if let drill {
                    Button(action: drillTheWorstSpot) {
                        HStack(spacing: Midad.space2) {
                            Text(StatsWording.drillTheseNow)
                            if drill == .starting {
                                ProgressView()
                            }
                        }
                    }
                    .buttonStyle(.midadPrimary)
                    .disabled(drill != .canStart)
                    Hint(drillLine)
                }
                if !bars.isEmpty {
                    // Set apart from Drill these now and its line, so it is not read as part of them.
                    Button(StatsWording.resetWeakSpots, action: askToReset)
                        .buttonStyle(.midadSecondary)
                        .padding(.top, Midad.space2)
                }
            }
        }
    }
}
