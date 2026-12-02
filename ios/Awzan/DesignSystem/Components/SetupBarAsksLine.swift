// What the setup bar's asks line needs beyond the count: its heading, the kinds not asked, and whether it is open.

import SwiftUI

/// The setup bar's line saying what a setup asks, and the panel it opens to. Only
/// the `asksLine` layout has one.
///
///     SetupBarAsksLine(heading: "This setup asks",
///                      retired: [RetiredQuestionKind("Voice", reason: "only one voice reachable")],
///                      notAsked: "1 not asked", disclosure: words, isExpanded: $isExpanded)
///
/// Used by: SetupBarMode.asksLine; SetupBar, which draws it; PracticeSetupBarSection,
/// which fills it; the gallery's PracticeHomeBench; SetupBarTests.
public struct SetupBarAsksLine {
    /// The open panel's label: `This setup asks`.
    public let heading: String
    /// The kinds not asked, each with its reason, in the rules' order.
    public let retired: [RetiredQuestionKind]
    /// The closed line's note for them: `2 not asked`; nil when none is retired.
    public let notAsked: String?
    /// What a screen reader says for open and closed.
    public let disclosure: DisclosureWords
    /// Whether the panel is open. The screen owns it and starts it closed.
    public let isExpanded: Binding<Bool>

    public init(heading: String, retired: [RetiredQuestionKind], notAsked: String?,
                disclosure: DisclosureWords, isExpanded: Binding<Bool>) {
        self.heading = heading
        self.retired = retired
        self.notAsked = notAsked
        self.disclosure = disclosure
        self.isExpanded = isExpanded
    }
}
