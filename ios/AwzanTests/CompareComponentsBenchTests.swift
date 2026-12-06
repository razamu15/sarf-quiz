// The comparison gallery's pages: the ids a screenshot asks for, and that each Night page repeats a Paper one.

import Testing
@testable import Awzan

@MainActor
struct CompareComponentsBenchTests {
    typealias Page = CompareComponentsBench.Page

    /// Screenshot scripts pass these ids in, so each is pinned as a literal.
    @Test func pageIdsArePinned() {
        #expect(Page.allCases.map(\.rawValue) == [
            "compare-components", "compare-components-voice", "compare-components-cases",
            "compare-components-absent", "compare-components-tint", "compare-components-bar",
            "compare-components-night", "compare-components-voice-night", "compare-components-cases-night",
            "compare-components-absent-night", "compare-components-bar-night",
        ])
    }

    @Test func everyPageIsAGalleryBenchUnderItsId() {
        #expect(CompareComponentsBench.benches.map(\.id) == Page.allCases.map(\.rawValue))
    }

    @Test func aNightPageRepeatsAPaperPageAndNothingElseIsNight() {
        for page in Page.allCases {
            #expect(page.isNight == page.rawValue.hasSuffix("-night"), "\(page)")
            #expect(page.paperPage.isNight == false, "\(page)")
        }
    }
}
