// What a pill says: its English, and its Arabic when the fact has one.

/// A pill's words, as a value a screen can work out and a test can read without
/// drawing.
///
///     PillLabel("Sound", arabic: "سَالِم")
///     PillLabel("Forms I, II, X")
///
/// Used by: Pill, which draws one; DisclosureCard, for the answer it shows closed;
/// Practice's card answers; the gallery's PracticeHomeBench; PillLabelTests.
public struct PillLabel: Equatable, Sendable {
    /// The English half, or the whole label: `Forms I–IV`.
    public let english: String
    /// The Arabic half, if the fact has one: `سَالِم`.
    public let arabic: String?

    public init(_ english: String, arabic: String? = nil) {
        self.english = english
        self.arabic = arabic
    }
}
