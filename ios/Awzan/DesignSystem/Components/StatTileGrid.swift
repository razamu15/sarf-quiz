// Stats' overview numbers: tiles in two columns, each a large figure over its words.

import SwiftUI

/// Two to six tiles in two columns, each a large figure with a muted caption under it
/// and, when it has one, a second muted line. An odd last tile sits alone in the left
/// column. At the accessibility text sizes the grid is one column, so a figure fits.
///
///     StatTileGrid([
///         StatTile("41", caption: "quizzes"),
///         StatTile("2,341", caption: "questions"),
///         StatTile("78%", caption: "accuracy"),
///         StatTile("6 days", caption: "streak", detail: "best 14"),
///     ])
///
/// Used by: the gallery's StatsComponentsBench, and StatTileGridTests.
public struct StatTileGrid: View {
    private let tiles: [StatTile]

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(_ tiles: [StatTile]) {
        self.tiles = tiles
    }

    /// How many tiles sit side by side.
    ///
    /// Used by: the body; StatTileGridTests.
    static func columnCount(at size: DynamicTypeSize) -> Int {
        size.isAccessibilitySize ? 1 : 2
    }

    public var body: some View {
        let columns = Self.columnCount(at: dynamicTypeSize)
        let rows = stride(from: 0, to: tiles.count, by: columns).map { Array(tiles[$0..<min($0 + columns, tiles.count)]) }
        Grid(horizontalSpacing: Midad.space2, verticalSpacing: Midad.space2) {
            ForEach(rows.indices, id: \.self) { row in
                GridRow {
                    ForEach(rows[row].indices, id: \.self) { column in
                        tile(rows[row][column])
                    }
                    // An odd last tile keeps the column width of the rows above.
                    if rows[row].count < columns {
                        Color.clear
                    }
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private func tile(_ tile: StatTile) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(tile.figure.bidiIsolated)
                // CHOICE: `numeral` (32/38, tabular), as Home's stat strip sets its numbers.
                .typeStyle(.numeral)
                .foregroundStyle(tile.isAbsent ? Midad.inkFaint : Midad.ink)
                .lineLimit(1)
                // A long figure at a large text size shrinks before it is cut.
                .minimumScaleFactor(0.5)
            Text(tile.caption.bidiIsolated)
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkMuted)
            if let detail = tile.detail {
                Text(detail.bidiIsolated)
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .statsCardSurface(padding: Midad.space3)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Previews

#Preview("StatTileGrid · four, three, and one absent", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.tilesPage.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("StatTileGrid · Night", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.tilesPage.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("StatTileGrid · largest text", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.tilesPage.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
