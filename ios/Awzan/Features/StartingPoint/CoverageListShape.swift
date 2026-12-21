// The three shapes of the coverage list, from two big cards to every section.

/// Which rows a coverage list shows, and which are fixed.
///
///     firstTables    The past and The present as big cards, and the common verbs
///     nextCharts     Charts with the past and the present fixed, Kinds of verb, Forms folded
///     everySection   Charts folded, Kinds of verb, Forms, each with an All tick
///
/// Used by: CoverageListPurpose.shape, CoverageList, the list's views; CoverageListTests.
enum CoverageListShape: Hashable, Sendable {
    case firstTables, nextCharts, everySection

    /// The sections open when the list first shows.
    ///
    /// Used by: CoverageList's inits; CoverageListTests.
    var firstOpenSections: Set<CoverageListSection> {
        switch self {
        case .firstTables:  []
        case .nextCharts:   [.charts, .kindsOfVerb]
        case .everySection: [.kindsOfVerb, .forms]
        }
    }

    /// The chart rows that are always in and take no tap.
    ///
    /// Used by: CoverageList.toggle(_:), the list's Charts section; CoverageListTests.
    var fixedCharts: Set<CoverageListChart> {
        switch self {
        case .nextCharts:                 [.past, .present]
        case .firstTables, .everySection: []
        }
    }
}
