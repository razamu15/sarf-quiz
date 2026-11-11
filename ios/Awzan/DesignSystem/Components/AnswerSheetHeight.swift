// The answer sheet's two heights: short, with the head and Continue, or tall, with every block.

import CoreGraphics

/// How tall the answer sheet stands, and what its handle does there.
///
///     short   ✕ Not quite · the note · [Full table] · Continue         a tap or a drag up opens it
///     tall    … the readings, a typed miss's diff, the explanation, the tips      a tap or a drag down closes it
///
/// Used by: AnswerSheet, which draws the blocks of its height; QuizAnswerSheetSection,
/// which picks it from whether the student opened the sheet; the gallery's
/// QuizComponentsBench; and AnswerSheetTests.
public enum AnswerSheetHeight {
    /// The head without its readings, and Continue, so the card above stays in view.
    /// A sheet whose every block fits in `room` shows them all, with no handle.
    /// `room` is nil until the screen is measured, and the handle shows meanwhile.
    case short(room: CGFloat?, open: AnswerSheetButton)
    /// Every block, the details scrolling inside the sheet when it is offered less
    /// height than they need.
    case tall(close: AnswerSheetButton)
}
