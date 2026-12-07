// Why a quiz type has no callouts.

/// Why a quiz type has no callouts.
///
///     oneTapAnswersIt   the heading and the hint say what to tap, and one tap answers
///
/// Used by: QuizGuidePlan.noCallouts; QuizGuideWordingTests.
enum QuizGuideNoneReason: Equatable, Sendable {
    case oneTapAnswersIt
}
