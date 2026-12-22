// Home's model, as the app makes it from its history, its verbs and its quiz cover; and where Home's rows lead.

import Foundation

extension AppModel {
    // CHOICE: the Home screen keeps the model in its state, not the app model:
    // its Start puts up the app model's own quiz cover, so the app model has to
    // exist before the Home model is made.
    /// A new Home model that reads the app's saved history, finds each drill's
    /// words in its lexicon and service, follows what the student has covered, and
    /// starts a quiz through `openQuiz`.
    ///
    /// Used by: the Home screen; AppModelHomeTests.
    func makeHomeModel() -> HomeModel {
        HomeModel(historyReads: HomeHistoryReads(stats: stats), lexicon: lexicon, conjugation: conjugation,
                  playableTypes: { self.playableTypes },
                  coverage: { self.coverage.coverage },
                  offersStats: { self.settings.showsStatsAndHistory },
                  openQuiz: { self.openQuiz(drawingFrom: $0, as: $1) },
                  quotes: HomeQuote.bundled)
    }

    // CHOICE: the weak spots row pushes the Stats page over Home, as More's row
    // pushes it over More: the same page, opened on Stats, and its back chevron
    // comes back to Home.
    /// Takes the student where a Home row leads. A tab is switched to as a tap on
    /// the tab bar does, and finds the tab as it was left.
    ///
    ///     .practice   the Practice tab
    ///     .tables     the Tables tab
    ///     .stats      the Stats page, pushed over Home
    ///
    /// Used by: the Home screen, for each row's tap; AppModelHomeTests.
    func go(to destination: HomeDestination) {
        switch destination {
        case .practice: selectedTab = .practice
        case .tables:   selectedTab = .tables
        case .stats:    tabStacks.home = .statsAndHistory
        }
    }
}
