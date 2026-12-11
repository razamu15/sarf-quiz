// How the student left the welcome screen: by its Start, or by a button an earlier build had.

/// How the student last left the welcome screen. Saved, so the screen shows only once.
///
///     started              Start
///     startedFirstDrill    Start my first drill, saved by earlier builds
///     lookedAroundFirst    Look around first, saved by earlier builds
///
/// The raw values are stored: never rename one. The two earlier ones are kept so a
/// student who left the welcome on an earlier build does not see it again.
///
/// Used by: GuidesSeen (saves the last one), WelcomeVisit.atLaunch(seen:),
/// AppModel.leaveWelcome(); GuidesSeenTests.
enum WelcomeExit: String, CaseIterable, Sendable {
    case started
    case startedFirstDrill
    case lookedAroundFirst
}
