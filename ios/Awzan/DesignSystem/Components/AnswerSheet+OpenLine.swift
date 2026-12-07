// When the answer sheet's head draws the line that opens it in the note's place.

extension AnswerSheet {
    /// Whether the head draws the open line in place of the note: only on a short sheet
    /// that has more to show. A tall sheet, or a short one that shows every block, draws
    /// the note.
    ///
    ///     short, the details hidden         the open line
    ///     short, every block fits           the note
    ///     tall                              the note
    ///
    /// Used by: openLineButton, and AnswerSheetTests.
    nonisolated static func drawsOpenLine(at height: AnswerSheetHeight, drawsEveryBlock: Bool) -> Bool {
        switch height {
        case .short: return !drawsEveryBlock
        case .tall:  return false
        }
    }
}
