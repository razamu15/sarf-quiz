// The moment the student last reset the mistakes and weak spots: they count only answers given at or after it.

import Foundation

// CHOICE: a date of its own, kept beside the settings and not among them: it is no
// choice More offers, and not saved history, so the history writer never reads it.
/// When the student last pressed Reset mistakes and weak spots. The common mistakes,
/// weak spots, map and pronoun chart then count only the answers given at or after it;
/// no answer is deleted and the totals do not change. Nil until the first reset, and
/// again once history is deleted.
///
///     reset.countFrom          nil       every answer counts
///     reset.reset(at: now)     now       only answers from now on count
///     reset.clear()            nil       Delete my history
///
/// Used by: AppModel (holds the one; Delete my history clears it), the stats
/// segment's model (reads it at each load, and resets it), WeakSpotsResetTests.
@MainActor
final class WeakSpotsReset {
    /// The name the date is kept under. A stored name: never rename it.
    ///
    /// Used by: countFrom, reset(at:), clear(); WeakSpotsResetTests, which pin it.
    static let storageKey = "weakSpots.countFrom"

    private let store: any WeakSpotsResetStore

    init(store: any WeakSpotsResetStore) {
        self.store = store
    }

    /// The moment the mistakes and weak spots count from; nil when they were never
    /// reset, so every answer counts.
    ///
    /// Used by: the stats segment's model, at each load.
    var countFrom: Date? {
        store.date(forKey: Self.storageKey)
    }

    /// The mistakes and weak spots count only answers given at or after `now` from here on.
    ///
    /// Used by: the stats segment's reset button, once confirmed.
    func reset(at now: Date) {
        store.setDate(now, forKey: Self.storageKey)
    }

    /// Forgets the date, so every answer counts again.
    ///
    /// Used by: Delete my history, once the answers are gone.
    func clear() {
        store.setDate(nil, forKey: Self.storageKey)
    }
}
