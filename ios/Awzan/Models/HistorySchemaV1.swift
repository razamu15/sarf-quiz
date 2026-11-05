// The saved history's schema, version 1: the three records it keeps, declared inside it.

import SwiftData

// CHOICE: versioned from the first build, with the records declared inside it.
// SwiftData can't migrate between two versions that list the same class, so a
// change to a record copies all three into a new version beside this one, with a
// migration stage between them, and these stay as version 1 shipped.
// FUTURE FIX, CloudKit: mirroring needs every attribute optional or given a default,
// and these are neither.
/// The three records saved history keeps, as version 1.0.0.
///
///     SavedSession ─▶ SavedAnswer ─▶ SavedVerdict     each deleted with its owner
///
/// The class names are the stored entity names, and the property names the
/// stored column names: renaming one is a migration. Declaring a class in here
/// leaves its entity name as it is: `SavedSession`, not `HistorySchemaV1.SavedSession`.
///
/// Used by: the history tests, the app's model container; HistoryRecords names
/// these three as the records the app uses.
enum HistorySchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }

    static var models: [any PersistentModel.Type] {
        [SavedSession.self, SavedAnswer.self, SavedVerdict.self]
    }
}
