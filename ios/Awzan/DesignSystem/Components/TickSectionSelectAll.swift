// The tick in a section's heading that ticks or unticks every row of it.

/// A TickSection's select-all: `[✓] All`.
///
/// Used by: TickSection and TickSectionHeading; the gallery's CoverageComponentsBench.
public struct TickSectionSelectAll {
    let label: String
    let isTicked: Bool
    let toggle: () -> Void

    /// - Parameters:
    ///   - label: the word beside the box: `All`.
    ///   - isTicked: whether every row is ticked; the screen works it out.
    ///   - toggle: what a tap does; the screen ticks or unticks its rows.
    public init(_ label: String, isTicked: Bool, toggle: @escaping () -> Void) {
        self.label = label
        self.isTicked = isTicked
        self.toggle = toggle
    }
}
