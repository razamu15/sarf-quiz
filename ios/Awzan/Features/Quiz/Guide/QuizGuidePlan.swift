// A quiz type's callouts: its steps in order, or none, and why.

/// What a quiz type's first question shows: its callouts in order, or none, with the
/// reason it needs none.
///
///     identify      callouts([the first row, Check, after Check])
///     fromMeaning   noCallouts(.oneTapAnswersIt)
///
/// Used by: QuizGuideWording.plan(for:) (one per quiz type), QuizGuide.starting(for:seen:inThisLaunch:);
/// QuizGuideWordingTests.
enum QuizGuidePlan: Equatable, Sendable {
    case callouts([QuizGuideStep])
    case noCallouts(QuizGuideNoneReason)
}
