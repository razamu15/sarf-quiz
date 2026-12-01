// The five reads Home makes of saved history, each a function so a test can make one fail.

import Foundation
import SarfQuiz

// CHOICE: the reads are handed in as functions, as the stats service gives them,
// so a test reads a real store and makes any one read fail.
/// What Home reads of saved history, as StatsService answers it.
///
///     HomeStatsReads(stats: app.stats)          the app's
///     reads.dayStreak = { _ in throw … }        a test's failed streak
///
/// Used by: HomeModel (reads each when Home is shown), AppModel.makeHomeModel,
/// HomeModelTests.
@MainActor
struct HomeStatsReads {
    var dayStreak: @MainActor (Date) throws -> Int
    var questionsThisWeek: @MainActor (Date) throws -> Int
    var overallAccuracy: @MainActor () throws -> Accuracy?
    var weakestCategory: @MainActor (_ minimumAnswers: Int) throws -> CategoryAccuracy?
    var lastDrillPreset: @MainActor () throws -> DrillPreset?

    /// The stats service's own reads.
    ///
    /// Used by: AppModel.makeHomeModel(); HomeRig, over a test's history.
    init(stats: StatsService) {
        dayStreak = stats.dayStreak(asOf:)
        questionsThisWeek = stats.questionsThisWeek(asOf:)
        overallAccuracy = stats.overallAccuracy
        weakestCategory = stats.weakestCategory(minimumAnswers:)
        lastDrillPreset = stats.lastDrillPreset
    }
}
