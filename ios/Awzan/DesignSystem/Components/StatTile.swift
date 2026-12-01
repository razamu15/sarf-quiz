// One tile of the stat grid: a large figure, a caption under it and, optionally, a second caption.

/// What one tile says, already worded by the screen: `2,341` over `questions`, or `6 days` over
/// `streak` and `best 14`. A tile with no value to show carries the words the screen chose
/// for that, such as `—`, and says so with `isAbsent`.
///
///     StatTile("2,341", caption: "questions")
///     StatTile("6 days", caption: "streak", detail: "best 14")
///     StatTile.absent("—", caption: "accuracy")
///
/// CHOICE: absence is its own fact on the tile, so a dash drawn in faint ink is a value the
/// screen declared missing, not a figure that happens to look like one.
///
/// Used by: StatTileGrid, which draws one per tile; the gallery's StatsComponentsBench; and
/// StatTileGridTests.
public struct StatTile: Equatable, Sendable {
    /// The figure as shown: `41`, `78%`, `6 days`.
    public let figure: String
    /// What it counts: `quizzes`, `accuracy`.
    public let caption: String
    /// An optional second line: `best 14`.
    public let detail: String?
    /// True when `figure` stands in for a value there is none of.
    public let isAbsent: Bool

    /// A tile with a value.
    public init(_ figure: String, caption: String, detail: String? = nil) {
        self.figure = figure
        self.caption = caption
        self.detail = detail
        self.isAbsent = false
    }

    private init(absentFigure: String, caption: String, detail: String?) {
        self.figure = absentFigure
        self.caption = caption
        self.detail = detail
        self.isAbsent = true
    }

    /// A tile with no value. `words` is what the screen shows in its place.
    public static func absent(_ words: String, caption: String, detail: String? = nil) -> StatTile {
        StatTile(absentFigure: words, caption: caption, detail: detail)
    }
}
