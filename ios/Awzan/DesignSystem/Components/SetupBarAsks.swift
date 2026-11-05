// What a Practice setup will ask: the question kinds that are live, or a line saying none is.

/// The live half of the setup bar's panel. Either the kinds the setup asks, each
/// ticked, or, when none is live, one line saying so in their place.
///
///     .liveKinds(["Form", "Tense", "Who the doer can be"])
///     .nothing("Nothing — widen the selection")
///
/// CHOICE: the screen says which, and Start follows from it, so the ticks, the line
/// and the button can never disagree.
///
/// Used by: SetupBar; the gallery's PracticeHomeBench; SetupBarAsksTests.
public enum SetupBarAsks: Equatable, Sendable {
    /// The live kinds, by their rule's own label, in the rules' order. Never empty.
    case liveKinds([String])
    /// No kind is live: the line printed instead of the ticks.
    case nothing(String)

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
