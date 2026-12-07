// What Home and More have pushed over their screens, and when each tab is at its root. Nothing here draws anything.

import Foundation
import SwiftData
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards.
@MainActor
final class TabStacksTests {
    private let storageName = "TabStacksTests-\(UUID().uuidString)"
    private let settings: Settings
    private let stacks: TabStacks

    init() throws {
        settings = Settings(defaults: try #require(UserDefaults(suiteName: storageName)))
        stacks = TabStacks(settings: settings)
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    @Test func everyTabStartsAtItsRoot() {
        #expect(stacks.tabsAtRoot == Set(AppTab.allCases))
    }

    @Test func aPageOverMoreTakesMoreOffItsRoot() {
        stacks.more = .licences
        #expect(!stacks.isAtRoot(.more))
        #expect(stacks.tabsAtRoot == [.home, .practice, .tables])
        stacks.more = .debug
        #expect(!stacks.isAtRoot(.more))
    }

    /// Stats and history is pushed only while the setting offers it, so with the
    /// setting off a tab that asked for it is still at its root.
    @Test func statsAndHistoryCountsOnlyWhileOffered() {
        settings[.detailedStats] = false
        stacks.home = .statsAndHistory
        stacks.more = .statsAndHistory
        #expect(stacks.isAtRoot(.home))
        #expect(stacks.isAtRoot(.more))
        settings[.detailedStats] = true
        #expect(!stacks.isAtRoot(.home))
        #expect(!stacks.isAtRoot(.more))
    }

    @Test func practiceAndTablesPushNothing() {
        stacks.home = .statsAndHistory
        stacks.more = .licences
        settings[.detailedStats] = true
        #expect(stacks.isAtRoot(.practice))
        #expect(stacks.isAtRoot(.tables))
    }

    @Test func popToRootClearsOnlyThatTab() {
        settings[.detailedStats] = true
        stacks.home = .statsAndHistory
        stacks.more = .licences
        stacks.popToRoot(.home)
        #expect(stacks.home == nil)
        #expect(stacks.more == .licences)
        stacks.popToRoot(.practice)
        stacks.popToRoot(.tables)
        #expect(stacks.more == .licences)
        stacks.popToRoot(.more)
        #expect(stacks.tabsAtRoot == Set(AppTab.allCases))
    }

    /// What the destinations do: the row sets it, the back button clears it.
    @Test func homesBindingPushesAndPops() {
        let shows = stacks.homeShowsStatsAndHistory
        #expect(shows.wrappedValue == false)
        shows.wrappedValue = true
        #expect(stacks.home == .statsAndHistory)
        shows.wrappedValue = false
        #expect(stacks.home == nil)
    }

    @Test func moresBindingsPushAndPopTheirOwnPage() {
        let licences = stacks.moreShows(.licences)
        let debug = stacks.moreShows(.debug)
        licences.wrappedValue = true
        #expect(stacks.more == .licences)
        #expect(licences.wrappedValue && !debug.wrappedValue)
        licences.wrappedValue = false
        #expect(stacks.more == nil)
    }

    /// A page's destination setting itself down does not pop another page that has taken its place.
    @Test func settingDownAPageNotUpLeavesThePageUp() {
        stacks.more = .debug
        stacks.moreShows(.licences).wrappedValue = false
        #expect(stacks.more == .debug)
    }

    /// The app's one TabStacks reads the app's settings.
    @Test func theAppsStacksFollowItsSettings() throws {
        let app = try AppModel.load(settings: settings, historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
        app.tabStacks.home = .statsAndHistory
        #expect(!app.tabStacks.isAtRoot(.home))
        app.settings[.detailedStats] = false
        #expect(app.tabStacks.isAtRoot(.home))
    }
}
