// What a coverage list still needs before a quiz could ask anything.

/// The first thing missing from a coverage that asks nothing.
///
/// Used by: CoverageList.gap, StartingPointWording (the line over the held-back button);
/// CoverageListTests.
enum CoverageListGap: CaseIterable, Hashable, Sendable {
    case chart, kindOfVerb, form
}
