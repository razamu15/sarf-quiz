// When the app starts the Practice tour: on the first visit, not again while it goes or once ended, again after the guides are forgotten, and never on a held-back launch.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards, a store of history
/// in memory, and the guides' facts in memory.
@MainActor
final class AppModelPracticeGuideTests {
    private let storageName = "AppModelPracticeGuideTests-\(UUID().uuidString)"

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    private func loadApp() throws -> AppModel {
        try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                          historyStore: ModelConfiguration(isStoredInMemoryOnly: true),
                          guidesSeenStore: GuidesSeenStoreInMemory())
    }

    @Test func aGoingTourIsKeptAndAnEndedOneDoesNotComeBack() throws {
        let app = try loadApp()
        app.startPracticeGuide()
        let first = try #require(app.practiceGuide)
        first.next()
        app.startPracticeGuide()
        #expect(app.practiceGuide === first)
        #expect(first.shownStep?.number == 2)
        first.skip()
        app.startPracticeGuide()
        #expect(app.practiceGuide == nil)
    }

    @Test func forgettingTheGuidesBringsItBack() throws {
        let app = try loadApp()
        app.startPracticeGuide()
        try #require(app.practiceGuide).skip()
        app.guidesSeen.forgetAll()
        app.startPracticeGuide()
        #expect(app.practiceGuide?.shownStep?.number == 1)
    }

    @Test func aHeldBackLaunchHasNoTour() throws {
        let app = try loadApp()
        app.holdGuidesBack()
        app.startPracticeGuide()
        #expect(app.practiceGuide == nil)
    }
}
