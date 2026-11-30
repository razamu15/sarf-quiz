// The answer sheet's window onto its blocks: as tall as the short head, as tall as every block, or anywhere between while a finger drags it.

import SwiftUI

/// Lays the answer sheet's blocks out at their tall height, and stands only as tall as
/// the part of them the sheet shows: the short head, every block, or anywhere between
/// while a finger drags the sheet. The sheet clips it, so the blocks below the window's
/// foot are out of sight above Continue, and slide behind it as the window closes.
///
///     short   ✕ Not quite · the note             the window ends under the head
///     tall    … the readings, the explanation and the tips too
///
/// Its two subviews, in order: the blocks (the head with its readings, then the
/// details), and the short head, unseen, whose height is the short window's. Offered
/// less height than every block needs, the blocks take what there is.
///
/// CHOICE: the blocks keep their tall layout at every height, so a drag moves no text
/// and the details' scroll view keeps its size; the window only shows more or less.
///
/// Used by: AnswerSheet.
struct AnswerSheetWindow: Layout {
    /// Whether the sheet rests at its tall height rather than its short one.
    let standsTall: Bool
    /// The finger's travel while it drags the sheet, down positive; 0 with no drag.
    let dragTranslation: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? subviews[0].sizeThatFits(.unspecified).width
        let rest = restHeights(width: width, offered: proposal.height, subviews: subviews)
        let height = Self.height(short: rest.short, tall: rest.tall, standsTall: standsTall,
                                 dragTranslation: dragTranslation)
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rest = restHeights(width: bounds.width, offered: proposal.height, subviews: subviews)
        subviews[0].place(at: bounds.origin, anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: rest.tall))
        subviews[1].place(at: bounds.origin, anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: nil))
    }

    /// The short head's height, and the blocks' at the tall window: every block, or as
    /// much of them as the offered height holds, and never less than the short head.
    ///
    /// Used by: sizeThatFits and placeSubviews.
    private func restHeights(width: CGFloat, offered: CGFloat?, subviews: Subviews) -> (short: CGFloat, tall: CGFloat) {
        let short = subviews[1].sizeThatFits(ProposedViewSize(width: width, height: nil)).height
        let everyBlock = subviews[0].sizeThatFits(ProposedViewSize(width: width, height: nil)).height
        let roomForBlocks = min(everyBlock, offered ?? everyBlock)
        let tall = subviews[0].sizeThatFits(ProposedViewSize(width: width, height: roomForBlocks)).height
        return (short, max(tall, short))
    }

    /// The window's height: the height it rests at, moved by the drag, and kept between
    /// short and tall.
    ///
    ///     short 60, tall 300, resting short, dragged 100 up     →  160
    ///     short 60, tall 300, resting tall, dragged 400 down    →  60
    ///
    /// Used by: the layout; AnswerSheet, through openness; AnswerSheetWindowTests.
    nonisolated static func height(short: CGFloat, tall: CGFloat, standsTall: Bool, dragTranslation: CGFloat) -> CGFloat {
        let resting = standsTall ? tall : short
        return min(max(resting - dragTranslation, short), tall)
    }

    /// How far open the window stands, from 0 at short to 1 at tall, the drag included.
    ///
    ///     short 60, tall 300, resting short, dragged 120 up     →  0.5
    ///
    /// Used by: AnswerSheet, which fades the readings in with it; AnswerSheetWindowTests.
    nonisolated static func openness(short: CGFloat, tall: CGFloat, standsTall: Bool, dragTranslation: CGFloat) -> CGFloat {
        // A window with nothing more to show stands fully open.
        guard tall > short else { return 1 }
        let height = height(short: short, tall: tall, standsTall: standsTall, dragTranslation: dragTranslation)
        return (height - short) / (tall - short)
    }
}
