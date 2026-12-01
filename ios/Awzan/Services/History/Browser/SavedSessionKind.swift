// What started a saved session, read back: a kind this version knows, or the saved name it doesn't.

import SarfQuiz

/// What started a saved session, as read back: a `SessionKind`, or the saved
/// name of a kind this version doesn't have, kept as it was saved, never guessed.
///
///     "salim"     known(.preset(.salim))
///     "classic"   unknown(rawValue: "classic")
///
/// Used by: SessionSummary, HistoryBrowser.
enum SavedSessionKind: Hashable, Sendable {
    case known(SessionKind)
    case unknown(rawValue: String)
}
