// The two reads Home makes of saved history, each a function so a test can make one fail.

import Foundation
import SarfQuiz

// CHOICE: the reads are handed in as functions, as the stats service gives them,
// so a test reads a real store and makes either read fail.
/// What Home reads of saved history, as StatsService answers it.
///
///     HomeHistoryReads(stats: app.stats)              the app's
///     reads.lastDrillPreset = { throw … }             a test's failed read
///
/// Used by: HomeModel (reads each when Home is shown), AppModel.makeHomeModel,
/// HomeRig, HomeModelTests.
@MainActor
struct HomeHistoryReads {
    var lastDrillPreset: @MainActor () throws -> DrillPreset?
    /// How many questions are saved, one per answer.
    var storedQuestionCount: @MainActor () throws -> Int

    /// The stats service's own reads.
    ///
    /// Used by: AppModel.makeHomeModel(); HomeRig, over a test's history.
    init(stats: StatsService) {
        lastDrillPreset = stats.lastDrillPreset
        storedQuestionCount = stats.storedQuestionCount
    }
}
