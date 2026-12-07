// The callout on screen now, with its place among the type's steps.

/// The callout to draw now, and which step it is of how many.
///
///     Pick one chip in each row   1 of 3   not last
///
/// Used by: QuizGuide.shownStep(at:) (makes it), QuizGuideLayer and QuizGuideCard (draw it);
/// QuizGuideTests.
struct QuizGuideShownStep: Equatable, Sendable {
    let callout: QuizGuideCallout
    /// Its place, from 1.
    let number: Int
    /// How many steps the type has.
    let count: Int

    /// Whether its Next ends the callouts.
    var isLast: Bool { number == count }
}
