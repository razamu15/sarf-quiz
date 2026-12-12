// One chip of a Practice row as its section hands it over: what it says, whether the draft has it, and what a tap does.

// CHOICE: Practice's own chip value for the verb-type, form and derived-noun rows, the
// same shape as the chart scope's ChartScopeChip, whose name ties it to the chart axes.
/// One chip of the verb-type, form or derived-noun row, worked out from the draft each time the
/// row draws, so a test can read it without drawing.
///
///     PracticeChip(ChipLabel(numeral: "II", arabic: "فَعَّلَ"), isSelected: true) { model.toggle(VerbForm.ii) }
///
/// Used by: PracticeVerbTypeSection, PracticeFormSection and PracticeDerivedNounTypeSection,
/// which make and draw them; their tests.
struct PracticeChip {
    let label: ChipLabel
    /// In the draft.
    let isSelected: Bool
    /// The model's intent for this chip's own value.
    let action: () -> Void

    init(_ label: ChipLabel, isSelected: Bool, action: @escaping () -> Void) {
        self.label = label
        self.isSelected = isSelected
        self.action = action
    }
}
