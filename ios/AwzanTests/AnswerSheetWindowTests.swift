// The answer sheet's window: how tall it stands at each openness, and that its height never follows the height it is offered.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct AnswerSheetWindowTests {
    /// The short head 60pt tall, every block 300.
    private let short: CGFloat = 60
    private let tall: CGFloat = 300

    /// Closed, the window is the short head; open, every block.
    @Test func closedItIsTheShortHeadAndOpenEveryBlock() {
        #expect(AnswerSheetWindow.height(short: short, tall: tall, openness: 0) == 60)
        #expect(AnswerSheetWindow.height(short: short, tall: tall, openness: 1) == 300)
    }

    /// In between, it stands in proportion: half open is half way.
    @Test func halfOpenIsHalfWay() {
        #expect(AnswerSheetWindow.height(short: short, tall: tall, openness: 0.5) == 180)
        #expect(AnswerSheetWindow.height(short: short, tall: tall, openness: 0.25) == 120)
    }

    /// A spring carried past either end stops there: never past every block, never under
    /// the short head.
    @Test func itStopsAtEitherEnd() {
        #expect(AnswerSheetWindow.height(short: short, tall: tall, openness: 1.04) == 300)
        #expect(AnswerSheetWindow.height(short: short, tall: tall, openness: -0.1) == 60)
    }

    /// Two blocks, 60 and 240pt tall, as the window's two subviews: the blocks, and the
    /// short head.
    private func window(openness: CGFloat, tallLimit: CGFloat?) -> some View {
        AnswerSheetWindow(openness: openness, tallLimit: tallLimit) {
            VStack(spacing: 0) {
                Color.clear.frame(height: 60)
                ScrollView { Color.clear.frame(height: 240) }
                    .frame(idealHeight: 240, maxHeight: 240)
            }
            Color.clear.frame(height: 60)
        }
    }

    /// The height the window takes when offered this height: its parent here offers
    /// it, then takes whatever height it answers.
    private func height(openness: CGFloat, tallLimit: CGFloat?, offered: CGFloat?) throws -> CGFloat {
        try RenderedView(Offering(height: offered).callAsFunction { window(openness: openness, tallLimit: tallLimit) })
            .size.height
    }

    /// Whatever height the window is offered, it stands at the same height: offered its
    /// own height, or less, or more, half open is still half way. So a parent that offers
    /// it its own last height gets that height back, and the sheet stays docked.
    @Test func itsHeightNeverFollowsTheHeightItIsOffered() throws {
        for offered: CGFloat? in [100, 180, 400, nil] {
            #expect(try height(openness: 0.5, tallLimit: nil, offered: offered) == 180)
        }
    }

    /// The tall limit holds an open window to it, the details giving up the height.
    @Test func theTallLimitHoldsTheOpenWindow() throws {
        for offered: CGFloat? in [100, 400, nil] {
            #expect(try height(openness: 1, tallLimit: 200, offered: offered) == 200)
        }
    }
}

/// A parent that offers its one subview a height, 300pt wide, and stands at the size the
/// subview answers.
///
/// Used by: AnswerSheetWindowTests.
private struct Offering: Layout {
    let height: CGFloat?

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        subviews[0].sizeThatFits(ProposedViewSize(width: 300, height: height))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews[0].place(at: bounds.origin, proposal: ProposedViewSize(width: 300, height: height))
    }
}
