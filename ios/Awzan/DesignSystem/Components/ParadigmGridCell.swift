// One cell of the paradigm grid: the pronoun, small, above its word, and how the cell is marked.

/// One cell of the grid: the pronoun, small, above its word, and its mark.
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
    /// How the cell is marked: a cell the word met (تَنْصُرُ is هِيَ and أَنْتَ), a pick the
    /// grading judged, or nothing.
    public let mark: ParadigmGridCellMark

    public init(pronoun: String, word: String?, mark: ParadigmGridCellMark) {
        self.pronoun = pronoun
        self.word = word
        self.mark = mark
    }
}
