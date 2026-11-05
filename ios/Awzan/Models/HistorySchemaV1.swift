// The saved history's schema, version 1: the three records it keeps.

import SwiftData

// CHOICE: versioned from the first build, so the first change to a record is a
// migration step written beside this one.
// FUTURE FIX, CloudKit: mirroring needs every attribute optional or given a default,
// and these are neither.
/// The three records saved history keeps, as version 1.0.0.
///
///     SavedSession ─▶ SavedAnswer ─▶ SavedVerdict     each deleted with its owner
///
/// The class names are the stored entity names, and the property names the
/// stored column names: renaming one is a migration.
///
/// Used by: the history tests, the app's model container.
enum HistorySchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }

    static var models: [any PersistentModel.Type] {
        [SavedSession.self, SavedAnswer.self, SavedVerdict.self]
    }
}
