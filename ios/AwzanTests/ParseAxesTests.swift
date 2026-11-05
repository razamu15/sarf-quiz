// What the parse card draws: each row's chips take the row's picking, so a many row has its
// tick boxes from the first draw; a row's note follows its label; an under row sits in behind its rule.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ParseAxesTests {
    private func tense(_ picking: AnswerPicking, _ level: AxisLevel) -> ParseRow {
        ParseRow("Tense", note: nil, level: level, picking: picking, chips: [
            ParseChip(ChipLabel(english: "past", arabic: "مَاضٍ"), isPicked: false) {},
            ParseChip(ChipLabel(english: "present", arabic: "مُضَارِع"), isPicked: true) {},
            ParseChip(ChipLabel(english: "command", arabic: "أَمْر"), isPicked: false) {},
        ])
    }

    /// Three chips, each 26pt wider for its 18pt box and the 8pt after it.
    @Test func aManyRowDrawsATickBoxOnEveryChip() throws {
        let many = try RenderedView(ParseAxes([tense(.many, .top)]))
        let one = try RenderedView(ParseAxes([tense(.one, .top)]))
        // Drawn sizes are thirds of a point, so they are compared to within a hair.
        #expect(abs(many.size.width - one.size.width - 3 * 26) < 0.01)
    }

    /// A row's note, `select all that apply`, follows its label in faint ink.
    @Test func aRowsNoteFollowsItsLabel() throws {
        func voice(note: String?) -> ParseRow {
            ParseRow("Voice", note: note, level: .top, picking: .many, chips: [
                ParseChip(ChipLabel(english: "maʿrūf", arabic: "مَعْلُوم"), isPicked: false) {},
            ])
        }
        let noted = try RenderedView(ParseAxes([voice(note: "select all that apply")]))
        let plain = try RenderedView(ParseAxes([voice(note: nil)]))
        // A chip's empty box and soft edges come near `inkFaint` here and there; the
        // note is about 225 square points of it.
        #expect(noted.area(of: Midad.inkFaint) - plain.area(of: Midad.inkFaint) > 100)
    }

    @Test func anUnderRowSitsBehindItsRule() throws {
        let under = try RenderedView(ParseAxes([tense(.one, .under)]))
        let top = try RenderedView(ParseAxes([tense(.one, .top)]))
        #expect(abs(under.size.width - top.size.width - 22) < 0.01)
        #expect(under.contains(Midad.line, tolerance: 1))
    }

    /// The rows stack 16pt apart. A drawn height is rounded to a third of a point.
    @Test func rowsStackSixteenPointsApart() throws {
        let one = try RenderedView(ParseAxes([tense(.one, .top)]))
        let two = try RenderedView(ParseAxes([tense(.one, .top), tense(.one, .top)]))
        #expect(abs(two.size.height - (2 * one.size.height + 16)) < 0.5)
    }
}
