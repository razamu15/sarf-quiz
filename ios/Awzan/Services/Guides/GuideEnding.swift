// How a guide's callouts ended: every step passed, or skipped.

/// How a guide's callouts ended. Either way they never show again.
///
///     finished   the last step was passed
///     skipped    Skip was tapped at some step
///
/// The raw values are stored: never rename one.
///
/// Used by: GuidesSeen (saves one per quiz type, and one for the Practice tour),
/// QuizGuide and PracticeGuide (end with one); GuidesSeenTests, QuizGuideTests, PracticeGuideTests.
enum GuideEnding: String, CaseIterable, Sendable {
    case finished
    case skipped
}
