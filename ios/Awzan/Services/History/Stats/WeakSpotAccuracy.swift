// One weak spot's accuracy: a judgement category on one form, and right out of answered there.

import SarfQuiz

/// One weak spot with its accuracy: Voice on Form VII, 12 of 31. Its cell is the
/// one Drill these now takes.
///
/// Used by: StatsService.weakSpots, the stats segment's weak spots and Drill these now.
struct WeakSpotAccuracy: Hashable, Sendable {
    let judgementCategoryInForm: JudgementCategoryInForm
    let accuracy: Accuracy
}
