// Whether this launch shows the guides to someone who has not seen them.

/// Whether the welcome screen and the quiz callouts may show in this launch.
///
///     shownUntilSeen   every launch: each shows until it is seen
///     heldBack         a debug launch switch opened the app for a screenshot
///
/// Used by: AppModel (holds it for the launch), QuizGuide.starting(for:seen:inThisLaunch:);
/// QuizGuideTests, WelcomeVisitTests.
enum GuidesInThisLaunch: Sendable {
    case shownUntilSeen
    case heldBack
}
