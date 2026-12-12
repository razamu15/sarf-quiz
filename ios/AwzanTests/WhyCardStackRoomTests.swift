// Whether an Explain card's strip and the table fit together: up to the last point, and not one past it.

import CoreGraphics
import Testing
@testable import Awzan

@MainActor
struct WhyCardStackRoomTests {
    private func tableRoom(screen: CGFloat, strip: CGFloat = 48, closedUpTable: CGFloat = 600) -> CGFloat? {
        WhyCardStackRoom(screen: screen, strip: strip, closedUpTable: closedUpTable).tableRoom
    }

    /// The table may take all that the strip and the gap leave, so its rows need not close up.
    @Test func theTableGetsWhatTheStripLeaves() {
        #expect(tableRoom(screen: 778) == 778 - 48 - WhyCardStackRoom.gap)
    }

    @Test func theyFitToTheLastPoint() {
        let needed = 600 + 48 + WhyCardStackRoom.gap
        #expect(tableRoom(screen: needed) == 600)
        #expect(tableRoom(screen: needed - 1) == nil)
    }

    /// Over a plain screen the closed-up table keeps the spacing it had; only under a strip
    /// does it set its blocks closer still.
    @Test func onlyUnderAStripDoTheBlocksCloseUpFurther() {
        #expect(FullTablePeekSpacing.tight.rowRoom == FullTablePeekSpacing.tightUnderStrip.rowRoom)
        #expect(FullTablePeekSpacing.tight.headingLift == 0)
        #expect(FullTablePeekSpacing.tightUnderStrip.betweenBlocks < FullTablePeekSpacing.tight.betweenBlocks)
    }

    /// A strip on two lines can be what doesn't fit.
    @Test func aTallerStripCanPushItselfOut() {
        #expect(tableRoom(screen: 680) != nil)
        #expect(tableRoom(screen: 680, strip: 80) == nil)
    }
}
