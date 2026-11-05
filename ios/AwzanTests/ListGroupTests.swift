// What a list group draws: a bordered raised box, with one hairline between each two rows and none after the last.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ListGroupTests {
    private func row(_ title: String) -> ListRow {
        ListRow(title, subtitle: "No weak letters — the foundation.") {}
    }

    /// Two rows are twice one row, plus the 1pt hairline between them.
    @Test func aHairlineSitsBetweenRowsOnly() throws {
        let one = try RenderedView(ListGroup { row("Sound verbs") }.frame(width: 360))
        let two = try RenderedView(ListGroup { row("Sound verbs"); row("Weak verbs") }.frame(width: 360))
        let three = try RenderedView(ListGroup { row("Sound verbs"); row("Weak verbs"); row("Mazīd fīhi") }
            .frame(width: 360))
        #expect(abs(two.size.height - (2 * one.size.height + 1)) < 0.5, "\(one.size) \(two.size)")
        #expect(abs(three.size.height - (3 * one.size.height + 2)) < 0.5, "\(one.size) \(three.size)")
    }

    @Test func theGroupIsARaisedBoxBorderedInLine() throws {
        let drawn = try RenderedView(ListGroup { row("Sound verbs") }.frame(width: 360))
        #expect(drawn.contains(Midad.raised, tolerance: 1))
        #expect(drawn.contains(Midad.line, tolerance: 1))
    }
}
