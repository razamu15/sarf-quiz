// The segmented row's three sizes: the regular row fills the width; the small one
// sits beside a label at its own width; the large one stacks the Arabic under the English.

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

    @Test func theLargeRowIsFiftySixPointsFillsTheWidthAndStacksTheArabic() {
        let size = SegmentedRowSize.large
        #expect(size.segmentHeight == 56)
        #expect(size.segmentSidePadding == Midad.space2)
        #expect(size.segmentRadius == 10)
        #expect(size.trackPadding == 3)
        #expect(size.fillsWidth)
        #expect(size.stacksArabic)
        #expect(!SegmentedRowSize.regular.stacksArabic)
        #expect(!SegmentedRowSize.small.stacksArabic)
    }
}
