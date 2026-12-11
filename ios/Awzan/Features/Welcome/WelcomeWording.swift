// The words the welcome screen writes, kept apart from the view so they can be tested without drawing anything.

/// The welcome screen's own words. Its title is the app's tagline, its example's
/// labels the glossary's, its column heads the Why? card's, and its tip the quiz's own.
///
/// Used by: the welcome screen and its steps, More's How it works row; WelcomeWordingTests.
enum WelcomeWording {
    /// The three steps' headings, in order, each with the muted line under it where it
    /// has one. The first step's word is its own example, so it has no line.
    static let readAVerb = "Read an Arabic verb"
    static let breakItDown = "Break it down"
    static let breakItDownLine = "Pick its tense, iʿrāb and pronoun."
    static let learnFromEachMiss = "Learn from each miss"
    static let learnFromEachMissLine = "Your pick sits beside the right answer."

    /// The one button, which goes to Home.
    static let start = "Start"

    /// More's row that opens the screen again.
    static let howItWorksRow = "How it works"
    static let howItWorksSubtitle = "What a drill asks, in three steps"

    /// What a screen reader says before a step's heading: `Step 1`.
    ///
    /// Used by: the welcome screen's steps.
    static func stepNumber(_ number: Int) -> String {
        "Step \(number)"
    }
}
