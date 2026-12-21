// The sheet's gallery pages: the names scripts pass to show each one alone.

import Testing
@testable import Awzan

@MainActor
struct NotCoveredYetSheetBenchTests {
    /// agent-gallery-shot.sh takes these names, so they are pinned as literals.
    @Test func eachPageIsShownAloneByItsName() {
        for name in ["not-covered-tables", "not-covered-tables-unfolded", "not-covered-verbs",
                     "not-covered-verbs-unfolded", "not-covered-verbs-intermediate", "not-covered-nothing-left",
                     "not-covered-largest-text"] {
            #expect(DesignSystemGallery.Page(named: name) == .bench(id: name), "\(name)")
            #expect(DesignSystemGallery.Page(named: "\(name)-night") == .bench(id: "\(name)-night"), "\(name)")
        }
    }
}
