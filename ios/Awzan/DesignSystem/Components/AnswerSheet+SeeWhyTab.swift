// When the answer sheet draws its See why tab, and how much of it shows as the sheet opens.

import CoreGraphics

extension AnswerSheet {
    /// Whether the sheet draws the tab on its top edge: only on a short sheet that has
    /// more to show. A tall sheet, or a short one that shows every block, draws none.
    ///
    ///     short, the details hidden         the tab
    ///     short, every block fits           no tab
    ///     tall                              no tab
    ///
    /// Used by: seeWhyTab and grabBar, and AnswerSheetTests.
    nonisolated static func drawsSeeWhyTab(at height: AnswerSheetHeight, drawsEveryBlock: Bool) -> Bool {
        switch height {
        case .short: return !drawsEveryBlock
        case .tall:  return false
        }
    }

    /// How much of the tab shows at this openness: all of it at rest, gone a quarter of
    /// the way open, so nothing of it lingers while a finger drags the sheet up.
    ///
    ///     openness 0       1
    ///     openness 0.125   0.5
    ///     openness 0.25    0
    ///
    /// Used by: seeWhyTab, and AnswerSheetTests.
    nonisolated static func seeWhyTabOpacity(openness: CGFloat) -> CGFloat {
        min(1, max(0, 1 - openness * 4))
    }
}
