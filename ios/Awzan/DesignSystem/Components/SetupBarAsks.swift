// What a Practice setup will ask: the question kinds that are live, or a line saying none is.

/// What the setup bar says it asks. Either the kinds the setup asks (ticked in the
/// open panel, listed on the closed line), or, when none is live, one line saying so
/// in their place.
///
///     .liveKinds([Kind(label: "Form", shortLabel: "Form"),
///                 Kind(label: "Who the doer can be", shortLabel: "Doer")])
///     .nothing("Nothing — widen the selection")
///
/// CHOICE: the screen says which, and Start follows from it, so the kinds, the line
/// and the button can never disagree.
///
/// Used by: SetupBar and SetupBarSummary; the gallery's PracticeHomeBench; SetupBarAsksTests.
public enum SetupBarAsks: Equatable, Sendable {
    /// The live kinds, in the rules' order. Never empty.
    case liveKinds([Kind])
    /// No kind is live: the line printed instead of the ticks.
    case nothing(String)

    /// One live kind, named twice: in full for the open panel and the spoken line, and
    /// short for the collapsed line, where room is tight.
    ///
    ///     label "Who the doer can be"   shortLabel "Doer"
    ///
    /// CHOICE: both names are required, with no one-string form, so a kind can never
    /// quietly use its full name where the short one belongs.
    ///
    /// Used by: PracticeSetupBarSection, which makes them from the glossary; SetupBar
    /// (the pills), SetupBarSummary (the line); the gallery's PracticeHomeBench; the tests.
    public struct Kind: Equatable, Sendable {
        public let label: String
        public let shortLabel: String

        public init(label: String, shortLabel: String) {
            self.label = label
            self.shortLabel = shortLabel
        }
    }

    /// Whether Start can begin a quiz: only when a kind is live.
    ///
    /// Used by: SetupBar, to enable Start; SetupBarAsksTests.
    var canStart: Bool {
        switch self {
        case .liveKinds: true
        case .nothing: false
        }
    }
}
