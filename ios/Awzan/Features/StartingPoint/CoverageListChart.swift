// The Charts rows of the coverage list, each folding one or two of the tables a student covers.

import SarfQuiz

// CHOICE: the derived nouns have no row, so the list never changes whether they are covered.
/// A row under Charts on the coverage list. The list is shorter than the seven tables: two
/// of its rows stand for two tables each.
///
///     past      past
///     present   present, mansubAndMajzum     "The present, with iʿrāb"
///     command   command
///     passive   passivePast, passivePresent
///
/// Used by: CoverageList, StartingPointWording, the list's Charts section;
/// CoverageListTests.
enum CoverageListChart: CaseIterable, Hashable, Sendable {
    case past, present, command, passive

    /// The tables a tick on this row covers.
    ///
    /// Used by: CoverageList; CoverageListTests.
    var tables: [CoveredTable] {
        switch self {
        case .past:    [.past]
        case .present: [.present, .mansubAndMajzum]
        case .command: [.command]
        case .passive: [.passivePast, .passivePresent]
        }
    }

    /// The table whose first word stands at the end of the row: كُتِبَ for the passive.
    ///
    /// Used by: the list's Charts section.
    var exampleTable: CoveredTable {
        switch self {
        case .past:    .past
        case .present: .present
        case .command: .command
        case .passive: .passivePast
        }
    }
}
