// One thing the sheet of what is not covered yet offers to add, which ones it lists, and what adding each covers.

import SarfCore
import SarfQuiz

/// A topic the student can add.
///
///     table(.present)          The present
///     allSoundVerbs            All sound verbs, for a student on the common ones
///     verbTypeGroup(.ajwaf)    Hollow
///     form(.ii)                Form II
///
/// Used by: NotCoveredYetModel, NotCoveredYetWording, NotCoveredYetCard; NotCoveredYetModelTests.
enum NotCoveredYetItem: Hashable, Identifiable, Sendable {
    case table(CoveredTable)
    /// The step from the common verbs to every sound verb.
    case allSoundVerbs
    case verbTypeGroup(VerbTypeGroup)
    case form(VerbForm)

    var id: Self { self }

    /// Everything of one topic that is not covered yet, the next to add first.
    ///
    ///     beginner, tables   present, manṣūb and majzūm, command, …
    ///     beginner, verbs    all sound verbs, Doubled, …, Defective, Form II, …, Form X
    ///
    /// Used by: NotCoveredYetModel.items.
    static func list(_ topic: NotCoveredYetTopic, notIn coverage: Coverage,
                     playableTypes: [VerbType]) -> [NotCoveredYetItem] {
        switch topic {
        case .tables:
            return coverage.tablesNotCovered.map(NotCoveredYetItem.table)
        case .verbs:
            let groups = coverage.groupsNotCovered(playableTypes: playableTypes)
            let forms = coverage.formsNotCovered.map(NotCoveredYetItem.form)
            switch coverage.verbs {
            case .commonVerbs:
                return groups.map { $0 == .salim ? .allSoundVerbs : .verbTypeGroup($0) } + forms
            case .verbTypes:
                return groups.map(NotCoveredYetItem.verbTypeGroup) + forms
            }
        }
    }

    /// Covers this item.
    ///
    /// Used by: NotCoveredYetModel.add(_:).
    func add(to coverage: inout Coverage) {
        switch self {
        case .table(let table):         coverage.cover(table)
        case .allSoundVerbs:            coverage.cover(VerbTypeGroup.salim)
        case .verbTypeGroup(let group): coverage.cover(group)
        case .form(let form):           coverage.cover(form)
        }
    }
}
