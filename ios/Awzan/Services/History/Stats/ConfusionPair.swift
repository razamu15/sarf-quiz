// One mistake as the confusion pairs count it: what was picked or typed, against what was wanted, in no particular order.

import SarfQuiz

// CHOICE: the tips' Confusion with each list made a set, so the same mistake
// counts once however the chips were ordered on screen; a typed one drops
// `divergeAt`, which follows from the two words.
/// One mistake, as the confusion pairs count it: in a category, the keys picked
/// against the keys wanted, or the word typed against the one accepted.
///
///     the doer row of تَنْصُرُ     keys(doer, picked {3fs}, wanted {3fs, 2ms})     picked she alone, when you (m) fits too
///     يَنْصُرُ typed for يَنْصُرَ     typed(produce, text يَنْصُرُ, acceptedWord يَنْصُرَ)
///
/// A many-pick row's pair is the whole set picked against the whole set wanted,
/// never split into one pair per chip.
///
/// Used by: ConfusionPairCount, StatsService.confusionPairs.
enum ConfusionPair: Hashable, Sendable {
    case keys(category: JudgementCategory, picked: Set<OptionKey>, wanted: Set<OptionKey>)
    case typed(category: JudgementCategory, text: String, acceptedWord: String)
}
