// One number of the stat strip and what it counts: `5` · `day streak`.

/// One of the stat strip's three numbers, as the screen formats it, and the words
/// under it.
///
///     StatFigure("71%", label: "accuracy")
///
/// Used by: StatStrip, which draws three; HomeStatsSection, which makes Home's;
/// the gallery's PracticeHomeBench; and StatStripTests.
public struct StatFigure: Equatable, Sendable {
    /// The number as shown: `5`, `86`, `71%`.
    public let figure: String
    /// What it counts: `day streak`, `this week`, `accuracy`.
    public let label: String

    public init(_ figure: String, label: String) {
        self.figure = figure
        self.label = label
    }
}
