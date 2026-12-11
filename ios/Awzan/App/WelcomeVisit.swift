// Why the welcome screen is up: the first launch, or More's How it works.

/// Why the welcome screen is over the app. Its Start does the same either way.
///
///     firstLaunch   nobody has left it yet, on this install
///     fromMore      More's How it works row opened it again
///
/// Used by: AppModel.welcome (nil when it is not up), RootView; WelcomeVisitTests.
enum WelcomeVisit: Equatable, Sendable {
    case firstLaunch
    case fromMore

    /// The welcome a launch opens with: the first launch's until it has been left
    /// once, then none. Someone updating from a version without it has never left
    /// it, so they see it once too.
    ///
    ///     never left         firstLaunch
    ///     left by Start      nil
    ///
    /// Used by: AppModel's init; WelcomeVisitTests.
    static func atLaunch(seen welcomeExit: WelcomeExit?) -> WelcomeVisit? {
        switch welcomeExit {
        case nil:                                                    return .firstLaunch
        case .started?, .startedFirstDrill?, .lookedAroundFirst?:    return nil
        }
    }
}
