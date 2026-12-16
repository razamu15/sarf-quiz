// The tour step on screen now, with its place among the steps.

/// The tour step to draw now, and which step it is of how many.
///
///     Which verbs   3 of 7
///
/// Used by: PracticeGuide.shownStep (makes it), PracticeGuideLayer (draws it), the
/// Practice screen (opens a card for it, blurs what it doesn't light); PracticeGuideTests.
struct PracticeGuideShownStep: Equatable, Sendable {
    let step: PracticeGuideStep
    /// Its place, from 1.
    let number: Int
    /// How many steps this tour has.
    let count: Int

    /// Whether this step lights `target`; every other part of the screen is blurred.
    ///
    ///     pointsAt(.infoButton), .infoButton     true
    ///     opens(.charts), .card(.charts)         true
    ///     middle, anything                       false
    ///
    /// Used by: the Practice screen and its floating row, to blur what isn't lit; PracticeGuideTests.
    func lights(_ target: PracticeGuideTarget) -> Bool {
        switch step.place {
        case .middle:               return false
        case .pointsAt(let lit):    return lit == target
        case .opens(let card):      return target == .card(card)
        }
    }
}
