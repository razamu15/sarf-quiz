// The stats segment's weak spots: the map of every kind of question by form, Drill these now for the weakest, and the reset button.

import SarfQuiz
import SwiftUI

// CHOICE: the reset button is drawn only while there is a weak spot or a common
// mistake: with neither there is nothing for it to clear.
/// The map, each kind of question by form, tinted by how often it was right, or how
/// it fills in; Drill these now, which drills the weakest square alone, with the
/// line under it saying which, or why it is off; and the reset button, which clears
/// the common mistakes as well as the weak spots, a secondary button of the same width.
///
///     Where you're weak                  % right, by form
///              I   II  VII
///     Voice    58  74  41
///     [ Drill these now ]   Drills Voice · Form VII, the weakest.
///     [ Reset mistakes and weak spots ]
///
/// Used by: StatsSegment.
struct StatsWeakSpotsSection: View {
    let mapColumns: [String]
    /// Empty while nothing has an answer: only `emptyLine` is said.
    let mapRows: [AccuracyMap.Row]
    /// How the map fills in, while no square has enough answers.
    let emptyLine: String?
    /// How many answers were left out for holding a value this version doesn't know.
    let unknownLine: String?
    /// The date the map counts from, once reset.
    let countingLine: String?
    /// Drill these now; nil while there is no weak spot.
    let drill: StatsModel.WorstSpotDrill?
    /// Under Drill these now: which spot it drills, or why it is off.
    let drillLine: String?
    let drillTheWorstSpot: () -> Void
    /// Whether the reset button shows: there is a weak spot or a common mistake.
    let offersReset: Bool
    let askToReset: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            SectionLabel(StatsWording.weakSpotsHeading, note: StatsWording.mapHeadingDetail)
            VStack(alignment: .leading, spacing: Midad.space3) {
                if !mapRows.isEmpty {
                    AccuracyMap(columns: mapColumns, rows: mapRows, key: StatsWording.accuracyKey)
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
                if offersReset {
                    // Set apart from Drill these now and its line, so it is not read as part of them.
                    Button(StatsWording.resetMistakesAndWeakSpots, action: askToReset)
                        .buttonStyle(.midadSecondary)
                        .padding(.top, Midad.space2)
                }
            }
        }
    }
}
