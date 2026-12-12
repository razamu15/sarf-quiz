// How much shorter the paradigm grid is with its rows closed up.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ParadigmGridRowRoomTests {
    private func height(_ rowRoom: ParadigmGridRowRoom) throws -> CGFloat {
        try RenderedView(ParadigmGrid(.fullChart, cells: ParadigmGridSamples.madi, columnHeads: ParadigmGridSamples.columnHeads,
                                      rowHeads: ParadigmGridSamples.rowHeads, labelling: ParadigmGridSamples.standardLabelling,
                                      rowRoom: rowRoom)
            .frame(width: 362)).size.height
    }

    /// Five rows closed up give back 65pt, which is what a two-line note needs on an iPhone 17 Pro.
    @Test func tightRowsGiveBackRoomForANote() throws {
        #expect(abs(try height(.standard) - height(.tight) - 65) <= 1)
    }
}
