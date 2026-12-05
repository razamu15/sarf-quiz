// One row of a paradigm grid layout: its spans, and the person and gender its forms are in.

/// One row of a layout: how many columns each of its cells spans, right to left, and
/// the person and gender of the forms in it.
///
/// CHOICE: the gender is optional and nil on the I / we row, since Arabic's first person
/// does not mark gender; nil means "does not apply", not "unknown".
///
/// CHOICE: it lives beside ParadigmGrid, with the layout whose table is made of it.
///
/// Used by: ParadigmGridLayout's table, ParadigmGrid, and ParadigmGridLayoutTests.
struct ParadigmGridRow: Equatable, Sendable {
    let columnSpans: [Int]
    let person: ParadigmGridPerson
    let gender: ParadigmGridGender?

    /// Whether a cell reaches the grid's left edge, where no hairline follows it.
    ///
    /// Used by: ParadigmGrid's cells, for the hairline after each, and ParadigmGridLayoutTests.
    func reachesLastColumn(cell: Int) -> Bool {
        columnSpans[...cell].reduce(0, +) == ParadigmGridLayout.columnCount
    }

    /// Whether a cell reaches the edge of the words that the label columns stand beside.
    ///
    ///     labels on the right   →   the first cell, the singular
    ///     labels on the left    →   the cell that reaches the last column
    ///
    /// Used by: ParadigmGrid's cells, for the gender stripe and the hit outline's edges,
    /// and ParadigmGridLayoutTests.
    func reachesLabelSide(cell: Int, of side: ParadigmGridLabelColumns.Side) -> Bool {
        switch side {
        case .right: cell == 0
        case .left: reachesLastColumn(cell: cell)
        }
    }
}
