// The answer sheet's two heights: short, with the head and Continue, or tall, with every block.

import CoreGraphics

/// Where the answer sheet rests, and what its handle does there.
///
///     short   ✕ Not quite · the note · [Full table] · Continue         a tap or a drag up opens it
///     tall    … the readings, a typed miss's diff, the explanation, the tips      a tap or a drag down closes it
///
/// Used by: AnswerSheet, which draws the blocks of its height; QuizAnswerSheetSection,
/// which picks it from whether the student opened the sheet; the gallery's
/// QuizComponentsBench; and AnswerSheetTests.
public enum AnswerSheetHeight {
    /// The head without its readings, and Continue, so the card above stays in view.
    case short(open: AnswerSheetButton)
    /// Every block, the details scrolling inside the sheet when it has less room than
    /// they need.
    case tall(close: AnswerSheetButton)
}
