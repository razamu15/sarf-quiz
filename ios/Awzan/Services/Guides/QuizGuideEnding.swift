// How a quiz type's callouts ended: every step passed, or skipped.

/// How the callouts of one quiz type ended. Either way they never show again for it.
///
///     finished   the last step was passed
///     skipped    Skip was tapped at some step
///
/// The raw values are stored: never rename one.
///
/// Used by: GuidesSeen (saves one per quiz type), QuizGuide (ends with one);
/// GuidesSeenTests, QuizGuideTests.
enum QuizGuideEnding: String, CaseIterable, Sendable {
    case finished
    case skipped
}
