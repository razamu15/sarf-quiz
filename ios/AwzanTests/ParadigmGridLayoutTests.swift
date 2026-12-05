// The paradigm grid's two layouts: rows, spans, each row's person and gender, where the person changes, and where each cell goes.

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

    /// he · she · you (m) · you (f) · I and we.
    @Test func eachFullChartRowDeclaresItsPerson() {
        #expect(ParadigmGridLayout.fullChart.rows.map(\.person) == [.third, .third, .second, .second, .first])
    }

    /// The I / we row has no gender, which is nil, not a default.
    @Test func eachFullChartRowDeclaresItsGender() {
        #expect(ParadigmGridLayout.fullChart.rows.map(\.gender) == [.masculine, .feminine, .masculine, .feminine, nil])
    }

    @Test func theCommandIsYouMasculineThenYouFeminine() {
        #expect(ParadigmGridLayout.command.rows.map(\.person) == [.second, .second])
        #expect(ParadigmGridLayout.command.rows.map(\.gender) == [.masculine, .feminine])
    }

    /// A heavier rule opens "you" (the third row) and "I" (the fifth), worked out from
    /// where the person changes.
    @Test func theFullChartOpensAPersonBeforeRowsThreeAndFive() {
        let layout = ParadigmGridLayout.fullChart
        #expect(layout.rows.indices.map(layout.opensPerson(rowAt:)) == [false, false, true, false, true])
    }

    @Test func theCommandIsOnePersonWithNoHeavierRule() {
        let layout = ParadigmGridLayout.command
        #expect(layout.rows.indices.map(layout.opensPerson(rowAt:)) == [false, false])
    }

    /// One label stands beside each person's rows: he and she, the two "you" rows, and I / we.
    @Test func eachPersonHoldsItsRows() {
        #expect(ParadigmGridLayout.fullChart.personSpans == [
            ParadigmGridPersonSpan(person: .third, rows: 0..<2),
            ParadigmGridPersonSpan(person: .second, rows: 2..<4),
            ParadigmGridPersonSpan(person: .first, rows: 4..<5),
        ])
        #expect(ParadigmGridLayout.command.personSpans == [ParadigmGridPersonSpan(person: .second, rows: 0..<2)])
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
        let row = ParadigmGridRow(columnSpans: [1, 1, 1], person: .third, gender: .masculine)
        #expect([0, 1, 2].map { row.reachesLastColumn(cell: $0) } == [false, false, true])
    }

    @Test func weReachesTheEdgeAcrossTwoColumns() {
        let iAndWe = ParadigmGridLayout.fullChart.rows[4]
        #expect([0, 1].map { iAndWe.reachesLastColumn(cell: $0) } == [false, true])
    }

    /// Labels on the right stand beside the singular, the first cell; on the left, beside
    /// the cell that reaches the last column.
    @Test func aCellTouchesTheSideTheLabelsAreOn() {
        let row = ParadigmGridRow(columnSpans: [1, 1, 1], person: .third, gender: .masculine)
        #expect([0, 1, 2].map { row.reachesLabelSide(cell: $0, of: .right) } == [true, false, false])
        #expect([0, 1, 2].map { row.reachesLabelSide(cell: $0, of: .left) } == [false, false, true])
        let iAndWe = ParadigmGridLayout.fullChart.rows[4]
        #expect([0, 1].map { iAndWe.reachesLabelSide(cell: $0, of: .left) } == [false, true])
    }
}
