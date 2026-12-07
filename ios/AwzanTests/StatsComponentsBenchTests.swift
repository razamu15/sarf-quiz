// The Stats components gallery pages: their ids, which the screenshot script takes, and that each is a page the gallery accepts.

import Testing
@testable import Awzan

@MainActor
struct StatsComponentsBenchTests {
    @Test func theBenchesAreRegisteredUnderTheirIds() {
        let ids = DesignSystemGallery.benches.map(\.id)
        for id in ["stats-components", "stats-components-map", "stats-components-history", "stats-components-states"] {
            #expect(ids.contains(id), "\(id)")
            #expect(DesignSystemGallery.Page(named: id) == .bench(id: id), "\(id)")
        }
    }

}
