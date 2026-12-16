// One step of the Practice tour: where its box goes, its bold line and its sentence.

/// One step of the Practice tour.
///
///     pointsAt(.card(.verbs))   Which verbs   Then narrow down which type of verbs the quiz should include.
///
/// Used by: PracticeGuideWording (writes them), PracticeGuide (walks them),
/// PracticeGuideLayer (draws one); PracticeGuideWordingTests.
struct PracticeGuideStep: Equatable, Sendable {
    let place: PracticeGuidePlace
    /// The bold line.
    let title: String
    /// The plain sentence under it.
    let line: String
}
