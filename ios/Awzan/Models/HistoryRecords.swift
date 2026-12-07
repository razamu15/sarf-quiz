// The saved records the app reads and writes: the current schema version's, by their plain names.

// CHOICE: the app names the records through these, so a new schema version points
// them at its own records, and version 1's stay declared as they shipped.
/// A saved session, of the current schema version.
///
/// Used by: HistoryService, StatsService (Home's last drill), the session list, the history tests.
typealias SavedSession = HistorySchemaV1.SavedSession

/// A saved answer, of the current schema version.
///
/// Used by: HistoryService, SavedAnswer.read(), the history browser, the history tests.
typealias SavedAnswer = HistorySchemaV1.SavedAnswer

/// A saved verdict, the stats index row, of the current schema version.
///
/// Used by: HistoryService, StatsService, the history tests.
typealias SavedVerdict = HistorySchemaV1.SavedVerdict
