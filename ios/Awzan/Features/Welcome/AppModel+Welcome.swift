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

    // CHOICE: both ways out land on Home, so a drill started from More's How it works
    // also ends on Home, as one from the first launch does.
    /// Takes the welcome screen down onto Home, at its root, and saves how it was left so
    /// it does not show at the next launch.
    ///
    /// Used by: the welcome's model, through makeWelcomeModel(); WelcomeVisitTests.
    func leaveWelcome(_ exit: WelcomeExit) {
        guidesSeen.leaveWelcome(exit)
        welcome = nil
        selectedTab = .home
        tabStacks.popToRoot(.home)
    }

    /// A new welcome model: يَكْتُبُونَ as its example, a Home model of its own for the
    /// Sound verbs drill, and the welcome taken down once that drill's quiz is up, or at
    /// Look around first.
    ///
    /// Used by: the welcome screen; WelcomeModelTests.
    func makeWelcomeModel() -> WelcomeModel {
        // Made as makeHomeModel() makes Home's, but its quiz takes the welcome down once up.
        let drills = HomeModel(
            historyReads: HomeHistoryReads(stats: stats), lexicon: lexicon, conjugation: conjugation,
            playableTypes: { self.playableTypes },
            offersStats: { self.settings.showsStatsAndHistory },
            openQuiz: { pool, sessionKind in
                let opening = self.openQuiz(drawingFrom: pool, as: sessionKind)
                switch opening {
                case .opened:                              self.leaveWelcome(.startedFirstDrill)
                // Nothing opened: the welcome stays up, and its Start says why.
                case .gaveNoQuestion, .anotherQuizShowing: break
                }
                return opening
            },
            quotes: HomeQuote.bundled)
        return WelcomeModel(
            example: WelcomeExample.make(from: .yaktubuna, lexicon: lexicon, conjugation: conjugation),
            drills: drills,
            lookAround: { self.leaveWelcome(.lookedAroundFirst) })
    }
}
