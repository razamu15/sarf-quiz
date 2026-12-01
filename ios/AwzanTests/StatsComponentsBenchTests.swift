// The Stats components gallery pages: their ids, which the screenshot script takes, and that each is a page the gallery accepts.

import Testing
@testable import Awzan

@MainActor
struct StatsComponentsBenchTests {
    @Test func theBenchesAreRegisteredUnderTheirIds() {
        let ids = DesignSystemGallery.benches.map(\.id)
        for id in ["stats-components", "stats-components-trend", "stats-components-history", "stats-components-states"] {
            #expect(ids.contains(id), "\(id)")
            #expect(DesignSystemGallery.Page(named: id) == .bench(id: id), "\(id)")
        }
    }

    /// The sample days are the 30 the pages say, in order, with the two gaps the pages show, so three stretches.
    @Test func theSampleTrendHasThirtyDaysAndTwoGaps() {
        let days = StatsSamples.twoGaps
        #expect(days.count == 30)
        #expect(days.map(\.date) == days.map(\.date).sorted())
        #expect(TrendDay.runs(days, calendar: StatsSamples.calendar).count == 3)
    }
}
