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

    /// Covers an item and saves it.
    func add(_ item: NotCoveredYetItem) {
        store.update { item.add(to: &$0) }
    }
}
