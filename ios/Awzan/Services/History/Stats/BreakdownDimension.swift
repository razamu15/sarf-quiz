// The one fact a breakdown groups saved answers by: their judgement category, or a fact of their word.

/// The one fact a breakdown groups answers by. Each is a column of the saved
/// verdict rows.
///
///     judgementCategory   form · tense · mood · voice · doer · …
///     form                I … X
///     verbType            salim · ajwaf_waw · …     the engine's type, not the group a student picks
///     voice               malum · majhul            a derived noun has none
///     tense               madi · mudari · amr       a derived noun has none
///     mood                raf · nasb · jazm         only a present verb has one
///     pronounSlot         3ms … 1p                  a derived noun has none
///     bab                 au · ai · …               only Form I has one
///     root                نصر · قول · …
///
/// Used by: StatsService.accuracy(by:in:), the stats segment's groups of bars
/// (StatsModel.Breakdown, one group per dimension).
enum BreakdownDimension: CaseIterable, Sendable {
    case judgementCategory, form, verbType, voice, tense, mood, pronounSlot, bab, root
}
