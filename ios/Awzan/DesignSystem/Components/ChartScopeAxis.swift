// One axis of Practice's chart scope as drawn: its label, its sentence, its hint, whether it applies, and its chips.

/// One of the chart scope's three axes, in plain values: the screen makes one for
/// Tense, Iʿrāb and Voice every time the scope draws. While an axis does not apply,
/// its reason is drawn in the place of its sentence.
///
///     ChartScopeAxis("Voice", sentence: "Select which voices you want.",
///                    reasonWhenOff: "Tick māḍī or muḍāriʿ to choose a voice.", applies: false, chips: [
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
    /// What to tick to bring the axis back, drawn in the sentence's place while it does
    /// not apply; nil for an axis that always applies.
    public let reasonWhenOff: String?
    /// False when no value of the axis can apply to the setup, such as Voice for the
    /// amr alone. Its chips are then drawn disabled, in place.
    ///
    /// CHOICE: an axis applies or not as a whole, not chip by chip.
    public let applies: Bool
    /// The chips in the order the axis lists its values.
    public let chips: [ChartScopeChip]

    // CHOICE: the reason has no default, so the screen says what each axis shows in
    // each state. An axis that does not apply without a reason would show nothing, so it stops.
    public init(_ label: String, sentence: String, reasonWhenOff: String?, applies: Bool, chips: [ChartScopeChip]) {
        precondition(applies || reasonWhenOff != nil, "\(label) does not apply and says no reason")
        self.label = label
        self.sentence = sentence
        self.reasonWhenOff = reasonWhenOff
        self.applies = applies
        self.chips = chips
    }

    /// The line under the label: the sentence, or the reason while the axis is off.
    ///
    /// Used by: ChartScope.
    public var shownSentence: String {
        guard !applies, let reasonWhenOff else { return sentence }
        return reasonWhenOff
    }

    /// The line that is not shown, which the group keeps room for so the page does
    /// not move when the axis turns on or off; nil when there is only one.
    ///
    /// Used by: ChartScope.
    public var sentenceNotShown: String? {
        guard let reasonWhenOff else { return nil }
        return applies ? reasonWhenOff : sentence
    }
}
