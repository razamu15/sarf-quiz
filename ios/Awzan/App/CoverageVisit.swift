// Why the questions about what the student has covered are up: the first launch, or opened from the app.

/// Why the coverage questions are over the app.
///
///     firstLaunch   the level question, then the list
///     fromApp       the list alone, opened from Home, Practice or More
///
/// Used by: AppModel.coverageVisit (nil when they are not up), openCoverageList().
enum CoverageVisit: Equatable, Sendable {
    case firstLaunch
    case fromApp
}
