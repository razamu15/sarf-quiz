// One way to vary the right-hand chart, as a chip on the comparison bar.

import Foundation

/// A preset the right side can differ by: Voice, Iʿrāb, Tense, Next form, Wazn. The screen
/// says whether it gives a chart and whether it is what the right side differs by now.
///
/// Used by: ComparisonBar, which draws one chip for each; the Tables screen's compare
/// view, which builds them; the gallery's CompareComponentsBench; ComparisonBarTests.
public struct ComparisonPreset: Identifiable, Equatable, Sendable {
    public let id: String
    /// The chip's words: "Voice", "Iʿrāb", "Tense", "Next form", "Wazn".
    public let label: String
    /// False when the preset would give no chart; its chip is greyed out and takes no tap.
    public let isAvailable: Bool
    /// Whether this preset is what the right side currently differs by.
    public let isOn: Bool
    /// Why the preset gives no chart, which a screen reader says on the greyed-out chip;
    /// nil for a preset that gives one.
    public let unavailableReason: String?

    public init(id: String, label: String, isAvailable: Bool, isOn: Bool, unavailableReason: String? = nil) {
        self.id = id
        self.label = label
        self.isAvailable = isAvailable
        self.isOn = isOn
        self.unavailableReason = unavailableReason
    }
}
