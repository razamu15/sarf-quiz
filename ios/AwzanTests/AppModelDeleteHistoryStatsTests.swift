// Delete my history leaves nothing on Stats: no mistake card, no figures, and no stale Stats page on Home.

import Foundation
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Delete my history and Stats")
struct AppModelDeleteHistoryStatsTests {
    private let now = StatsRig.now

    private func app(resetStore: WeakSpotsResetStoreInMemory = WeakSpotsResetStoreInMemory()) throws -> AppModel {
        let storageName = "AppModelDeleteHistoryStatsTests-\(UUID().uuidString)"
        defer { UserDefaults.standard.removePersistentDomain(forName: storageName) }
        return try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                                 historyStore: ModelConfiguration(isStoredInMemoryOnly: true),
                                 weakSpotsResetStore: resetStore)
    }

    @Test func aStatsPageReadAfterTheDeleteHasNoMistakeCard() async throws {
        let app = try app()
        let session = try app.history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: now)
        try app.history.record(SampleAnswers.parseAnswer(wrong: [.doer], at: now + 1), in: session)

        let before = app.makeStatsModel()
        await before.reload()
        guard case .read(let figures) = before.load else { Issue.record("no figures: \(before.load)"); return }
        #expect(!figures.mistakes.pairCounts.isEmpty)

        app.moreHistory.confirmDelete()

        let after = app.makeStatsModel()
        await after.reload()
        #expect(after.load == .noHistory)
    }

    /// The Stats page pushed from Home stays alive under the other tabs, so deleting pops it:
    /// the next push makes a model that reads again.
    @Test func deletingPopsHomesStatsPage() throws {
        let app = try app()
        app.tabStacks.home = .statsAndHistory
        app.moreHistory.confirmDelete()
        #expect(app.tabStacks.home == nil)
    }

    @Test func deletingClearsTheResetDate() throws {
        let store = WeakSpotsResetStoreInMemory()
        let app = try app(resetStore: store)
        app.weakSpotsReset.reset(at: now)
        app.moreHistory.confirmDelete()
        #expect(app.weakSpotsReset.countFrom == nil)
    }
}
