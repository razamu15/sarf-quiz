// What the Stats | History page holds: the two segments' models, and which one is showing.

import Observation

// CHOICE: the page makes both segments' models once and holds them for as long as it is
// up, whichever segment shows, so switching never makes a model again or reads anything.
/// The Stats segment's model, the History segment's model, and the segment showing.
/// Stats is showing first, and alone while the History setting is off.
///
///     model.segment = .history        // the Stats model is kept, with what it read
///     model.shownSegment              // .history, or .stats with Show history off
///
/// Used by: the Stats | History screen; AppModel.makeStatsAndHistoryModel.
@MainActor @Observable
final class StatsAndHistoryModel {
    let stats: StatsModel
    let history: HistoryListModel
    /// The segment last picked. The control keeps it while History is hidden.
    var segment: StatsAndHistorySegment = .stats
    /// A function and not a value, because the setting can change while the page is up.
    @ObservationIgnored private let readShowsHistory: @MainActor () -> Bool

    init(stats: StatsModel, history: HistoryListModel, showsHistory: @escaping @MainActor () -> Bool) {
        self.stats = stats
        self.history = history
        readShowsHistory = showsHistory
    }

    /// Whether the page has its History segment and the control over it.
    ///
    /// Used by: the Stats | History screen.
    var showsHistory: Bool { readShowsHistory() }

    /// The segment drawn: the one picked, or Stats while History is hidden.
    ///
    /// Used by: the Stats | History screen; StatsAndHistoryTests.
    var shownSegment: StatsAndHistorySegment { showsHistory ? segment : .stats }
}

extension AppModel {
    /// A new page model over a new Stats model and a new History list model.
    ///
    /// Used by: the Stats | History screen, once, in its state; AppModelStatsAndHistoryTests.
    func makeStatsAndHistoryModel() -> StatsAndHistoryModel {
        StatsAndHistoryModel(stats: makeStatsModel(), history: makeHistoryListModel(),
                             showsHistory: { [settings] in settings.showsHistory })
    }
}
