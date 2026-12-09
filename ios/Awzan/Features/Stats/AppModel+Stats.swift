// The stats segment's model, as the app makes it from its history store, its verbs and its quiz cover.

import Foundation

extension AppModel {
    // CHOICE: the screen that shows the segment keeps the model in its state, not
    // the app model, as Home does: Drill these now puts up the app model's own quiz
    // cover, so the app model has to exist before the stats model is made.
    /// A new stats model that reads the app's saved history off the main actor, in
    /// the calendar Home and Results count days in, and drills the weakest spot
    /// through `openWeakSpotDrill`.
    ///
    ///     @State private var stats = app.makeStatsModel()
    ///     StatsSegment(model: stats)
    ///
    /// Used by: the Stats | History screen, which keeps one in its state;
    /// AppModelStatsTests.
    func makeStatsModel() -> StatsModel {
        let container = historyContainer
        let calendar = stats.calendar
        return StatsModel(
            readHistory: { readAt in try await StatsSnapshot.read(from: container, calendar: calendar, readAt: readAt) },
            weakSpotsReset: weakSpotsReset, lexicon: lexicon, conjugation: conjugation,
            playableTypes: { self.playableTypes },
            openWeakSpotDrill: { self.openWeakSpotDrill(drawingFrom: $0, drilling: $1) },
            quizIsShowing: { self.quizCover != nil }, doerRowName: { self.settings[.doerRowName] },
            now: Date.init)
    }
}
