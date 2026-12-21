// The step the coverage questions are on: the level question, or the list.

/// What the coverage questions show now.
///
/// Used by: StartingPointModel.step, the starting point screen; StartingPointModelTests.
enum StartingPointStep: Equatable {
    /// Where are you in ṣarf?
    case levelQuestion
    /// What have you covered?
    case list(CoverageList)
}
