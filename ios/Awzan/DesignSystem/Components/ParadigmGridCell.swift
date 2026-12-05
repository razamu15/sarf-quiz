// One cell of the paradigm grid: the pronoun, small, above its word.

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
