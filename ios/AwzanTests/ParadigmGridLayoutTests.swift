// The paradigm grid's two layouts: rows, spans, where the person changes, and where each cell goes.

import Testing
@testable import Awzan

struct ParadigmGridLayoutTests {
    @Test func theGridHasThreeColumns() {
        #expect(ParadigmGridLayout.columnCount == 3)
    }

    /// he · she · you (m) · you (f) · I and we; the last row has نَحْنُ across two columns.
    @Test func theFullChartIsFiveRowsWithWeSpanningTwo() {
        #expect(ParadigmGridLayout.fullChart.rows.map(\.columnSpans) == [
            [1, 1, 1], [1, 1, 1], [1, 1, 1], [1, 1, 1], [1, 2],
        ])
    }

    /// The command is second person only: two rows, nothing spanning.
    @Test func theCommandIsTwoRowsOfThree() {
        #expect(ParadigmGridLayout.command.rows.map(\.columnSpans) == [[1, 1, 1], [1, 1, 1]])
    }

    /// A heavier rule opens "you" (the third row) and "I" (the fifth).
    @Test func theFullChartOpensAPersonBeforeRowsThreeAndFive() {
        #expect(ParadigmGridLayout.fullChart.rows.map(\.opensPerson) == [false, false, true, false, true])
    }

    @Test func theCommandIsOnePersonWithNoHeavierRule() {
        #expect(ParadigmGridLayout.command.rows.map(\.opensPerson) == [false, false])
    }

    @Test func eachLayoutTakesItsChartsCells() {
        #expect(ParadigmGridLayout.fullChart.cellCount == 14)
        #expect(ParadigmGridLayout.command.cellCount == 6)
    }

    /// Cells come in chart order and fill the rows in turn: أَنَا is 12 and نَحْنُ is 13.
    @Test func theCellsFillTheRowsInChartOrder() {
        #expect(ParadigmGridLayout.fullChart.cellIndicesByRow == [
            [0, 1, 2], [3, 4, 5], [6, 7, 8], [9, 10, 11], [12, 13],
        ])
        #expect(ParadigmGridLayout.command.cellIndicesByRow == [[0, 1, 2], [3, 4, 5]])
    }

    /// The hairline after a cell is drawn unless the cell reaches the grid's left edge.
    @Test func onlyTheLastColumnReachesTheEdge() {
        let row = ParadigmGridRow(columnSpans: [1, 1, 1], opensPerson: false)
        #expect([0, 1, 2].map { row.reachesLastColumn(cell: $0) } == [false, false, true])
    }

    @Test func weReachesTheEdgeAcrossTwoColumns() {
        let iAndWe = ParadigmGridLayout.fullChart.rows[4]
        #expect([0, 1].map { iAndWe.reachesLastColumn(cell: $0) } == [false, true])
    }
}
