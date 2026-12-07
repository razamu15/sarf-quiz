// The words the welcome screen writes, kept apart from the view so they can be tested without drawing anything.

/// The welcome screen's own words. Its title is the app's tagline, its example's
/// labels the glossary's, and its tip the quiz's own.
///
/// Used by: the welcome screen and its steps, More's How it works row; WelcomeWordingTests.
enum WelcomeWording {
    /// The three steps' headings, in order.
    static let seeAWord = "You see a word"
    static let sayWhatItIs = "You say what it is"
    static let seeWhy = "You see why"

    static let startFirstDrill = "Start my first drill"
    static let lookAroundFirst = "Look around first"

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
