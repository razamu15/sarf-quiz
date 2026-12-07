// The Stats pronoun chart: each pronoun where it sits in a conjugation table, tinted by how often its doer was read right.

import SwiftUI

/// The pronouns laid out as a conjugation table, right to left: a row per person
/// and gender, a column for singular, dual and plural, each square tinted as the
/// map's are. It takes words only.
///
///               plural   dual    singular
///     3rd m     هُمْ 83   هُمَا 71   هُوَ 88
///     1st       نَحْنُ 86            أَنَا 90
///
/// Used by: StatsWeakSpotsSection; the gallery's StatsComponentsBench; PronounChartTests.
public struct PronounChart: View {
    /// One row: its person, then a square per number, nil where no pronoun is.
    ///
    ///     Row(label: "1st", squares: [أَنَا, nil, نَحْنُ])
    ///
    /// Used by: PronounChart; the Stats figures, which word each.
    public struct Row: Equatable, Sendable {
        public let label: String
        public let squares: [Square?]

        public init(label: String, squares: [Square?]) {
            self.label = label
            self.squares = squares
        }
    }

    /// One pronoun: its Arabic and its cell.
    ///
    /// Used by: Row.
    public struct Square: Equatable, Sendable {
        public let arabic: String
        public let cell: AccuracyCell

        public init(arabic: String, cell: AccuracyCell) {
            self.arabic = arabic
            self.cell = cell
        }
    }

    let numberHeads: [String]
    let rows: [Row]
    let key: AccuracyMapKey

    /// - Parameters:
    ///   - numberHeads: singular, dual, plural, in that order.
    ///   - rows: each with one square per number head. Any other count stops the app.
    public init(numberHeads: [String], rows: [Row], key: AccuracyMapKey) {
        for row in rows {
            precondition(row.squares.count == numberHeads.count,
                         "the \(row.label) row has \(row.squares.count) squares for \(numberHeads.count) numbers")
        }
        self.numberHeads = numberHeads
        self.rows = rows
        self.key = key
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Midad.space2) {
            // Right to left, as a conjugation table reads: singular nearest the label.
            VStack(spacing: Midad.space1) {
                HStack(spacing: Midad.space1) {
                    labelCell("")
                    ForEach(numberHeads, id: \.self) { head in
                        Text(head)
                            .typeStyle(.caption)
                            .foregroundStyle(Midad.inkMuted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .environment(\.layoutDirection, .leftToRight)
                            .frame(minWidth: 0, idealWidth: 0, maxWidth: .infinity)
                    }
                }
                .accessibilityHidden(true)
                ForEach(rows, id: \.label) { row in
                    HStack(spacing: Midad.space1) {
                        labelCell(row.label)
                            .accessibilityHidden(true)
                        ForEach(Array(row.squares.enumerated()), id: \.offset) { _, square in
                            Group {
                                if let square {
                                    AccuracyCellSquare(cell: square.cell, arabic: square.arabic, height: 50)
                                } else {
                                    Color.clear.frame(height: 50)
                                }
                            }
                            .frame(minWidth: 0, idealWidth: 0, maxWidth: .infinity)
                        }
                    }
                }
            }
            .environment(\.layoutDirection, .rightToLeft)
            key
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .statsCardSurface(padding: Midad.space3)
    }

    // CHOICE: rows of stacks, not a Grid, as the map does: a Grid adds the labels'
    // width on top of the squares' share and ran past a phone's edge at the largest text.
    /// One row's label, as wide as the widest label, so every row's squares line up:
    /// every label is laid under it unseen.
    ///
    /// Used by: body, for the head row (blank) and each row.
    private func labelCell(_ label: String) -> some View {
        ZStack(alignment: .leading) {
            ForEach(rows, id: \.label) { row in
                Text(row.label).hidden()
            }
            Text(label)
                .foregroundStyle(Midad.inkMuted)
        }
        .typeStyle(.caption)
        .lineLimit(1)
        .fixedSize()
        .environment(\.layoutDirection, .leftToRight)
    }
}

// MARK: - Previews

#Preview("PronounChart", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.pronounPage.frame(width: 370).padding(Midad.space4).background(Midad.ground)
}

#Preview("PronounChart · Night", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.pronounPage.frame(width: 370).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("PronounChart · largest text", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.pronounPage.frame(width: 370).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility3)
}
