// The stats segment's overview: quizzes, questions and accuracy, as tiles.

import SwiftUI

/// The overview tiles, side by side. Nothing in it takes a tap.
///
///     41 quizzes · 934 questions · 78% accuracy
///
/// Used by: StatsSegment.
struct StatsOverviewSection: View {
    let tiles: [StatTile]

    var body: some View {
        StatTileGrid(tiles)
    }
}
