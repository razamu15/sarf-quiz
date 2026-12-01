// Where the line round a hit cell runs: on the cell's edges inside the grid, half its weight in from the grid's own edge.

import CoreGraphics
import Testing
@testable import Awzan

struct ParadigmGridHitOutlineTests {
    private let inside = (leading: false, trailing: false, bottom: false)

    /// A cell inside the grid has its line on its own edges, so a neighbour's line lands
    /// on the same place.
    @Test func insideTheGridTheLineIsOnTheCellsEdges() {
        let cell = CGRect(x: 120, y: 90, width: 120, height: 50)
        #expect(ParadigmGridHitOutline.lineRect(of: cell, onGridEdge: inside) == cell)
    }

    /// Two cells that touch put their lines on the one edge between them.
    @Test func twoCellsThatTouchPutTheirLinesOnOneEdge() {
        let above = ParadigmGridHitOutline.lineRect(of: CGRect(x: 240, y: 90, width: 120, height: 50),
                                                    onGridEdge: (leading: false, trailing: true, bottom: false))
        let below = ParadigmGridHitOutline.lineRect(of: CGRect(x: 240, y: 140, width: 120, height: 50),
                                                    onGridEdge: (leading: false, trailing: true, bottom: false))
        #expect(above.maxY == below.minY)
    }

    /// Along the grid's own edge the line comes 1pt in, half its weight, so none of it is
    /// cut off; the other sides stay on the cell's edges.
    @Test func alongTheGridsEdgeTheLineComesIn() {
        let corner = CGRect(x: 240, y: 250, width: 120, height: 50)
        #expect(ParadigmGridHitOutline.lineRect(of: corner, onGridEdge: (leading: false, trailing: true, bottom: true))
            == CGRect(x: 240, y: 250, width: 119, height: 49))
        let leadingCell = CGRect(x: 0, y: 90, width: 120, height: 50)
        #expect(ParadigmGridHitOutline.lineRect(of: leadingCell, onGridEdge: (leading: true, trailing: false, bottom: false))
            == CGRect(x: 1, y: 90, width: 119, height: 50))
    }
}
