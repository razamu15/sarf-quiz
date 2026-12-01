// A whole conjugation chart at a glance: three columns read right to left, a cell per pronoun.

import SwiftUI

/// One cell of the grid: the pronoun, small, above its word.
///
/// CHOICE: it lives beside ParadigmGrid, the one view that takes it, as ChipLabel lives
/// beside Chip.
///
/// Used by: ParadigmGrid, and FullTablePeek, which passes them through; QuizPeekModel,
/// which makes them.
public struct ParadigmGridCell: Equatable, Sendable {
    /// The Arabic pronoun: `هِيَ`.
    public let pronoun: String
    /// The conjugated word: `تَنْصُرُ`. Nil when the chart has no word here; the cell
    /// then shows a dash on `ground`.
    public let word: String?
    /// Outlined in `selectLine`: the cell the question came from, or every cell its word
    /// could be (تَنْصُرُ is هِيَ and أَنْتَ).
    public let isHit: Bool

    public init(pronoun: String, word: String?, isHit: Bool) {
        self.pronoun = pronoun
        self.word = word
        self.isHit = isHit
    }
}

/// The name over one column: `مُفْرَد`, with `one` under it.
///
/// CHOICE: the heads come in as text, so their wording is the caller's, as every other
/// text on the grid is.
///
/// CHOICE: it lives beside ParadigmGrid, the one view that draws it.
///
/// Used by: ParadigmGrid, and FullTablePeek, which passes them through;
/// QuizCopy.peekColumnHeads.
public struct ParadigmGridColumnHead: Equatable, Sendable {
    public let arabic: String
    public let english: String

    public init(arabic: String, english: String) {
        self.arabic = arabic
        self.english = english
    }
}

/// One row of a layout: how many columns each of its cells spans, right to left, and
/// whether a heavier rule above it opens a new person.
///
/// CHOICE: it lives beside ParadigmGrid, with the layout whose table is made of it.
///
/// Used by: ParadigmGridLayout's table, ParadigmGrid, and ParadigmGridLayoutTests.
struct ParadigmGridRow: Equatable, Sendable {
    let columnSpans: [Int]
    let opensPerson: Bool

    /// Whether a cell reaches the grid's left edge, where no hairline follows it.
    ///
    /// Used by: ParadigmGrid's cells, for the hairline after each, and ParadigmGridLayoutTests.
    func reachesLastColumn(cell: Int) -> Bool {
        columnSpans[...cell].reduce(0, +) == ParadigmGridLayout.columnCount
    }
}

/// The two shapes of chart, each as its rows. The cells are given in chart order, the
/// order Tables lists them: he, they two, they; she, …; I, we.
///
/// CHOICE: the cells come in that one flat order and the layout folds them into rows,
/// so no caller builds a row.
///
/// CHOICE: the caller names the layout, and the grid checks the cells against it,
/// rather than reading the layout off how many cells there are.
///
/// CHOICE: it lives beside ParadigmGrid, the one view that reads it, as RootTileSize does.
///
/// Used by: ParadigmGrid, FullTablePeek, QuizPeekModel, and ParadigmGridLayoutTests.
public enum ParadigmGridLayout: CaseIterable, Sendable {
    /// The māḍī and the muḍāriʿ: 14 cells in five rows.
    case fullChart
    /// The amr, which only has "you": 6 cells in two rows.
    case command

    /// One, two, three or more: مُفْرَد · مُثَنًّى · جَمْع.
    static let columnCount = 3

    /// The rows, top to bottom, each with its pronouns in a comment, right to left.
    ///
    /// Used by: ParadigmGrid, for each row's spans and rule; `cellCount`;
    /// `cellIndicesByRow`; and ParadigmGridLayoutTests.
    var rows: [ParadigmGridRow] {
        switch self {
        case .fullChart: [
            ParadigmGridRow(columnSpans: [1, 1, 1], opensPerson: false),  // هُوَ هُمَا هُمْ
            ParadigmGridRow(columnSpans: [1, 1, 1], opensPerson: false),  // هِيَ هُمَا هُنَّ
            ParadigmGridRow(columnSpans: [1, 1, 1], opensPerson: true),   // أَنْتَ أَنْتُمَا أَنْتُمْ
            ParadigmGridRow(columnSpans: [1, 1, 1], opensPerson: false),  // أَنْتِ أَنْتُمَا أَنْتُنَّ
            ParadigmGridRow(columnSpans: [1, 2], opensPerson: true),      // أَنَا نَحْنُ, which spans two
        ]
        case .command: [
            ParadigmGridRow(columnSpans: [1, 1, 1], opensPerson: false),  // أَنْتَ أَنْتُمَا أَنْتُمْ
            ParadigmGridRow(columnSpans: [1, 1, 1], opensPerson: false),  // أَنْتِ أَنْتُمَا أَنْتُنَّ
        ]
        }
    }

    /// How many cells the layout takes: 14, or 6.
    ///
    /// Used by: ParadigmGrid's init, to check the cells it is given, and
    /// ParadigmGridLayoutTests.
    var cellCount: Int {
        rows.reduce(0) { $0 + $1.columnSpans.count }
    }

    /// The cells' places in chart order, row by row.
    ///
    ///     command   →   [[0, 1, 2], [3, 4, 5]]
    ///
    /// Used by: ParadigmGrid, and ParadigmGridLayoutTests.
    var cellIndicesByRow: [[Int]] {
        var next = 0
        return rows.map { row in
            defer { next += row.columnSpans.count }
            return Array(next..<next + row.columnSpans.count)
        }
    }
}

/// The paradigm as a grid: columns one, two and three-or-more, read right to left, and
/// a row per person, with a heavier rule where the person changes. The hit cells are
/// outlined in `selectLine`, never in `sign`, which belongs to letters; two that touch
/// share one line between them (see ParadigmGridHitOutline).
///
///     ParadigmGrid(.fullChart, cells: fourteenCells, columnHeads: heads)
///
/// FUTURE FIX, peek list at the largest text: three columns of vowelled Arabic don't
/// fit at the accessibility sizes, where the design falls back to Tables' 14-row list.
/// ParadigmList has no hit outline or empty cell yet, so for now the words shrink to fit.
///
/// Used by: FullTablePeek, and the gallery's QuizComponentsBench.
public struct ParadigmGrid: View {
    private let layout: ParadigmGridLayout
    private let cells: [ParadigmGridCell]
    private let columnHeads: [ParadigmGridColumnHead]

    /// - Parameters:
    ///   - cells: one per pronoun, in chart order; as many as the layout takes.
    ///   - columnHeads: the three column names, right to left: مُفْرَد first.
    public init(_ layout: ParadigmGridLayout, cells: [ParadigmGridCell], columnHeads: [ParadigmGridColumnHead]) {
        precondition(cells.count == layout.cellCount, "\(layout) takes \(layout.cellCount) cells, not \(cells.count)")
        precondition(columnHeads.count == ParadigmGridLayout.columnCount, "the grid has three column heads")
        self.layout = layout
        self.cells = cells
        self.columnHeads = columnHeads
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
        grid(.cells)
            .background(Midad.raised)
            .clipShape(shape)
            .overlay(shape.strokeBorder(Midad.line, lineWidth: 1))
            // The hit outlines, on an unseen copy of the grid laid over it, so a line on an
            // edge lies over the cells on both sides of it.
            .overlay {
                grid(.hitOutlines)
                    .clipShape(shape)
                    .accessibilityHidden(true)
            }
            // Singular on the right, plural on the left.
            .environment(\.layoutDirection, .rightToLeft)
    }

    /// What one copy of the grid draws: the cells, or only the hit cells' outlines.
    private enum Layer {
        case cells
        case hitOutlines
    }

    /// The grid's heads and rows, each cell as the layer draws it. Both layers lay out the
    /// same texts, so their cells fall in the same places.
    ///
    /// Used by: the body, once for each layer.
    private func grid(_ layer: Layer) -> some View {
        let rows = layout.rows
        let indices = layout.cellIndicesByRow
        return Grid(horizontalSpacing: 0, verticalSpacing: 0) {
            GridRow {
                ForEach(Array(columnHeads.enumerated()), id: \.offset) { _, head in
                    headCell(head)
                        .opacity(layer == .cells ? 1 : 0)
                }
            }
            ForEach(rows.indices, id: \.self) { r in
                GridRow {
                    ForEach(Array(indices[r].enumerated()), id: \.offset) { position, cellIndex in
                        Group {
                            switch layer {
                            case .cells:
                                cell(cells[cellIndex],
                                     hasRuleBelow: r < rows.count - 1,
                                     hasRuleAfter: !rows[r].reachesLastColumn(cell: position),
                                     opensPerson: rows[r].opensPerson)
                            case .hitOutlines:
                                hitOutline(cells[cellIndex],
                                           onGridEdge: (leading: position == 0,
                                                        trailing: rows[r].reachesLastColumn(cell: position),
                                                        bottom: r == rows.count - 1))
                            }
                        }
                        .gridCellColumns(rows[r].columnSpans[position])
                    }
                }
            }
        }
    }

    private func headCell(_ head: ParadigmGridColumnHead) -> some View {
        VStack(spacing: 0) {
            Text(head.arabic)
                // CHOICE: `arabicLabel` (19/30); the design's 17/26 has no style.
                .typeStyle(.arabicLabel)
                .foregroundStyle(Midad.ink)
            Text(head.english)
                // CHOICE: `caption` (12/16); the design's 11/14 has no style.
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkMuted)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .padding(.vertical, Midad.space2)
        .padding(.horizontal, Midad.space1)
        .frame(maxWidth: .infinity)
        .background(Midad.ground)
        .overlay(alignment: .bottom) { hairline(Midad.line, height: 1) }
        .accessibilityElement(children: .combine)
    }

    private func cell(_ cell: ParadigmGridCell, hasRuleBelow: Bool, hasRuleAfter: Bool, opensPerson: Bool) -> some View {
        cellTexts(cell)
            .background(Self.fill(of: cell))
            .overlay(alignment: .bottom) { if hasRuleBelow { hairline(Midad.line, height: 1) } }
            // In right-to-left, trailing is the cell's left edge.
            .overlay(alignment: .trailing) { if hasRuleAfter { Rectangle().fill(Midad.line).frame(width: 1) } }
            // A hit cell's outline takes the rule's place along its top.
            .overlay(alignment: .top) { if opensPerson && !cell.isHit { hairline(Midad.lineStrong, height: 1.5) } }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(cell.isHit ? .isSelected : [])
    }

    /// A cell's place in the outline copy: its texts unseen, for its size, and its outline
    /// when it is hit.
    ///
    /// Used by: grid(_:), for the outline layer.
    private func hitOutline(_ cell: ParadigmGridCell, onGridEdge: (leading: Bool, trailing: Bool, bottom: Bool)) -> some View {
        cellTexts(cell)
            .hidden()
            .overlay {
                if cell.isHit {
                    ParadigmGridHitOutline(onGridEdge: onGridEdge, gridCornerRadius: Midad.radiusMd)
                        .stroke(Midad.selectLine, lineWidth: ParadigmGridHitOutline.lineWidth)
                }
            }
    }

    /// The pronoun over its word, at the cell's padding and full width.
    ///
    /// Used by: cell(_:hasRuleBelow:hasRuleAfter:opensPerson:) and hitOutline(_:onGridEdge:).
    private func cellTexts(_ cell: ParadigmGridCell) -> some View {
        VStack(spacing: 0) {
            Text(cell.pronoun)
                // CHOICE: `arabicLabel` (19/30); the design's pronoun, 15/22, has no style.
                .typeStyle(.arabicLabel)
                .foregroundStyle(Midad.inkMuted)
            if let word = cell.word {
                Text(word)
                    .typeStyle(.arabicCell)
                    .foregroundStyle(Midad.ink)
            } else {
                // CHOICE: a cell with no word shows a dash in the word's ink, on `ground`, so
                // the gap is seen.
                Text("—")
                    .typeStyle(.arabicCell)
                    .foregroundStyle(Midad.ink)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .padding(.top, Midad.space1)
        .padding(.horizontal, 2)
        .padding(.bottom, 6)
        .frame(maxWidth: .infinity)
    }

    private func hairline(_ color: Color, height: CGFloat) -> some View {
        Rectangle().fill(color).frame(height: height)
    }

    /// A hit cell is tinted `selectSoft`, an empty one `ground`, every other `raised`.
    ///
    /// Used by: the cells, and ParadigmGridTests.
    nonisolated static func fill(of cell: ParadigmGridCell) -> Color {
        if cell.isHit { return Midad.selectSoft }
        if cell.word == nil { return Midad.ground }
        return Midad.raised
    }
}

// MARK: - Previews

@MainActor private enum GridSamples {
    static let heads = [
        ParadigmGridColumnHead(arabic: "مُفْرَد", english: "one"),
        ParadigmGridColumnHead(arabic: "مُثَنًّى", english: "two"),
        ParadigmGridColumnHead(arabic: "جَمْع", english: "three +"),
    ]

    /// نصر, Form I, māḍī, maʿrūf, with هِيَ outlined.
    static let madi: [ParadigmGridCell] = [
        ("هُوَ", "نَصَرَ"), ("هُمَا", "نَصَرَا"), ("هُمْ", "نَصَرُوا"),
        ("هِيَ", "نَصَرَتْ"), ("هُمَا", "نَصَرَتَا"), ("هُنَّ", "نَصَرْنَ"),
        ("أَنْتَ", "نَصَرْتَ"), ("أَنْتُمَا", "نَصَرْتُمَا"), ("أَنْتُمْ", "نَصَرْتُم"),
        ("أَنْتِ", "نَصَرْتِ"), ("أَنْتُمَا", "نَصَرْتُمَا"), ("أَنْتُنَّ", "نَصَرْتُنَّ"),
        ("أَنَا", "نَصَرْتُ"), ("نَحْنُ", "نَصَرْنَا"),
    ].map { ParadigmGridCell(pronoun: $0.0, word: $0.1, isHit: $0.0 == "هِيَ") }

    /// قول, Form I, amr, with أَنْتَ outlined.
    static let amr: [ParadigmGridCell] = [
        ParadigmGridCell(pronoun: "أَنْتَ", word: "قُلْ", isHit: true),
        ParadigmGridCell(pronoun: "أَنْتُمَا", word: "قُولَا", isHit: false),
        ParadigmGridCell(pronoun: "أَنْتُمْ", word: "قُولُوا", isHit: false),
        ParadigmGridCell(pronoun: "أَنْتِ", word: "قُولِي", isHit: false),
        ParadigmGridCell(pronoun: "أَنْتُمَا", word: "قُولَا", isHit: false),
        ParadigmGridCell(pronoun: "أَنْتُنَّ", word: "قُلْنَ", isHit: false),
    ]

    /// The same, with the last word taken out to show a cell with no word. Made up: قول
    /// has every cell.
    static let amrWithAGap = Array(amr.dropLast()) + [ParadigmGridCell(pronoun: "أَنْتُنَّ", word: nil, isHit: false)]

    static func every() -> some View {
        VStack(spacing: Midad.space6) {
            ParadigmGrid(.fullChart, cells: madi, columnHeads: heads)
            ParadigmGrid(.command, cells: amr, columnHeads: heads)
            ParadigmGrid(.command, cells: amrWithAGap, columnHeads: heads)
        }
        .frame(width: 358)
        .padding(Midad.space4)
        .background(Midad.ground)
    }
}

#Preview("ParadigmGrid · full chart, command, a gap", traits: .sizeThatFitsLayout) { GridSamples.every() }

#Preview("ParadigmGrid · Night", traits: .sizeThatFitsLayout) {
    GridSamples.every().preferredColorScheme(.dark)
}

#Preview("ParadigmGrid · largest text", traits: .sizeThatFitsLayout) {
    GridSamples.every().environment(\.dynamicTypeSize, .accessibility5)
}
