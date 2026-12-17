// What the welcome screen shows and does: its example, the beat of its intro, and its Start.

import Observation

/// The welcome screen's example, the beat its intro is on, and its one button. The intro
/// starts on the wordmark and moves on one beat at a time until it settles. Start takes
/// the welcome down onto Home and saves it as left, through the app model.
///
///     model.example         يَكْتُبُونَ, its facts and the pick beside it
///     model.introPhase      .logo → .tagline → … → .learnFromEveryMistake
///     model.start()         Home; the welcome is down
///
/// Used by: the welcome screen (keeps one in its state), AppModel.makeWelcomeModel();
/// WelcomeModelTests.
@MainActor @Observable
final class WelcomeModel {
    /// What the three steps show.
    let example: WelcomeExample

    /// The intro's beat on screen. A new model starts on the wordmark, so the intro plays
    /// each time the welcome shows.
    private(set) var introPhase: WelcomeIntroPhase = .logo

    @ObservationIgnored private let leave: @MainActor () -> Void

    /// - Parameters:
    ///   - example: what the steps show.
    ///   - leave: takes the welcome down onto Home.
    init(example: WelcomeExample, leave: @escaping @MainActor () -> Void) {
        self.example = example
        self.leave = leave
    }

    /// Moves the intro on to its next beat; on the last it stays.
    ///
    /// Used by: the welcome screen, when a beat's hold runs out and on a tap.
    func advanceIntro() {
        guard let next = introPhase.next else { return }
        introPhase = next
    }

    /// Takes the welcome down onto Home.
    ///
    /// Used by: the welcome screen's Start.
    func start() {
        leave()
    }
}
