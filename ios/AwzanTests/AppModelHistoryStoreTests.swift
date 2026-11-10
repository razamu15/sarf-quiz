// The app model's store of saved history: one store, kept on the device and saved to, of history's first schema.

import Foundation
import SwiftData
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards.
@MainActor
final class AppModelHistoryStoreTests {
    private let storageName = "AppModelHistoryStoreTests-\(UUID().uuidString)"
    private let defaults: UserDefaults

    init() throws {
        defaults = try #require(UserDefaults(suiteName: storageName))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    /// The app keeps history in one store on the device, which it can save to and
    /// which is not synced to iCloud.
    @Test func historyIsKeptInOneStoreOnTheDevice() throws {
        let model = try AppModel.load(settings: Settings(defaults: defaults))
        #expect(model.historyContainer.configurations.count == 1)
        let configuration = try #require(model.historyContainer.configurations.first)
        #expect(!configuration.isStoredInMemoryOnly)
        #expect(configuration.allowsSave)
        #expect(configuration.cloudKitContainerIdentifier == nil)
    }

    /// The store is of history's schema, version 1.0.0, with its three records.
    @Test func theStoreIsOfTheFirstSchema() throws {
        let schema = try AppModel.load(settings: Settings(defaults: defaults)).historyContainer.schema
        #expect(schema.version == HistorySchemaV1.versionIdentifier)
        #expect(Set(schema.entities.map(\.name)) == ["SavedSession", "SavedAnswer", "SavedVerdict"])
    }
}
