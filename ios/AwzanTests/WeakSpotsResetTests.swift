// The date weak spots count from: nil until a reset, the moment of the reset after it, and cleared by Delete my history.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Weak spots reset")
struct WeakSpotsResetTests {
    private let resetAt = HistoryContainer.answeredAt

    @Test func neverResetIsNoDate() {
        #expect(WeakSpotsReset(store: WeakSpotsResetStoreInMemory()).countFrom == nil)
    }

    @Test func aResetStoresTheMomentAndClearForgetsIt() {
        let store = WeakSpotsResetStoreInMemory()
        let reset = WeakSpotsReset(store: store)
        reset.reset(at: resetAt)
        #expect(reset.countFrom == resetAt)
        // A later reset moves it on.
        reset.reset(at: resetAt + 60)
        #expect(WeakSpotsReset(store: store).countFrom == resetAt + 60)
        reset.clear()
        #expect(reset.countFrom == nil)
    }

    /// The name the date is kept under is stored: it never changes.
    @Test func theStoredNameIsPinned() {
        let store = WeakSpotsResetStoreInMemory()
        WeakSpotsReset(store: store).reset(at: resetAt)
        #expect(WeakSpotsReset.storageKey == "weakSpots.countFrom")
        #expect(store.dates == ["weakSpots.countFrom": resetAt])
    }

    /// UserDefaults keeps the date across a new owner, as across a relaunch.
    @Test func userDefaultsKeepsTheDate() throws {
        let storageName = "WeakSpotsResetTests-\(UUID().uuidString)"
        defer { UserDefaults.standard.removePersistentDomain(forName: storageName) }
        let defaults = try #require(UserDefaults(suiteName: storageName))
        WeakSpotsReset(store: defaults).reset(at: resetAt)
        #expect(WeakSpotsReset(store: try #require(UserDefaults(suiteName: storageName))).countFrom == resetAt)
        WeakSpotsReset(store: defaults).clear()
        #expect(defaults.object(forKey: WeakSpotsReset.storageKey) == nil)
    }

    /// Delete my history deletes the answers and the date they were counted from.
    @Test func deleteMyHistoryClearsTheDate() throws {
        let storageName = "WeakSpotsResetTests-\(UUID().uuidString)"
        defer { UserDefaults.standard.removePersistentDomain(forName: storageName) }
        let app = try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                                    historyStore: ModelConfiguration(isStoredInMemoryOnly: true),
                                    weakSpotsResetStore: WeakSpotsResetStoreInMemory())
        let session = try app.history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: resetAt)
        try app.history.record(try SampleAnswers.parseAnswer(wrong: [.doer], at: resetAt), in: session)
        app.weakSpotsReset.reset(at: resetAt)

        app.moreHistory.askToDelete()
        app.moreHistory.confirmDelete()
        #expect(app.moreHistory.storedHistory == .nothingStored)
        #expect(app.weakSpotsReset.countFrom == nil)
    }

    /// Cancelling the delete keeps the answers and the date.
    @Test func cancellingTheDeleteKeepsTheDate() throws {
        let storageName = "WeakSpotsResetTests-\(UUID().uuidString)"
        defer { UserDefaults.standard.removePersistentDomain(forName: storageName) }
        let app = try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                                    historyStore: ModelConfiguration(isStoredInMemoryOnly: true),
                                    weakSpotsResetStore: WeakSpotsResetStoreInMemory())
        let session = try app.history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: resetAt)
        try app.history.record(try SampleAnswers.parseAnswer(wrong: [.doer], at: resetAt), in: session)
        app.weakSpotsReset.reset(at: resetAt)

        app.moreHistory.askToDelete()
        app.moreHistory.cancelDelete()
        #expect(app.weakSpotsReset.countFrom == resetAt)
    }
}
