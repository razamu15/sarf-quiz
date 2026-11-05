// One row of the parse card as drawn: its label, its note, where it sits, how it is picked, and its chips.

/// One row of the parse card, in plain values: the screen makes one from each row of
/// the question every time the card draws.
///
///     ParseRow("Iʿrāb", note: "select all that apply", level: .under, picking: .many, chips: [
///         ParseChip(ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع"), isPicked: true) { … },
///         …
///     ])
///
/// Used by: ParseAxes, which draws the rows; the gallery's AnswerBench; and
/// ParseAxesTests.
public struct ParseRow {
    /// The row's label: `Tense`, `Who the doer can be`.
    public let label: String
    // CHOICE: the note is text the screen passes, not added here to every `many`
    // row, so its wording lives with the screen's other words.
    /// A faint aside after the label: `select all that apply` on a `many` row.
    public let note: String?
    public let level: AxisLevel
    public let picking: AnswerPicking
    /// The chips in the order the question shows them.
    public let chips: [ParseChip]

    public init(_ label: String, note: String?, level: AxisLevel, picking: AnswerPicking, chips: [ParseChip]) {
        self.label = label
        self.note = note
        self.level = level
        self.picking = picking
        self.chips = chips
    }
}
