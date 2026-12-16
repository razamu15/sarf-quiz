// The table peek's gallery pages: the names scripts pass to show each one alone.

import Testing
@testable import Awzan

@MainActor
struct FullTablePeekBenchTests {
    @Test func thePageNamesArePinned() {
        #expect(FullTablePeekBench.Page.allCases.map(\.rawValue) == [
            "peek-mabni", "peek-other-moods", "peek-mabni-night", "peek-other-moods-night",
            "peek-mabni-largest", "peek-other-moods-largest", "peek-from-a-card", "peek-from-a-card-night",
            "peek-from-a-gender-card",
        ])
        for page in FullTablePeekBench.Page.allCases {
            #expect(DesignSystemGallery.Page(named: page.rawValue) == .bench(id: page.rawValue))
        }
    }
}
