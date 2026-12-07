// AWZAN_TAB or AWZAN_QUIZ holds the guides back for a screenshot, unless AWZAN_GUIDES=show; a normal launch shows them.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards, a store of history in
/// memory, and the guides' facts in memory.
@MainActor
final class AppRootLaunchGuidesTests {
    private let storageName = "AppRootLaunchGuidesTests-\(UUID().uuidString)"

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    private func loadApp() throws -> AppModel {
        try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                          historyStore: ModelConfiguration(isStoredInMemoryOnly: true),
                          guidesSeenStore: GuidesSeenStoreInMemory())
    }

    @Test func theRuleForEachLaunch() {
        #expect(AppRoot.guidesInThisLaunch(environment: [:]) == .shownUntilSeen)
        #expect(AppRoot.guidesInThisLaunch(environment: ["AWZAN_TAB": "home"]) == .heldBack)
        #expect(AppRoot.guidesInThisLaunch(environment: ["AWZAN_QUIZ": "identify"]) == .heldBack)
        #expect(AppRoot.guidesInThisLaunch(environment: ["AWZAN_QUIZ": "identify", "AWZAN_GUIDES": "show"])
                == .shownUntilSeen)
    }

    /// A screenshot of a fresh install opens on the tab asked for, and its quiz has no callouts.
    @Test func aScreenshotLaunchHoldsThemBack() throws {
        let app = try loadApp()
        AppRoot(startup: .success(app)).holdGuidesBack(environment: ["AWZAN_TAB": "tables"])
        #expect(app.welcome == nil)
        #expect(app.startQuizGuide(for: .identify) == nil)
    }

    @Test func aNormalLaunchShowsThem() throws {
        let app = try loadApp()
        AppRoot(startup: .success(app)).holdGuidesBack(environment: [:])
        #expect(app.welcome == .firstLaunch)
        #expect(app.startQuizGuide(for: .identify) != nil)
    }
}
