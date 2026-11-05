// The names AWZAN_TAB accepts, and the tab each opens. Nothing here draws
// anything.

import Testing
@testable import Awzan

@MainActor
struct AppRootLaunchTabTests {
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
}
