// The Stats map: each kind of question down the side, each form across, every square tinted by how often it was right.

import SwiftUI

/// A grid of accuracy: one row per kind of question, one column per form, a weak
/// square in red and a strong one in green, with a key under it. It takes words only.
///
///             I   II  IV  VII
///     Form    94  90  71  ·
///     Voice   58  74  69  41
///     ▇ weak  ▇ strong  ┆ under 10 answers
///
/// Used by: StatsWeakSpotsSection; the gallery's StatsComponentsBench; AccuracyMapTests.
public struct AccuracyMap: View {
    /// One row: its label, then a cell per column.
    ///
    ///     Row(label: "Voice", cells: [.measured(…), .unanswered, …])
    ///
    /// Used by: AccuracyMap; the Stats figures, which word each.
    public struct Row: Equatable, Sendable {
        public let label: String
        public let cells: [AccuracyCell]

        public init(label: String, cells: [AccuracyCell]) {
            self.label = label
            self.cells = cells
        }
    }

    let columns: [String]
    let rows: [Row]
    let key: AccuracyMapKey

    /// - Parameters:
    ///   - columns: the column heads: `I`, `II`, `X`.
    ///   - rows: each with exactly one cell per column. Any other count stops the app.
    public init(columns: [String], rows: [Row], key: AccuracyMapKey) {
        for row in rows {
            precondition(row.cells.count == columns.count,
                         "the \(row.label) row has \(row.cells.count) cells for \(columns.count) columns")
        }
        self.columns = columns
        self.rows = rows
        self.key = key
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Midad.space2) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 3) {
                    labelCell("")
                    ForEach(columns, id: \.self) { column in
                        Text(column)
                            .typeStyle(.caption)
                            .foregroundStyle(Midad.inkMuted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .sharesTheRowsWidth()
                    }
                }
                .accessibilityHidden(true)
                ForEach(rows, id: \.label) { row in
                    HStack(spacing: 3) {
                        labelCell(row.label)
                            .accessibilityHidden(true)
                        ForEach(Array(row.cells.enumerated()), id: \.offset) { _, cell in
                            AccuracyCellSquare(cell: cell, arabic: nil, height: 30)
                                .sharesTheRowsWidth()
                        }
                    }
                }
            }
            key
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .statsCardSurface(padding: Midad.space3)
        .environment(\.layoutDirection, .leftToRight)
    }

    // CHOICE: rows of stacks, not a Grid: a Grid shares the width among every
    // column, the labels' too, then adds what the labels need on top, and ten forms
    // ran past a phone's edge.
    /// One row's label, as wide as the widest label, so every row's squares start
    /// at the same place: every label is laid under it unseen.
    ///
    /// Used by: body, for the head row (blank) and each row.
    private func labelCell(_ label: String) -> some View {
        ZStack(alignment: .leading) {
            ForEach(rows, id: \.label) { row in
                Text(row.label).hidden()
            }
            Text(label)
                .foregroundStyle(Midad.ink)
        }
        .typeStyle(.label)
        .lineLimit(1)
        .fixedSize()
    }
}

/// The key under the map or the pronoun chart: a weak swatch, a strong swatch, and
/// a dashed one for too few answers.
///
///     ▇ weak  ▇ strong  ┆ under 10 answers
///
/// Used by: AccuracyMap, PronounChart; the Stats figures, which word it.
public struct AccuracyMapKey: View {
    let weak: String
    let strong: String
    let tooFew: String

    public init(weak: String, strong: String, tooFew: String) {
        self.weak = weak
        self.strong = strong
        self.tooFew = tooFew
    }

    public var body: some View {
        FlowLayout(spacing: Midad.space3, lineSpacing: Midad.space1) {
            swatch(AccuracyCell.measured(fraction: AccuracyCell.weakestAt, percentText: "", spoken: ""), weak)
            swatch(AccuracyCell.measured(fraction: AccuracyCell.strongFrom, percentText: "", spoken: ""), strong)
            swatch(AccuracyCell.tooFew(spoken: ""), tooFew)
        }
        .accessibilityHidden(true)
    }

    private func swatch(_ cell: AccuracyCell, _ words: String) -> some View {
        HStack(spacing: Midad.space1) {
            AccuracyCellSquare(cell: cell, arabic: nil, height: 12)
                .frame(width: 16)
            Text(words)
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkMuted)
        }
    }
}

// CHOICE: a column asks for no width of its own, so every form shares what the
// labels leave equally, and ten forms fit a phone; the figure shrinks to its column.
private extension View {
    /// Takes an equal share of the width the row labels leave.
    ///
    /// Used by: AccuracyMap, for its column heads and squares.
    func sharesTheRowsWidth() -> some View {
        frame(minWidth: 0, idealWidth: 0, maxWidth: .infinity)
    }
}

// MARK: - Previews

#Preview("AccuracyMap", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.mapPage.frame(width: 370).padding(Midad.space4).background(Midad.ground)
}

#Preview("AccuracyMap · Night", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.mapPage.frame(width: 370).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("AccuracyMap · largest text", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.mapPage.frame(width: 370).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility3)
}
