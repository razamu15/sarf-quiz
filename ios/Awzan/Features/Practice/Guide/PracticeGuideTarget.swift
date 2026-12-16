// What on the Practice screen a tour step can light: a card, the ⓘ, or the length and Start.

/// A part of the Practice screen a tour step lights. The screen reports where each is
/// drawn, and the tour's layer cuts its hole there.
///
///     card(.verbs)       the Which verbs card
///     infoButton         the ⓘ at the start of the floating row
///     lengthAndStart     the 5 | 15 | ∞ capsule and Start, together
///
/// Used by: PracticeGuidePlace (what a step lights), PracticeGuideFrames (where each is),
/// the Practice screen (reports them), PracticeGuideLayer; PracticeGuideWordingTests.
enum PracticeGuideTarget: Hashable, Sendable {
    case card(PracticeCard)
    case infoButton
    case lengthAndStart
}
