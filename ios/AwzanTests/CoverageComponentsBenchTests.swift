// The covered components' gallery pages: the names scripts pass to show each one alone.

import Testing
@testable import Awzan

@MainActor
struct CoverageComponentsBenchTests {
    /// agent-gallery-shot.sh takes these names, so they are pinned as literals.
    @Test func eachPageIsShownAloneByItsName() {
        for name in ["example-words", "topic-card", "tick-row", "tick-section", "level-card", "not-covered-yet"] {
            #expect(DesignSystemGallery.Page(named: name) == .bench(id: name), "\(name)")
            #expect(DesignSystemGallery.Page(named: "\(name)-night") == .bench(id: "\(name)-night"), "\(name)")
        }
    }
}
