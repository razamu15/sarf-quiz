// What an axis group draws: an `under` group sits 22pt in, behind a 2pt rule in `line`.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct AxisGroupTests {
    private func group(_ level: AxisLevel) -> some View {
        AxisGroup("Iʿrāb", note: "select all that apply", level: level) {
            Chip(ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع"), answer: .untouched, picking: .many) {}
            Chip(ChipLabel(english: "manṣūb", arabic: "مَنْصُوب"), answer: .untouched, picking: .many) {}
        }
    }

    /// A tight tolerance, because a strong border's soft edge on a raised fill comes
    /// within a few levels of `line`.
    @Test func anUnderGroupDrawsItsRule() throws {
        #expect(try RenderedView(group(.under)).contains(Midad.line, tolerance: 1))
        #expect(!(try RenderedView(group(.top)).contains(Midad.line, tolerance: 1)))
    }

    /// 8pt before the rule, 2pt of rule, 12pt after it.
    @Test func anUnderGroupSitsTwentyTwoPointsIn() throws {
        let under = try RenderedView(group(.under))
        let top = try RenderedView(group(.top))
        // Drawn sizes are thirds of a point, so they are compared to within a hair.
        #expect(abs(under.size.width - top.size.width - 22) < 0.01)
        #expect(abs(under.size.height - top.size.height) < 0.01)
    }

    @Test func aHintAddsALineUnderTheChips() throws {
        let plain = try RenderedView(AxisGroup("Voice", level: .top) {
            Chip(ChipLabel(english: "maʿrūf"), isSelected: true) {}
        })
        let hinted = try RenderedView(AxisGroup("Voice", hint: "The amr has neither voice nor iʿrāb.", level: .top) {
            Chip(ChipLabel(english: "maʿrūf"), isSelected: true) {}
        })
        #expect(hinted.size.height > plain.size.height)
    }
}
