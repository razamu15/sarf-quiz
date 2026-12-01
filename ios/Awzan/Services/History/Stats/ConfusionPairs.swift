// The most common mistakes, beside how many saved questions this version couldn't read to look for them.

/// The most common mistakes, most often first, and how many saved questions with a
/// wrong verdict this version couldn't read, so their mistakes are not in the list.
///
///     pairCounts               doer picked {2ms} wanted {3fs} 14 · voice picked {malum} wanted {majhul} 9
///     unreadableQuestionCount    1
///
/// Used by: StatsService.confusionPairs, StatsSnapshot.latestMistakes, the stats segment's
/// most common mistakes and the forms a Form weak spot is drilled beside.
struct ConfusionPairs: Hashable, Sendable {
    let pairCounts: [ConfusionPairCount]
    let unreadableQuestionCount: Int
}
