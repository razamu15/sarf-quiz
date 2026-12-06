// One mistake and how often it was made: "Doer: picked أَنْتَ, was هِيَ, 14 times", and the last word it was made on.

import Foundation

/// One mistake, how many times it was made, when last, and on what.
///
///     keys(doer, picked {2ms}, wanted {3fs})   14   last 4 Nov 21:31   on تَنْصُرُ
///
/// Used by: ConfusionPairs, the stats segment's mistake cards.
struct ConfusionPairCount: Hashable, Sendable {
    let confusionPair: ConfusionPair
    let count: Int
    let lastMadeAt: Date
    /// The answer it was last made on: its word and its tip.
    let latestExample: MistakeExample
}
