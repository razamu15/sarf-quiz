// Whether the answer sheet shows every block at rest, worked out from its height and room alone.

import CoreGraphics

extension AnswerSheet {
    /// Whether the sheet shows every block at rest: always when tall; when short, only
    /// once every block is measured to fit the short room.
    ///
    ///     tall                                           every block
    ///     short, room 240, every block 190 tall          every block, and no handle
    ///     short, room 240, every block 410 tall          the head and Continue
    ///     short, the room or the height not yet known    the head and Continue
    ///
    /// Used by: standsTall, and AnswerSheetTests.
    nonisolated static func drawsEveryBlock(at height: AnswerSheetHeight, shortRoom: CGFloat?,
                                            everyBlockHeight: CGFloat?) -> Bool {
        switch height {
        case .tall:
            return true
        case .short:
            guard let shortRoom, let everyBlockHeight else { return false }
            return everyBlockHeight <= shortRoom
        }
    }
}
