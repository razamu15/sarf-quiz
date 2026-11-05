// One axis of Practice's chart scope as drawn: its label, its note and hint, whether it applies, and its chips.

/// One of the chart scope's three axes, in plain values: the screen makes one for
/// Tense, Iʿrāb and Voice every time the scope draws.
///
///     ChartScopeAxis("Iʿrāb", note: "needs the muḍāriʿ", hint: nil, applies: false, chips: [
///         ChartScopeChip(ChipLabel(english: "marfūʿ"), isSelected: true) { … },
///         …
///     ])
///
/// Used by: ChartScope, which draws the three; the gallery's PracticeHomeBench; and
/// ChartScopeTests.
public struct ChartScopeAxis {
    /// The axis's label: `Tense`, `Iʿrāb`, `Voice`.
    public let label: String
    /// A faint aside after the label: `of the muḍāriʿ`, or `needs the muḍāriʿ`.
    public let note: String?
    /// A line under the chips saying why they are as they are: the amr's own chart.
    public let hint: String?
    /// False when no value of the axis can apply to the setup, such as Iʿrāb without
    /// the muḍāriʿ. Its chips are then drawn disabled, in place.
    ///
    /// CHOICE: an axis applies or not as a whole, as every case the design draws does,
    /// not chip by chip.
    public let applies: Bool
    /// The chips in the order the axis lists its values.
    public let chips: [ChartScopeChip]

    // CHOICE: the note and the hint have no default, so the screen says what each
    // axis shows in each state, as a parse row does.
    public init(_ label: String, note: String?, hint: String?, applies: Bool, chips: [ChartScopeChip]) {
        self.label = label
        self.note = note
        self.hint = hint
        self.applies = applies
        self.chips = chips
    }
}
