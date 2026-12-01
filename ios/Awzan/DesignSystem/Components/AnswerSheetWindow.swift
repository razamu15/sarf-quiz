// The answer sheet's window onto its blocks: as tall as the short head, as tall as every block, or anywhere between as it opens.

import SwiftUI

/// Lays the answer sheet's blocks out at their tall height, and stands only as tall as
/// the part of them the sheet shows: the short head when closed, every block when open,
/// and in between as a finger or a spring opens it. The sheet clips it, so the blocks
/// below the window's foot are out of sight above Continue, and slide behind it as the
/// window closes.
///
///     openness 0     ✕ Not quite · the note             the window ends under the head
///     openness 1     … the readings, the explanation and the tips too
///
/// Its two subviews, in order: the blocks (the head with its readings, then the
/// details), and the short head, unseen, whose height is the closed window's.
///
/// CHOICE: the blocks keep their tall layout at every openness, so a drag moves no text
/// and the details' scroll view keeps its size; the window only shows more or less.
///
/// CHOICE: its height comes from the openness and the tall limit alone, never from the
/// height it is offered, so a parent that offers it its own last height gets that height
/// back and the sheet stays docked to the bottom. The openness is animatable, so a tap's
/// spring and a finger move the window through the same heights.
///
/// Used by: AnswerSheet.
struct AnswerSheetWindow: Layout {
    /// How far open the window stands, from 0 at the short head to 1 at every block.
    /// A spring may carry it a little past either end.
    var openness: CGFloat
    /// The most the open window may stand, which the details give up height to keep to;
    /// nil when the sheet's room isn't known yet, and every block is shown.
    let tallLimit: CGFloat?

    nonisolated var animatableData: CGFloat {
        get { openness }
        set { openness = newValue }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? subviews[0].sizeThatFits(.unspecified).width
        let stops = stopHeights(width: width, subviews: subviews)
        return CGSize(width: width, height: Self.height(short: stops.short, tall: stops.tall, openness: openness))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let stops = stopHeights(width: bounds.width, subviews: subviews)
        subviews[0].place(at: bounds.origin, anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: stops.tall))
        subviews[1].place(at: bounds.origin, anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: nil))
    }

    /// The window's closed and open heights at this width: the short head's, and the
    /// blocks' at every block or the tall limit, whichever is less, never under the short head.
    ///
    /// Used by: sizeThatFits and placeSubviews.
    private func stopHeights(width: CGFloat, subviews: Subviews) -> (short: CGFloat, tall: CGFloat) {
        let short = subviews[1].sizeThatFits(ProposedViewSize(width: width, height: nil)).height
        let everyBlock = subviews[0].sizeThatFits(ProposedViewSize(width: width, height: nil)).height
        let room = tallLimit.map { min(everyBlock, $0) } ?? everyBlock
        let tall = subviews[0].sizeThatFits(ProposedViewSize(width: width, height: room)).height
        return (short, max(tall, short))
    }

    /// The window's height at an openness, kept between short and tall.
    ///
    ///     short 60, tall 300, openness 0.5     →  180
    ///     short 60, tall 300, openness 1.04    →  300
    ///
    /// Used by: the layout; AnswerSheetWindowTests.
    nonisolated static func height(short: CGFloat, tall: CGFloat, openness: CGFloat) -> CGFloat {
        short + (tall - short) * min(max(openness, 0), 1)
    }
}
