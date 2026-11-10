// A saved history on disk that can be read but never saved to, so every save fails.

import Foundation
import SwiftData
@testable import Awzan

/// A store of the history schema whose every save throws: made empty in a folder
/// of its own, then opened read-only. Reading it works, and shows nothing was saved.
///
/// Used by: HistoryRecorderTests (a failed save leaves the run going on).
struct ReadOnlyHistory {
    /// The folder the store's files are in. `remove()` deletes it.
    let folder: URL

    /// The store, opened read-only. Keep it for as long as its context is used.
    let container: ModelContainer

    /// A new, empty store, opened read-only.
    ///
    /// Used by: HistoryRecorderTests.
    static func make() throws -> ReadOnlyHistory {
        let folder = FileManager.default.temporaryDirectory
            .appending(path: "ReadOnlyHistory-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appending(path: "history.store")
        let schema = Schema(versionedSchema: HistorySchemaV1.self)
        // Opened once to save, which makes the store's files; that container is then let go.
        _ = try ModelContainer(for: schema, configurations: ModelConfiguration(url: url))
        let container = try ModelContainer(for: schema, configurations: ModelConfiguration(url: url, allowsSave: false))
        return ReadOnlyHistory(folder: folder, container: container)
    }

    /// Deletes the store's folder.
    ///
    /// Used by: HistoryRecorderTests, at the end of the test that made it.
    func remove() throws {
        try FileManager.default.removeItem(at: folder)
    }
}
