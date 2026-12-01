// The two parts of the Stats | History page.

/// One part of the page: the figures, or the saved sessions.
///
///     stats     Stats
///     history   History
///
/// Used by: the Stats | History screen, for its segment control and for which
/// part is showing.
enum StatsAndHistorySegment: CaseIterable, Hashable, Sendable {
    case stats
    case history

    /// The segment's name on the control.
    var title: String {
        switch self {
        case .stats:   return "Stats"
        case .history: return "History"
        }
    }

    /// The control's segments, in the order the page shows them.
    ///
    /// Used by: the Stats | History screen.
    static var segments: [Segment<StatsAndHistorySegment>] {
        allCases.map { Segment($0, english: $0.title) }
    }
}
