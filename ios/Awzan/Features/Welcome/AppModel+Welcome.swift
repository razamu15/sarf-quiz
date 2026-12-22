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

    // CHOICE: Start lands on Home from More's How it works too, as it does once the
    // coverage questions are answered.
    /// Takes the welcome screen down and saves it as left, so it does not show at the next
    /// launch. A student never asked what they have covered is asked now; the tabs under the
    /// questions, and everyone else, are on Home at its root.
    ///
    /// Used by: the welcome's model, through makeWelcomeModel(); WelcomeVisitTests,
    /// CoverageVisitTests.
    func leaveWelcome() {
        guidesSeen.leaveWelcome(.started)
        welcome = nil
        coverageVisit = CoverageVisit.atLaunch(seen: guidesSeen.welcomeExit, coverage: coverage.coverage,
                                               inThisLaunch: guidesInThisLaunch)
        selectedTab = .home
        tabStacks.popToRoot(.home)
    }

    /// A new welcome model: كَتَبُوا as its example, and Start taking the welcome down.
    ///
    /// Used by: the welcome screen; WelcomeModelTests.
    func makeWelcomeModel() -> WelcomeModel {
        WelcomeModel(
            example: WelcomeExample.make(from: .katabu, lexicon: lexicon, conjugation: conjugation),
            leave: { self.leaveWelcome() })
    }
}
