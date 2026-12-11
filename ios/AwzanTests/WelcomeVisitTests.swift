// When the welcome screen shows: at launch until it has been left once, again from More, never on a screenshot launch; and where leaving it lands.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards, a store of history
/// in memory, and the guides' facts in memory.
@MainActor
final class WelcomeVisitTests {
    private let storageName = "WelcomeVisitTests-\(UUID().uuidString)"

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    private func loadApp(guides: GuidesSeenStoreInMemory = GuidesSeenStoreInMemory()) throws -> AppModel {
        try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                          historyStore: ModelConfiguration(isStoredInMemoryOnly: true), guidesSeenStore: guides)
    }

    @Test func theRuleAtLaunch() {
        #expect(WelcomeVisit.atLaunch(seen: nil) == .firstLaunch)
        #expect(WelcomeVisit.atLaunch(seen: .started) == nil)
        // Left on an earlier build, by one of its two buttons.
        #expect(WelcomeVisit.atLaunch(seen: .startedFirstDrill) == nil)
        #expect(WelcomeVisit.atLaunch(seen: .lookedAroundFirst) == nil)
    }

    /// A fresh install, or an update from a version without it: nothing is stored, so it shows.
    @Test func aFirstLaunchOpensOnIt() throws {
        #expect(try loadApp().welcome == .firstLaunch)
    }

    @Test func onceLeftItStaysDownAfterARelaunch() throws {
        let guides = GuidesSeenStoreInMemory()
        try loadApp(guides: guides).leaveWelcome()
        #expect(try loadApp(guides: guides).welcome == nil)
    }

    /// Start lands on Home at its root, from whichever tab it was opened over.
    @Test func leavingItLandsOnHome() throws {
        let app = try loadApp()
        app.selectedTab = .more
        app.tabStacks.home = .statsAndHistory
        app.leaveWelcome()
        #expect(app.welcome == nil)
        #expect(app.guidesSeen.welcomeExit == .started)
        #expect(app.selectedTab == .home)
        #expect(app.tabStacks.isAtRoot(.home))
    }

    @Test func moreOpensItAgain() throws {
        let app = try loadApp()
        app.leaveWelcome()
        app.openWelcome()
        #expect(app.welcome == .fromMore)
        app.leaveWelcome()
        #expect(app.welcome == nil)
        #expect(app.guidesSeen.welcomeExit == .started)
    }

    /// A screenshot launch holds it back and saves nothing, so the next launch still shows it.
    @Test func holdingTheGuidesBackSavesNothing() throws {
        let guides = GuidesSeenStoreInMemory()
        let app = try loadApp(guides: guides)
        app.holdGuidesBack()
        #expect(app.welcome == nil)
        #expect(app.guidesInThisLaunch == .heldBack)
        #expect(guides.names.isEmpty)
        #expect(try loadApp(guides: guides).welcome == .firstLaunch)
    }
}
