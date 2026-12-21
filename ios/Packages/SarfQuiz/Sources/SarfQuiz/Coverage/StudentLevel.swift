// Where a student says they are in ṣarf: beginner, intermediate or advanced.

/// Where a student says they are in ṣarf. It only picks what `Coverage` starts as; from
/// then on every screen reads the coverage.
///
/// The raw values are stored: never rename one.
///
/// Used by: Coverage.startingPoint(for:), the level question, the app's CoverageStore (saves
/// the one picked); StudentLevelTests.
public enum StudentLevel: String, CaseIterable, Codable, Sendable {
    case beginner, intermediate, advanced
}
