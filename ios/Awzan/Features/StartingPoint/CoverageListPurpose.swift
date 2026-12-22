// What a coverage list is for: a new starting point, or a change to what is saved.

import SarfQuiz

/// Why the student is looking at the list, which decides its shape and its button.
///
///     startingPoint(.beginner)   filled from the level picked; Start saves both
///     savedCoverage              filled with what is covered now; Done saves the changes
///
/// Used by: CoverageList, StartingPointModel, StartingPointWording; CoverageListTests.
enum CoverageListPurpose: Hashable, Sendable {
    case startingPoint(StudentLevel)
    case savedCoverage

    /// Which rows the list shows.
    ///
    /// Used by: CoverageList, the coverage list view; CoverageListTests.
    var shape: CoverageListShape {
        switch self {
        case .startingPoint(.beginner):     .firstTables
        case .startingPoint(.intermediate): .nextCharts
        case .startingPoint(.advanced):     .everySection
        case .savedCoverage:                .everySection
        }
    }
}
