// What can be wrong with the tip book's files.

/// One mistake in the book: the file, the cell in it, and what is wrong there.
///
///     unknownTip(id: "form-xi", file: "matrix-form.json", cell: "mudari, it was I, picked IV")
///
/// Used by: TipBook.init(readingFile:), its check, TipBookCheckTests.
enum TipBookError: Error, Equatable {
    /// The file is missing, or is not JSON of the shape the README gives.
    case unreadable(file: String, reason: String)
    /// Two tips have this id.
    case duplicateTip(id: String)
    /// No cell names this tip.
    case unusedTip(id: String)
    /// A cell names a tip that is not in tips.json.
    case unknownTip(id: String, file: String, cell: String)
    /// A matrix's grids are not the tenses it covers.
    case wrongGrids(file: String, missing: [String], extra: [String])
    /// A grid's lines are not the values its matrix mixes up.
    case wrongLines(file: String, cell: String, missing: [String], extra: [String])
    /// Cells that should be written and are not, or are and should not be, such as one on the diagonal.
    case wrongCells(file: String, cell: String, missing: [String], extra: [String])
    /// A split that does not name every value, or names one that can't land there.
    case wrongBoxes(file: String, cell: String, missing: [String], extra: [String])
    /// A split by something already settled by the grid or by a split around it.
    case splitTwice(file: String, cell: String, by: String)
    case duplicateTable(id: String)
    /// A table the lookup asks for is not in the file, or has no cell.
    case missingTable(id: String)
    /// A table no lookup asks for.
    case unaskedTable(id: String)
}
