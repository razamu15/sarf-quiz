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

    public init(id: String, label: String, isAvailable: Bool, isOn: Bool) {
        self.id = id
        self.label = label
        self.isAvailable = isAvailable
        self.isOn = isOn
    }
}
