// One mistake and how often it was made: "Doer: picked أَنْتَ, was هِيَ, 14 times".

import Foundation

/// One mistake, how many times it was made, and when last.
///
///     keys(doer, picked {2ms}, wanted {3fs})   14   last 4 Nov 21:31
///
/// Used by: ConfusionPairs, the stats segment's most common mistakes.
struct ConfusionPairCount: Hashable, Sendable {
    let confusionPair: ConfusionPair
    let count: Int
    let lastMadeAt: Date
}
