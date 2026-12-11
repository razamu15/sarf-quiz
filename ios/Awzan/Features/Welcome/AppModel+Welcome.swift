// How the app puts the welcome screen up and takes it down, and the welcome's model.

import SarfCore
import SarfQuiz

extension AppModel {
    /// Puts the welcome screen up again, over every tab.
    ///
    /// Used by: More's How it works row; WelcomeVisitTests.
    func openWelcome() {
        welcome = .fromMore
    }

    // CHOICE: Start lands on Home from More's How it works too, as it does at the first launch.
    /// Takes the welcome screen down onto Home, at its root, and saves it as left so it
    /// does not show at the next launch.
    ///
    /// Used by: the welcome's model, through makeWelcomeModel(); WelcomeVisitTests.
    func leaveWelcome() {
        guidesSeen.leaveWelcome(.started)
        welcome = nil
        selectedTab = .home
        tabStacks.popToRoot(.home)
    }

    /// A new welcome model: يَكْتُبُونَ as its example, and Start taking the welcome down.
    ///
    /// Used by: the welcome screen; WelcomeModelTests.
    func makeWelcomeModel() -> WelcomeModel {
        WelcomeModel(
            example: WelcomeExample.make(from: .yaktubuna, lexicon: lexicon, conjugation: conjugation),
            leave: { self.leaveWelcome() })
    }
}
