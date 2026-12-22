// What a tick row draws: a gold box only when the student ticked it, and never less than a tap high.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct TickRowTests {
    /// The box is `select` once ticked. A row that is always in never draws it.
    @Test func onlyARowTheStudentTickedIsGold() throws {
        func isGold(_ row: TickRow) throws -> Bool {
            try RenderedView(row.frame(width: 320).background(Midad.raised)).contains(Midad.select, tolerance: 2)
        }
        #expect(try isGold(TickRow("Sound", detail: nil, trailing: nil, isTicked: true) {}))
        #expect(try !isGold(TickRow("Sound", detail: nil, trailing: nil, isTicked: false) {}))
        #expect(try !isGold(TickRow(included: "The past", detail: nil, trailing: .note("Included"))))
        #expect(try !isGold(TickRow("Forms", value: "Form I") {}))
    }

    @Test func aRowIsAtLeastATapHigh() throws {
        let row = try RenderedView(TickRow("Sound", detail: nil, trailing: nil, isTicked: true) {}.frame(width: 320))
        #expect(row.size.height >= Midad.tapTarget - 0.01, "\(row.size)")
    }
}
