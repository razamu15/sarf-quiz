// One preset as the comparison's bar shows it: whether it can be tapped, and whether it is on.

/// A preset, with why it is greyed out and whether the delta shown is its own.
///
///     Voice   gap nil, on        Iʿrāb   gap .noMoodOnTheLeft, off
///
/// Used by: TablesModel.comparisonPresets, and the comparison's bar.
struct ComparisonPresetOption: Identifiable, Equatable {
    let kind: ComparisonPresetKind
    /// Why it can't be tapped; nil when it can.
    let gap: PresetGap?
    /// The delta shown is exactly the one this preset writes.
    let isOn: Bool

    var id: ComparisonPresetKind { kind }
    var isAvailable: Bool { gap == nil }
}
