// One saved verdict row read for a breakdown: its group, a column that doesn't apply, or a value this version doesn't know.

/// One saved row, read for one breakdown dimension.
///
///     تَنْصُرُ's row, by pronounSlot     group(.pronounSlot(.p3fs))
///     نَاصِر's row, by pronounSlot       doesNotApply      a derived noun has no slot
///     a row saved as "naqis_mixed"      unknownValue      a verb type this version doesn't have
///
/// Used by: StatsService.accuracy(by:in:).
enum BreakdownGroupReading: Hashable, Sendable {
    case group(BreakdownGroup)
    /// The column is nil: the fact doesn't apply to the row's word.
    case doesNotApply
    /// The column holds a raw value this version has no case for.
    case unknownValue
}
