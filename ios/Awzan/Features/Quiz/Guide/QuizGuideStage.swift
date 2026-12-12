// Where the question on the Quiz screen stands, as the callouts read it: asked, or checked and how it went.

/// What the question on screen is waiting for, and once checked, how it went and
/// whether its missed rows have Explain buttons. A callout shows only at its own stage.
///
///     asked                          picks or typing; Check not yet tapped
///     checkedRight                   right
///     checkedMissed                  wrong, with no Explain button on screen
///     checkedMissedWithWhyButtons    wrong, and a missed row has an Explain button
///
/// Used by: QuizModel.guideStage(hasWhyButtons:) (works it out), QuizGuide (picks the
/// step for it); QuizGuideTests.
enum QuizGuideStage: Equatable, Sendable {
    case asked
    case checkedRight
    case checkedMissed
    case checkedMissedWithWhyButtons
}
