// The beats the welcome screen's intro plays, in order, how long each holds, and what each shows.

/// One beat of the welcome screen's intro. It plays from the wordmark alone to the three
/// steps stacked under the header, and stays on `settled`. A tap moves it on early.
///
///     logo → tagline → readAVerb → breakItDown → learnFromEveryMistake → settled
///     the wordmark   + the tagline   header at the top, one step under it   all three
///
/// Used by: WelcomeModel (keeps the one shown), the welcome screen; WelcomeIntroPhaseTests,
/// WelcomeModelTests.
enum WelcomeIntroPhase: CaseIterable, Equatable {
    case logo
    case tagline
    case readAVerb
    case breakItDown
    case learnFromEveryMistake
    case settled

    /// The beat after this one; nil for `settled`, which stays.
    var next: WelcomeIntroPhase? {
        switch self {
        case .logo: .tagline
        case .tagline: .readAVerb
        case .readAVerb: .breakItDown
        case .breakItDown: .learnFromEveryMistake
        case .learnFromEveryMistake: .settled
        case .settled: nil
        }
    }

    // CHOICE: short beats for the wordmark and the tagline, 2.5 s for each step, so the
    // whole intro plays in about ten seconds.
    /// How long the beat holds before the next one; nil for `settled`, which stays.
    var hold: Duration? {
        switch self {
        case .logo: .milliseconds(1200)
        case .tagline: .milliseconds(1400)
        case .readAVerb, .breakItDown, .learnFromEveryMistake: .milliseconds(2500)
        case .settled: nil
        }
    }

    /// Where the wordmark and tagline sit: in the middle while they are all there is,
    /// at the top once a step shows under them.
    var headerPlace: WelcomeHeaderPlace {
        switch self {
        case .logo, .tagline: .middle
        case .readAVerb, .breakItDown, .learnFromEveryMistake, .settled: .top
        }
    }

    /// Whether the tagline shows under the wordmark; only the first beat holds it back.
    var showsTagline: Bool {
        switch self {
        case .logo: false
        case .tagline, .readAVerb, .breakItDown, .learnFromEveryMistake, .settled: true
        }
    }

    /// The steps under the header, in order: none, one alone, or all three once settled.
    var shownSteps: [WelcomeStep] {
        switch self {
        case .logo, .tagline: []
        case .readAVerb: [.readAVerb]
        case .breakItDown: [.breakItDown]
        case .learnFromEveryMistake: [.learnFromEveryMistake]
        case .settled: WelcomeStep.allCases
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
