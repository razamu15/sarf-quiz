// The answer sheet's two heights: short, with the head and Continue, or tall, with every block.

import CoreGraphics

/// Where the answer sheet rests, and what its pull bar does there.
///
///     short   ✕ Not quite · the note · [Full table] · Continue         a tap or a drag up opens it
///     tall    … a typed miss's diff, the facts, the tips                     a tap or a drag down closes it
///
/// Used by: AnswerSheet, which draws the blocks of its height; QuizAnswerSheetSection,
/// which picks it from whether the student opened the sheet; the gallery's
/// QuizComponentsBench; and AnswerSheetTests.
public enum AnswerSheetHeight {
    /// The head and Continue, so the card above stays in view. `open` is named by what
    /// opening shows, `See why`, which the pull bar says.
    case short(open: AnswerSheetButton)
    /// Every block, the details scrolling inside the sheet when it has less room than
    /// they need. `close` is named for VoiceOver alone: the bar shows a down chevron.
    case tall(close: AnswerSheetButton)
}
