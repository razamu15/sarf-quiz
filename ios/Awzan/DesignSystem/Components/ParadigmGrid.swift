// A whole conjugation chart at a glance: three columns read right to left, a cell per pronoun, with the person and gender of each row labelled.

import SwiftUI

/// The paradigm as a grid: columns one, two and three-or-more, read right to left, and
/// a row per person, with a heavier rule where the person changes. The marked cells are
/// outlined, the cells the word met in `selectLine`, never in `sign`, which belongs to
/// letters, and the picks the grading judged in its colours, with a caption under the word
/// (see ParadigmGridCellMark). Two outlined cells that touch share one line between them
/// (see ParadigmGridHitOutline). A labelling puts the person down one side and shows each
/// row's gender (see ParadigmGridLabelling).
///
///     ParadigmGrid(.fullChart, cells: fourteenCells, columnHeads: heads,
///                  rowHeads: rowHeads, labelling: labelling)
///
/// FUTURE FIX, peek list at the largest text: three columns of vowelled Arabic don't
/// fit at the accessibility sizes, where the design falls back to Tables' 14-row list.
/// ParadigmList has no hit outline or empty cell yet, so for now the words shrink to fit.
///
/// Used by: FullTablePeek, and the gallery's QuizComponentsBench.
public struct ParadigmGrid: View {
    let layout: ParadigmGridLayout
    let cells: [ParadigmGridCell]
    let columnHeads: [ParadigmGridColumnHead]
    let rowHeads: ParadigmGridRowHeads
    let labelling: ParadigmGridLabelling
    let rowRoom: ParadigmGridRowRoom
    let labelColumns: ParadigmGridLabelColumns

    /// - Parameters:
    ///   - cells: one per pronoun, in chart order; as many as the layout takes.
    ///   - columnHeads: the three column names, right to left: مُفْرَد first.
    ///   - rowHeads: the person labels and the m / f marks, as the caller words them.
    ///   - labelling: where the person labels stand, in which language, and how gender shows.
    ///   - rowRoom: the room in each row; `tight` where the standard grid is too tall.
    public init(
        _ layout: ParadigmGridLayout, cells: [ParadigmGridCell], columnHeads: [ParadigmGridColumnHead],
        rowHeads: ParadigmGridRowHeads, labelling: ParadigmGridLabelling, rowRoom: ParadigmGridRowRoom = .standard
    ) {
        precondition(cells.count == layout.cellCount, "\(layout) takes \(layout.cellCount) cells, not \(cells.count)")
        precondition(columnHeads.count == ParadigmGridLayout.columnCount, "the grid has three column heads")
        self.layout = layout
        self.cells = cells
        self.columnHeads = columnHeads
        self.rowHeads = rowHeads
        self.labelling = labelling
        self.rowRoom = rowRoom
        self.labelColumns = ParadigmGridLabelColumns(labelling)
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
        grid(.cells)
            // The person labels, each centred over its rows, found from the label cells' places.
            .overlayPreferenceValue(ParadigmGridPersonLabelRows.self) { personLabels($0) }
            .background(Midad.raised)
            .clipShape(shape)
            .overlay(shape.strokeBorder(Midad.line, lineWidth: 1))
            // The marks' outlines, on an unseen copy of the grid laid over it, so a line on an
            // edge lies over the cells on both sides of it.
            .overlay {
                grid(.markOutlines)
                    .clipShape(shape)
                    .accessibilityHidden(true)
            }
            // Singular on the right, plural on the left.
            .environment(\.layoutDirection, .rightToLeft)
    }

    /// What one copy of the grid draws: the cells, or only the marked cells' outlines.
    enum Layer {
        case cells
        case markOutlines
    }

    /// The label columns and the words as one grid, as one layer draws them. Both layers
    /// lay out the same texts, so their cells fall in the same places.
    ///
    /// Used by: the body, once for each layer.
    private func grid(_ layer: Layer) -> some View {
        let rows = layout.rows
        let indices = layout.cellIndicesByRow
        return Grid(horizontalSpacing: 0, verticalSpacing: 0) {
            GridRow {
                ForEach(labelColumns.columnsBeforeWords, id: \.self) { labelHead($0, layer: layer) }
                ForEach(Array(columnHeads.enumerated()), id: \.offset) { _, head in
                    headCell(head)
                        .opacity(layer == .cells ? 1 : 0)
                }
                ForEach(labelColumns.columnsAfterWords, id: \.self) { labelHead($0, layer: layer) }
            }
            ForEach(rows.indices, id: \.self) { r in
                GridRow {
                    ForEach(labelColumns.columnsBeforeWords, id: \.self) { labelCell($0, place: r, layer: layer) }
                    ForEach(Array(indices[r].enumerated()), id: \.offset) { position, cellIndex in
                        Group {
                            switch layer {
                            case .cells:
                                cell(cells[cellIndex], row: rows[r], place: r, position: position)
                            case .markOutlines:
                                markOutline(cells[cellIndex],
                                           onGridEdge: (leading: position == 0 && labelColumns.columnsBeforeWords.isEmpty,
                                                        trailing: rows[r].reachesLastColumn(cell: position)
                                                            && labelColumns.columnsAfterWords.isEmpty,
                                                        bottom: r == rows.count - 1))
                            }
                        }
                        .gridCellColumns(rows[r].columnSpans[position])
                    }
                    ForEach(labelColumns.columnsAfterWords, id: \.self) { labelCell($0, place: r, layer: layer) }
                }
            }
        }
        // The label cells fill their row, so without this a tall space would stretch the rows.
        .fixedSize(horizontal: false, vertical: true)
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

    /// One word cell: its fill, a missed right answer's stripes, the rules round it, the
    /// row's gender stripe on the label side, and a met cell's trait. `place` is the row's place and `position` the cell's in it.
    ///
    /// Used by: words(_:), for the cells layer.
    private func cell(_ cell: ParadigmGridCell, row: ParadigmGridRow, place: Int, position: Int) -> some View {
        let stripe = row.reachesLabelSide(cell: position, of: labelColumns.side)
            ? Self.stripeColour(rowGender: row.gender, genderMark: labelling.genderMark) : nil
        return cellTexts(cell)
            // The stripes over the fill, so the fill shows between them.
            .background { if cell.mark.isHatched { ParadigmGridHatch().fill(Midad.correctSoft) } }
            .background(Self.fill(of: cell, rowGender: row.gender, genderMark: labelling.genderMark))
            .overlay(alignment: .bottom) { if place < layout.rows.count - 1 { hairline(Midad.line, height: 1) } }
            // In right-to-left, trailing is the cell's left edge.
            .overlay(alignment: .trailing) {
                if !row.reachesLastColumn(cell: position) { Rectangle().fill(Midad.line).frame(width: 1) }
            }
            // A marked cell's outline takes the rule's place along its top.
            .overlay(alignment: .top) {
                if layout.opensPerson(rowAt: place) && cell.mark.outlineInk == nil { hairline(Midad.lineStrong, height: 1.5) }
            }
            .overlay(alignment: labelColumns.side.stripeAlignment) {
                // On the grid's own edge the stripe sits inside its border, so all of it shows.
                if let stripe {
                    Rectangle().fill(stripe).frame(width: Self.stripeWidth)
                        .padding(.leading, labelColumns.side == .right && labelColumns.columnsBeforeWords.isEmpty ? 1 : 0)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(cell.mark == .met ? .isSelected : [])
    }

    /// A cell's place in the outline copy: its texts unseen, for its size, and its outline
    /// in its mark's colour when it is marked.
    ///
    /// Used by: grid(_:), for the outline layer.
    private func markOutline(_ cell: ParadigmGridCell, onGridEdge: (leading: Bool, trailing: Bool, bottom: Bool)) -> some View {
        cellTexts(cell)
            .hidden()
            .overlay {
                if let ink = cell.mark.outlineInk {
                    ParadigmGridHitOutline(onGridEdge: onGridEdge, gridCornerRadius: Midad.radiusMd)
                        .stroke(ink, lineWidth: ParadigmGridHitOutline.lineWidth)
                }
            }
    }

    /// The pronoun over its word, and a judged pick's caption under it, at the cell's
    /// padding, full width and the row's full height.
    ///
    /// Used by: cell(_:row:place:position:) and markOutline(_:onGridEdge:).
    private func cellTexts(_ cell: ParadigmGridCell) -> some View {
        VStack(spacing: rowRoom.between) {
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
            if let caption = cell.mark.caption {
                // Left to right, so the ✓ or ✕ stands before the words.
                Text("\(caption.sign) \(caption.words)")
                    .typeStyle(.caption)
                    .foregroundStyle(caption.ink)
                    .environment(\.layoutDirection, .leftToRight)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .padding(.top, rowRoom.top)
        .padding(.horizontal, 2)
        .padding(.bottom, rowRoom.bottom)
        // Fills its row, so a captioned cell beside it doesn't leave its fill and rules short.
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    func hairline(_ color: Color, height: CGFloat) -> some View {
        Rectangle().fill(color).frame(height: height)
    }

    /// The gender stripe's width.
    nonisolated static let stripeWidth: CGFloat = 3

    /// A met cell is tinted `selectSoft`, a right pick `correctSoft` and a wrong one
    /// `wrongSoft`. Any other cell is `ground` when it has no word, and otherwise `raised`, or
    /// its gender's soft colour when gender is shown as colour and the row has one; a missed
    /// right answer keeps that fill under its stripes.
    ///
    /// Used by: the cells, and ParadigmGridTests.
    nonisolated static func fill(of cell: ParadigmGridCell, rowGender: ParadigmGridGender?,
                                 genderMark: ParadigmGridLabelling.GenderMark) -> Color {
        switch cell.mark {
        case .met:          return Midad.selectSoft
        case .pickedRight:  return Midad.correctSoft
        case .pickedWrong:  return Midad.wrongSoft
        case .plain, .missedRight:
            if cell.word == nil { return Midad.ground }
            if genderMark == .colour, let rowGender { return rowGender.softColour }
            return Midad.raised
        }
    }

    /// The colour of a row's stripe: its gender's line colour when gender is shown as a
    /// stripe, and nil when it is not or the row has no gender.
    ///
    /// Used by: the cells, and ParadigmGridTests.
    nonisolated static func stripeColour(rowGender: ParadigmGridGender?,
                                         genderMark: ParadigmGridLabelling.GenderMark) -> Color? {
        guard genderMark == .stripe, let rowGender else { return nil }
        return rowGender.lineColour
    }
}
