// The app model's store of saved history: one store, kept on the device in `Application Support/default.store` and saved to, of history's first schema, and the store its history service saves into.

import Foundation
import SarfCore
import SarfQuiz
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
    /// which says it is never synced to iCloud.
    @Test func historyIsKeptInOneStoreOnTheDevice() throws {
        let model = try AppModel.load(settings: Settings(defaults: defaults))
        #expect(model.historyContainer.configurations.count == 1)
        let configuration = try #require(model.historyContainer.configurations.first)
        #expect(!configuration.isStoredInMemoryOnly)
        #expect(configuration.allowsSave)
        #expect(configuration.cloudKitContainerIdentifier == nil)
        // `CloudKitDatabase` isn't Equatable, but its description names its case.
        let neverSynced = String(describing: ModelConfiguration.CloudKitDatabase.none)
        #expect(neverSynced != String(describing: ModelConfiguration.CloudKitDatabase.automatic))
        #expect(String(describing: configuration.cloudKitDatabase) == neverSynced)
    }

    /// The store's file is a stored name: moved or renamed once the app ships, an
    /// update would leave every student's history behind. It is `default.store`
    /// in the app's Application Support folder, and the file is there once the
    /// app model is loaded.
    @Test func theStoreIsDefaultStoreInApplicationSupport() throws {
        let model = try AppModel.load(settings: Settings(defaults: defaults))
        let configuration = try #require(model.historyContainer.configurations.first)
        #expect(configuration.url == URL.applicationSupportDirectory.appending(path: "default.store"))
        #expect(FileManager.default.fileExists(atPath: configuration.url.path(percentEncoded: false)))
    }

    /// The store is of history's schema, version 1.0.0, with its three records.
    @Test func theStoreIsOfTheFirstSchema() throws {
        let schema = try AppModel.load(settings: Settings(defaults: defaults)).historyContainer.schema
        #expect(schema.version == HistorySchemaV1.versionIdentifier)
        #expect(Set(schema.entities.map(\.name)) == ["SavedSession", "SavedAnswer", "SavedVerdict"])
    }

    /// An answer a run's recorder saves through the app model's history service is
    /// in the app model's store, read through a context of its own.
    @Test func whatTheHistoryServiceSavesIsInTheAppsStore() throws {
        let model = try AppModel.load(settings: Settings(defaults: defaults),
                                      historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
        // Stops here, before anything is saved, if the store handed in was not the one opened.
        try #require(model.historyContainer.configurations.map(\.isStoredInMemoryOnly) == [true])
        let plan = QuizPlan(quizType: .identify, tenses: [.mudari], voices: [.malum], moods: [.raf],
                            forms: [.i], verbTypes: [.salim], length: .fixed(1))
        let pool = WordPool(plan: plan, lexicon: model.lexicon, conjugation: model.conjugation)
        let run = try #require(QuizRun.start(drawingFrom: pool, as: .custom,
                                             recorder: HistoryRecorder(history: model.history),
                                             random: SeededRandomSource(seed: 1), now: { HistoryContainer.answeredAt }))
        guard case .parse(let rows) = run.currentQuestion.response else {
            Issue.record("a run of Parse the word asked a \(run.currentQuestion.category) question")
            return
        }
        for row in rows {
            for key in row.correctKeys { run.pick(key, in: row.axis) }
        }
        run.check()

        let fresh = ModelContext(model.historyContainer)
        #expect(try fresh.fetchCount(FetchDescriptor<SavedSession>()) == 1)
        #expect(try fresh.fetchCount(FetchDescriptor<SavedAnswer>()) == 1)
    }
}
