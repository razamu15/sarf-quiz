// One saved verdict row copied out of the store as plain values: the columns the stats group and count by.

import Foundation

// CHOICE: every column is the saved raw value, not its type, so a value this
// version doesn't know is still told apart by the count that reads it.
/// One saved verdict row as plain values, so the stats can count rows that were
/// read once, off the main actor, with no SwiftData object kept. The derived noun
/// type is left out: no stat groups by it.
///
///     تَنْصُرُ, the doer row   نصر · I · salim · au · mudari · malum · raf · p3fs · identify · doer · wrong · 21:31
///
/// Used by: StatsService (each query, over the rows it fetched), StatsSnapshot
/// (every row, read once for the stats segment).
struct VerdictRow: Hashable, Sendable {
    let rootKey: String
    let form: String
    /// The engine type, "ajwaf_waw", never the group a student picks.
    let verbType: String
    let bab: String?
    let tense: String?
    let voice: String?
    let mood: String?
    let slot: String?
    let quizType: String
    let judgementCategory: String
    let isCorrect: Bool
    let answeredAt: Date

    /// The saved row's columns, read on the thread of the context that fetched it.
    ///
    /// Used by: StatsService's queries, StatsSnapshot.read.
    init(_ saved: SavedVerdict) {
        rootKey = saved.rootKey
        form = saved.form
        verbType = saved.verbType
        bab = saved.bab
        tense = saved.tense
        voice = saved.voice
        mood = saved.mood
        slot = saved.slot
        quizType = saved.quizType
        judgementCategory = saved.judgementCategory
        isCorrect = saved.isCorrect
        answeredAt = saved.answeredAt
    }
}
