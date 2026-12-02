// The Practice and Home components' gallery pages: the names scripts pass to show each one alone.

import Testing
@testable import Awzan

@MainActor
struct PracticeHomeBenchTests {
    /// agent-gallery-shot.sh takes these names, so they are pinned as literals.
    @Test func eachPageIsShownAloneByItsName() {
        for name in ["chart-scope", "disclosure-card", "setup-bar", "stat-strip", "drill-card", "list-and-quote"] {
            #expect(DesignSystemGallery.Page(named: name) == .bench(id: name), "\(name)")
            #expect(DesignSystemGallery.Page.names.contains(name), "\(name)")
        }
    }
}
