// One chip of a chart-scope axis: what it says, whether it is chosen, and what a tap does.

/// One value of a chart axis on Practice, as the screen hands it over each time the
/// scope draws.
///
///     ChartScopeChip(ChipLabel(english: "māḍī", arabic: "مَاضٍ"), isSelected: true) { draft.toggle(…) }
///
/// CHOICE: each chip carries its own tap, as a parse chip does, so the screen ties it
/// to its value and nothing here picks by position.
///
/// Used by: ChartScopeAxis, which holds an axis's chips; ChartScope, which draws them;
/// the gallery's PracticeHomeBench; and ChartScopeTests.
public struct ChartScopeChip {
    public let label: ChipLabel
    /// In the draft. An axis that does not apply keeps its chips' choice, and shows it.
    public let isSelected: Bool
    public let action: () -> Void

    public init(_ label: ChipLabel, isSelected: Bool, action: @escaping () -> Void) {
        self.label = label
        self.isSelected = isSelected
        self.action = action
    }
}
