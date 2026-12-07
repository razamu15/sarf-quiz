// One axis of Practice's chart scope as drawn: its label, its sentence, its hint, whether it applies, and its chips.

/// One of the chart scope's three axes, in plain values: the screen makes one for
/// Tense, Iʿrāb and Voice every time the scope draws.
///
///     ChartScopeAxis("Voice", sentence: "Select which voices you want.",
///                    hint: "Tick māḍī or muḍāriʿ to choose a voice.", applies: false, chips: [
///         ChartScopeChip(ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف"), isSelected: true) { … },
///         …
///     ])
///
/// Used by: ChartScope, which draws the three; the gallery's PracticeHomeBench; and
/// ChartScopeTests.
public struct ChartScopeAxis {
    /// The axis's label: `Tense`, `Iʿrāb`, `Voice`.
    public let label: String
    /// What to do with the chips, under the label: `Select which voices you want.`
    public let sentence: String
    /// A line under the chips, saying what to tick to bring a missing or disabled row.
    public let hint: String?
    /// False when no value of the axis can apply to the setup, such as Voice for the
    /// amr alone. Its chips are then drawn disabled, in place.
    ///
    /// CHOICE: an axis applies or not as a whole, not chip by chip.
    public let applies: Bool
    /// The chips in the order the axis lists its values.
    public let chips: [ChartScopeChip]

    // CHOICE: the hint has no default, so the screen says what each axis shows in
    // each state.
    public init(_ label: String, sentence: String, hint: String?, applies: Bool, chips: [ChartScopeChip]) {
        self.label = label
        self.sentence = sentence
        self.hint = hint
        self.applies = applies
        self.chips = chips
    }
}
