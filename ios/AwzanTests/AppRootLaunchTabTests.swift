// The names AWZAN_TAB accepts, and the tab each opens. Nothing here draws
// anything.

import Foundation
import Testing
@testable import Awzan

/// The tests that open a tab get their own empty settings storage, deleted
/// afterwards.
@MainActor
final class AppRootLaunchTabTests {
    private let storageName = "AppRootLaunchTabTests-\(UUID().uuidString)"

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    private func loadApp() throws -> AppModel {
        try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))))
    }

    /// Scripts pass these names in, so each is pinned as a literal.
    @Test func tabNamesArePinned() {
        #expect(AppTab.allCases.map(AppRoot.launchName(of:)) == ["home", "practice", "tables", "more"])
    }

    @Test func eachNameOpensItsTab() {
        #expect(AppRoot.launchTab(named: "home") == .home)
        #expect(AppRoot.launchTab(named: "practice") == .practice)
        #expect(AppRoot.launchTab(named: "tables") == .tables)
        #expect(AppRoot.launchTab(named: "more") == .more)
    }

    /// A tab's title is not its name, and a name the app doesn't know opens nothing.
    @Test func aNameThatIsNoTabsOpensNothing() {
        #expect(AppRoot.launchTab(named: "More") == nil)
        #expect(AppRoot.launchTab(named: "settings") == nil)
        #expect(AppRoot.launchTab(named: "") == nil)
    }

    /// What the screenshot script does: AWZAN_TAB=more opens the app on More.
    @Test func theNamedTabIsOpenedAtLaunch() throws {
        let app = try loadApp()
        AppRoot(startup: .success(app)).openLaunchTab(environment: ["AWZAN_TAB": "more"])
        #expect(app.selectedTab == .more)
    }

    @Test func withoutTheSwitchTheAppOpensOnHome() throws {
        let app = try loadApp()
        AppRoot(startup: .success(app)).openLaunchTab(environment: ["AWZAN_GALLERY": "components"])
        #expect(app.selectedTab == .home)
    }
}
