// The welcome screen's three numbered steps, each with its number, heading and the line under it.

/// One of the three steps of a question the welcome screen walks through, in order.
///
///     readAVerb               ① Read an Arabic verb
///     breakItDown             ② Break it down · Pick its tense, gender, person and number.
///     learnFromEveryMistake   ③ Learn from every mistake · Compare side by side to see what’s wrong.
///
/// Used by: WelcomeIntroPhase (which steps a beat shows), WelcomeStepView (draws one);
/// WelcomeIntroPhaseTests, WelcomeWordingTests.
enum WelcomeStep: CaseIterable, Identifiable {
    case readAVerb
    case breakItDown
    case learnFromEveryMistake

    var id: Self { self }

    /// The number in the step's circle.
    var number: Int {
        switch self {
        case .readAVerb: 1
        case .breakItDown: 2
        case .learnFromEveryMistake: 3
        }
    }

    /// The step's heading.
    var heading: String {
        switch self {
        case .readAVerb: WelcomeWording.readAVerb
        case .breakItDown: WelcomeWording.breakItDown
        case .learnFromEveryMistake: WelcomeWording.learnFromEveryMistake
        }
    }

    /// The muted line under the heading; nil for the first step, whose word is its own example.
    var line: String? {
        switch self {
        case .readAVerb: nil
        case .breakItDown: WelcomeWording.breakItDownLine
        case .learnFromEveryMistake: WelcomeWording.learnFromEveryMistakeLine
        }
    }
}
