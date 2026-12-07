// How the student left the welcome screen: into the first drill, or to look around.

/// Which of the welcome screen's two buttons the student last left it by. Saved, so
/// the screen shows only once.
///
///     startedFirstDrill    Start my first drill
///     lookedAroundFirst    Look around first
///
/// The raw values are stored: never rename one.
///
/// Used by: GuidesSeen (saves the last one), WelcomeVisit.atLaunch(seen:), the welcome
/// screen's model; GuidesSeenTests.
enum WelcomeExit: String, CaseIterable, Sendable {
    case startedFirstDrill
    case lookedAroundFirst
}
