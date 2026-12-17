// The beats the welcome screen's intro plays, in order, how long each holds, and what each shows.

/// One beat of the welcome screen's intro. It plays from the wordmark alone to the three
/// steps under the header, each step joining the ones before it, and stays on the last.
/// A tap moves it on early.
///
///     logo → tagline → readAVerb → breakItDown → learnFromEveryMistake
///     the wordmark   + the tagline   header at the top, step 1   + step 2   + step 3, and stays
///
/// Used by: WelcomeModel (keeps the one shown), the welcome screen; WelcomeIntroPhaseTests,
/// WelcomeModelTests.
enum WelcomeIntroPhase: CaseIterable, Equatable {
    case logo
    case tagline
    case readAVerb
    case breakItDown
    /// The last beat, which stays: all three steps.
    case learnFromEveryMistake

    /// The beat after this one; nil for the last, which stays.
    var next: WelcomeIntroPhase? {
        switch self {
        case .logo: .tagline
        case .tagline: .readAVerb
        case .readAVerb: .breakItDown
        case .breakItDown: .learnFromEveryMistake
        case .learnFromEveryMistake: nil
        }
    }

    // CHOICE: short beats for the wordmark and the tagline, 2.5 s for each step to be read
    // before the next joins it, so the whole intro plays in about eight seconds.
    /// How long the beat holds before the next one; nil for the last, which stays.
    var hold: Duration? {
        switch self {
        case .logo: .milliseconds(1200)
        case .tagline: .milliseconds(1400)
        case .readAVerb, .breakItDown: .milliseconds(2500)
        case .learnFromEveryMistake: nil
        }
    }

    /// Where the wordmark and tagline sit: in the middle while they are all there is,
    /// at the top once a step shows under them.
    var headerPlace: WelcomeHeaderPlace {
        switch self {
        case .logo, .tagline: .middle
        case .readAVerb, .breakItDown, .learnFromEveryMistake: .top
        }
    }

    /// Whether the tagline shows under the wordmark; only the first beat holds it back.
    var showsTagline: Bool {
        switch self {
        case .logo: false
        case .tagline, .readAVerb, .breakItDown, .learnFromEveryMistake: true
        }
    }

    /// The steps shown so far, in order; each beat adds one and keeps the ones before it.
    var shownSteps: [WelcomeStep] {
        switch self {
        case .logo, .tagline: []
        case .readAVerb: [.readAVerb]
        case .breakItDown: [.readAVerb, .breakItDown]
        case .learnFromEveryMistake: [.readAVerb, .breakItDown, .learnFromEveryMistake]
        }
    }
}

/// Where the welcome screen's wordmark and tagline sit on the screen.
///
/// Used by: WelcomeIntroPhase.headerPlace, the welcome screen.
enum WelcomeHeaderPlace: Equatable {
    /// Vertically in the middle, with nothing under it.
    case middle
    /// At the top, with the steps under it.
    case top
}
