// A question kind a Practice setup no longer asks, and the reason, both in the rule's own words.

/// One kind the setup will not ask, with the reason, which names the axis to widen to
/// get it back. Both are the rule's own words, printed as given.
///
///     RetiredQuestionKind("Iʿrāb", reason: "iʿrāb needs the muḍāriʿ in more than one state")
///
/// Used by: SetupBar, which prints one line each; the gallery's PracticeHomeBench;
/// SetupBarTests.
public struct RetiredQuestionKind: Equatable, Sendable {
    /// The rule's label: `Voice`.
    public let label: String
    /// The rule's reason: `only one voice reachable`.
    public let reason: String

    public init(_ label: String, reason: String) {
        self.label = label
        self.reason = reason
    }
}
