// The stats segment's overview: quizzes, questions, accuracy and the day streak, as tiles.

import SwiftUI

/// The overview tiles, two to a row. Nothing in it takes a tap.
///
///     41 quizzes · 934 questions
///     78% accuracy · 6 days streak, best 14
///
/// Used by: StatsSegment.
struct StatsOverviewSection: View {
    let tiles: [StatTile]

    var body: some View {
        StatTileGrid(tiles)
    }
}
