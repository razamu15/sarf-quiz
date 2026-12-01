// How much of the screen the answer sheet may take: short, and still show every block; and at most.

import CoreGraphics

/// The room the screen gives the answer sheet, in points, each nil until the screen is
/// measured.
///
///     short 260   a short sheet whose every block fits in 260 shows them all, with no handle
///     tall 610    the sheet never stands taller than 610; its details scroll in what is left
///
/// CHOICE: the room is handed in, not read off the height the sheet is offered, so the
/// sheet's height never depends on its own last height.
///
/// Used by: AnswerSheet; QuizAnswerSheetSection, which measures it from the quiz screen;
/// the gallery's QuizComponentsBench; and AnswerSheetTests.
public struct AnswerSheetRoom: Equatable, Sendable {
    /// The most a short sheet may take and still draw every block. Until it is known a
    /// short sheet keeps its handle.
    public let short: CGFloat?
    /// The most the sheet may take at all. Until it is known a tall sheet shows every block.
    public let tall: CGFloat?

    public init(short: CGFloat?, tall: CGFloat?) {
        self.short = short
        self.tall = tall
    }
}
