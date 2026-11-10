// Home's model, as the app makes it from its history, its verbs and its quiz cover.

import Foundation

extension AppModel {
    // CHOICE: the Home screen keeps the model in its state, not the app model:
    // its Start puts up the app model's own quiz cover, so the app model has to
    // exist before the Home model is made.
    /// A new Home model that reads the app's saved history, finds each drill's
    /// words in its lexicon and service, and starts a drill through `openQuiz`.
    ///
    /// Used by: the Home screen; AppModelHomeTests.
    func makeHomeModel() -> HomeModel {
        HomeModel(statsReads: HomeStatsReads(stats: stats), lexicon: lexicon, conjugation: conjugation,
                  playableTypes: { self.playableTypes },
                  openQuiz: { self.openQuiz(drawingFrom: $0, as: $1) },
                  quotes: HomeQuote.bundled, now: Date.init)
    }
}
