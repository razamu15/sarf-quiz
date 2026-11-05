// The design-system gallery's pages: the names AWZAN_GALLERY accepts, and what
// each page shows. Nothing here draws anything.

import Testing
@testable import Awzan

@MainActor
struct DesignSystemGalleryTests {
    typealias Page = DesignSystemGallery.Page

    /// What a page shows, by name, in the page's order.
    private func shown(_ page: Page) -> [String] {
        DesignSystemGallery.TokenSection.allCases.filter { page.shows($0) }.map(\.rawValue)
            + DesignSystemGallery.benches.filter { page.shows($0) }.map(\.id)
    }

    // MARK: Names

    /// Scripts pass these names in, so each is pinned as a literal. A new bench
    /// adds its id after them.
    @Test func pageNamesArePinned() {
        #expect(Page.names.starts(with: ["type", "colour", "shadow", "components"]))
        #expect(Page.names.contains("tables-components"))
    }

    /// A bench id that repeats another, or a token section's name, could never
    /// be shown alone.
    @Test func noTwoPagesShareAName() {
        #expect(Set(Page.names).count == Page.names.count, "\(Page.names)")
    }

    @Test func eachNameAsksForItsPage() {
        #expect(Page(named: "type") == .tokens(.type))
        #expect(Page(named: "colour") == .tokens(.colour))
        #expect(Page(named: "shadow") == .tokens(.shadow))
        #expect(Page(named: "components") == .everyBench)
        #expect(Page(named: "tables-components") == .bench(id: "tables-components"))
    }

    @Test func aNameTheGalleryDoesNotKnowIsNoPage() {
        #expect(Page(named: "tables") == nil)
        #expect(Page(named: "") == nil)
    }

    // MARK: What each page shows

    @Test func eachPageShowsWhatItNames() {
        let benchIDs = DesignSystemGallery.benches.map(\.id)
        #expect(shown(.everything) == ["type", "colour", "shadow"] + benchIDs)
        #expect(shown(.tokens(.type)) == ["type"])
        #expect(shown(.tokens(.shadow)) == ["shadow"])
        #expect(shown(.everyBench) == benchIDs)
        #expect(shown(.bench(id: "tables-components")) == ["tables-components"])
    }

    /// Every name the gallery accepts shows something, so no screenshot is blank.
    @Test func noPageIsBlank() throws {
        for name in Page.names {
            let page = try #require(Page(named: name), "\(name)")
            #expect(!shown(page).isEmpty, "\(name)")
        }
    }
}
