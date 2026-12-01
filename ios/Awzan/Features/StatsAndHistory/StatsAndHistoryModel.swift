// What the Stats | History page holds: the two segments' models, and which one is showing.

import Observation

// CHOICE: the page makes both segments' models once and holds them for as long as it is
// up, whichever segment shows, so switching never makes a model again or reads anything.
/// The Stats segment's model, the History segment's model, and the segment showing.
/// Stats is showing first.
///
///     model.segment = .history        // the Stats model is kept, with what it read
///     model.segment = .stats
///
/// Used by: the Stats | History screen; AppModel.makeStatsAndHistoryModel.
@MainActor @Observable
final class StatsAndHistoryModel {
    let stats: StatsModel
    let history: HistoryListModel
    var segment: StatsAndHistorySegment = .stats

    init(stats: StatsModel, history: HistoryListModel) {
        self.stats = stats
        self.history = history
    }
}

extension AppModel {
    /// A new page model over a new Stats model and a new History list model.
    ///
    /// Used by: the Stats | History screen, once, in its state; AppModelStatsAndHistoryTests.
    func makeStatsAndHistoryModel() -> StatsAndHistoryModel {
        StatsAndHistoryModel(stats: makeStatsModel(), history: makeHistoryListModel())
    }
}
