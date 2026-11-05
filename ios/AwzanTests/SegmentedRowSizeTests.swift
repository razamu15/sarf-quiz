// The segmented row's two sizes: the regular row fills the width; the small one
// sits beside a label at its own width.

import Testing
@testable import Awzan

struct SegmentedRowSizeTests {
    @Test func theRegularRowIsThirtyEightPointsAndFillsTheWidth() {
        let size = SegmentedRowSize.regular
        #expect(size.segmentHeight == 38)
        #expect(size.segmentSidePadding == Midad.space2)
        #expect(size.segmentRadius == 8)
        #expect(size.trackPadding == 3)
        #expect(size.fillsWidth)
    }

    @Test func theSmallRowIsThirtyPointsAndSizedToItsContent() {
        let size = SegmentedRowSize.small
        #expect(size.segmentHeight == 30)
        #expect(size.segmentSidePadding == 11)
        #expect(size.segmentRadius == 7)
        #expect(size.trackPadding == 2)
        #expect(!size.fillsWidth)
    }
}
