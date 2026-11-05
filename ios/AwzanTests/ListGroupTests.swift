// What a list group draws: a bordered raised box, with one hairline between each two rows and none after the last.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ListGroupTests {
    private func row(_ title: String) -> ListRow {
        ListRow(title, subtitle: "No weak letters — the foundation.") {}
    }

    /// The pixel a colour is drawn as, read off a 1pt square of it.
    ///
    /// Used by: aHairlineSitsBetweenRowsOnly, to tell the hairline from a row.
    private func swatch(_ color: Color) throws -> RenderedView.Pixel {
        try RenderedView(Rectangle().fill(color).frame(width: 1, height: 1)).pixel(at: CGPoint(x: 0.5, y: 0.5))
    }

    /// Two rows are twice one row, plus the 1pt hairline between them. In three rows,
    /// the hairlines lie where each row ends, and under the last row is the row, not a
    /// hairline, down to the border.
    @Test func aHairlineSitsBetweenRowsOnly() throws {
        let one = try RenderedView(ListGroup { row("Sound verbs") }.frame(width: 360))
        let two = try RenderedView(ListGroup { row("Sound verbs"); row("Weak verbs") }.frame(width: 360))
        let three = try RenderedView(ListGroup { row("Sound verbs"); row("Weak verbs"); row("Mazīd fīhi") }
            .frame(width: 360))
        #expect(abs(two.size.height - (2 * one.size.height + 1)) < 0.5, "\(one.size) \(two.size)")
        #expect(abs(three.size.height - (3 * one.size.height + 2)) < 0.5, "\(one.size) \(three.size)")
        let (line, raised) = (try swatch(Midad.line), try swatch(Midad.raised))
        // Down the middle, clear of the text: 300pt in, past each row's words.
        let rowHeight = one.size.height
        for hairline in [rowHeight + 0.5, 2 * rowHeight + 1.5] {
            #expect(three.pixel(at: CGPoint(x: 300, y: hairline)) == line, "no hairline at \(hairline)")
        }
        // The border is the last 1pt; the 1pt above it is the last row's own.
        #expect(three.pixel(at: CGPoint(x: 300, y: three.size.height - 1.5)) == raised)
    }

    @Test func theGroupIsARaisedBoxBorderedInLine() throws {
        let drawn = try RenderedView(ListGroup { row("Sound verbs") }.frame(width: 360))
        #expect(drawn.contains(Midad.raised, tolerance: 1))
        #expect(drawn.contains(Midad.line, tolerance: 1))
    }
}
