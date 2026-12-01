// One verb type group's accuracy: the engine types a student knows as one, summed.

import SarfCore

/// One verb type group's accuracy, its engine types summed: ajwaf, 9 of 15.
///
/// Used by: the verb type fold (GroupedAccuracy.foldedToVerbTypeGroups), the
/// stats segment's verb type bars.
struct VerbTypeGroupAccuracy: Hashable, Sendable {
    let verbTypeGroup: VerbTypeGroup
    let accuracy: Accuracy
}
