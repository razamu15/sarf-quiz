// What the sheet of what is not covered yet lists, read from the student's coverage, and its Add.

import SarfCore
import SarfQuiz

/// The sheet's list and its one action. It keeps nothing of its own: the list is read from
/// the coverage each time, so an added topic is gone from it at once.
///
/// Used by: NotCoveredYetSheet; NotCoveredYetModelTests.
@MainActor
struct NotCoveredYetModel {
    let topic: NotCoveredYetTopic
    let store: CoverageStore
    let playableTypes: [VerbType]

    /// Everything not covered yet, the next to add first.
    ///
    /// Used by: next, rest.
    var items: [NotCoveredYetItem] {
        guard let coverage = store.coverage else {
            preconditionFailure("the sheet of what is not covered yet is only for a student who has a coverage")
        }
        return NotCoveredYetItem.list(topic, notIn: coverage, playableTypes: playableTypes)
    }

    /// The one shown first; nil when nothing is left to add.
    var next: NotCoveredYetItem? { items.first }

    /// The ones behind the row that unfolds.
    var rest: [NotCoveredYetItem] { Array(items.dropFirst()) }

    /// How long after an Add another is not taken. The next card moves up under the finger,
    /// so a quick second tap would add a topic the student never read.
    static let pauseBetweenAdds: Duration = .milliseconds(600)

    /// Whether an Add tapped now is taken; `last` is when one last was, nil when none has been.
    ///
    /// Used by: NotCoveredYetSheet, before add(_:); NotCoveredYetModelTests.
    static func takesAdd(at now: ContinuousClock.Instant, after last: ContinuousClock.Instant?) -> Bool {
        guard let last else { return true }
        return last.duration(to: now) >= pauseBetweenAdds
    }

    /// Covers an item and saves it.
    ///
    /// Used by: NotCoveredYetSheet, on each card's Add.
    func add(_ item: NotCoveredYetItem) {
        store.update { item.add(to: &$0) }
    }
}
