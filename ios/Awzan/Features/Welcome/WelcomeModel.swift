// What the welcome screen shows and does: its example, and its Start.

import Observation

/// The welcome screen's example and its one button. Start takes the welcome down onto
/// Home and saves it as left, through the app model.
///
///     model.example     يَكْتُبُونَ, its facts, the pick beside it and the tip
///     model.start()     Home; the welcome is down
///
/// Used by: the welcome screen (keeps one in its state), AppModel.makeWelcomeModel();
/// WelcomeModelTests.
@MainActor @Observable
final class WelcomeModel {
    /// What the three steps show.
    let example: WelcomeExample

    @ObservationIgnored private let leave: @MainActor () -> Void

    /// - Parameters:
    ///   - example: what the steps show.
    ///   - leave: takes the welcome down onto Home.
    init(example: WelcomeExample, leave: @escaping @MainActor () -> Void) {
        self.example = example
        self.leave = leave
    }

    /// Takes the welcome down onto Home.
    ///
    /// Used by: the welcome screen's Start.
    func start() {
        leave()
    }
}
