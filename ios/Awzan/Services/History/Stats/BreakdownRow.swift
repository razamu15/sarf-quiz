// One bar of a breakdown: its group, and right out of answered in it.

/// One bar of a breakdown: Form VII, 12 of 31.
///
/// Used by: StatsService.accuracy(by:in:), the verb type fold, the stats segment's
/// breakdown bars (StatsWording+Breakdown) and its weakest verbs.
struct BreakdownRow: Hashable, Sendable {
    let breakdownGroup: BreakdownGroup
    let accuracy: Accuracy
}
