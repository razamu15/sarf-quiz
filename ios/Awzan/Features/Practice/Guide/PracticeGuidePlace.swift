// Where a Practice tour step's box goes: the middle of the screen, beside a part it lights, or beside a card it opens.

/// Where a tour step's box goes, and what it lights.
///
///     middle              a box in the middle; nothing lit
///     pointsAt(.verbs)    beside the Which verbs card, lit
///     opens(.charts)      the charts card opened by the tour, lit; closed again after
///
/// Used by: PracticeGuideStep, PracticeGuideLayer (places the box), the Practice screen
/// (opens the card); PracticeGuideWordingTests.
enum PracticeGuidePlace: Hashable, Sendable {
    case middle
    case pointsAt(PracticeGuideTarget)
    case opens(PracticeCard)
}
