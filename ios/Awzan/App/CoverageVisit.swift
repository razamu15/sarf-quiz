// Why the questions about what the student has covered are up: never answered, or opened from the app.

import SarfQuiz

/// Why the coverage questions are over the app.
///
///     firstLaunch   the level question, then the list; its Start lands on Home
///     fromApp       the list alone, opened from Home, Practice or More; Done goes back there
///
/// Used by: AppModel.coverageVisit (nil when they are not up), openCoverageList(),
/// StartingPointModel, RootView; CoverageVisitTests.
enum CoverageVisit: Equatable, Sendable {
    case firstLaunch
    case fromApp

    /// The questions a launch opens with: due once the welcome has been left and until a
    /// coverage is saved. Someone updating left the welcome long ago, so they see them at
    /// launch.
    ///
    ///     welcome not left yet                   nil, as its Start leads to them
    ///     welcome left, no coverage saved        firstLaunch
    ///     a coverage saved                       nil
    ///     guides held back for a screenshot      nil
    ///
    /// Used by: AppModel's init, leaveWelcome(); CoverageVisitTests.
    static func atLaunch(seen welcomeExit: WelcomeExit?, coverage: Coverage?,
                         inThisLaunch guides: GuidesInThisLaunch) -> CoverageVisit? {
        switch guides {
        case .heldBack:       return nil
        case .shownUntilSeen: return welcomeExit != nil && coverage == nil ? .firstLaunch : nil
        }
    }
}
