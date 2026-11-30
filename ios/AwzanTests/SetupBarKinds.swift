// The live kinds the setup-bar tests hand a bar: the glossary's names, and a stand-in for tests that only need words to tell apart.

@testable import Awzan

extension SetupBarAsks.Kind {
    static let form = SetupBarAsks.Kind(label: "Form", shortLabel: "Form")
    static let tense = SetupBarAsks.Kind(label: "Tense", shortLabel: "Tense")
    static let mood = SetupBarAsks.Kind(label: "Iʿrāb", shortLabel: "Iʿrāb")
    static let voice = SetupBarAsks.Kind(label: "Voice", shortLabel: "Voice")
    static let doer = SetupBarAsks.Kind(label: "Who the doer can be", shortLabel: "Doer")
    static let gender = SetupBarAsks.Kind(label: "Gender", shortLabel: "Gender")
    static let person = SetupBarAsks.Kind(label: "Person", shortLabel: "Person")
    static let number = SetupBarAsks.Kind(label: "Number", shortLabel: "Number")
    static let derivedPick = SetupBarAsks.Kind(label: "Pick the derivative", shortLabel: "Derivative")
    static let derivedKind = SetupBarAsks.Kind(label: "Which derivative it is", shortLabel: "Kind")
    static let derivedForm = SetupBarAsks.Kind(label: "Which form it is from", shortLabel: "Source form")
}

extension SetupBarAsks {
    /// Live kinds whose short label is their label, for a test that only needs words to
    /// tell apart, not the glossary's.
    ///
    ///     .liveKinds(named: ["Form", "Tense"])
    ///
    /// Used by: SetupBarTests, SetupBarAsksTests.
    static func liveKinds(named names: [String]) -> SetupBarAsks {
        .liveKinds(names.map { Kind(label: $0, shortLabel: $0) })
    }
}
