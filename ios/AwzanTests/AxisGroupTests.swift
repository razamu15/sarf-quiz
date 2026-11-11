// What an axis group draws: an `under` group sits 22pt in, behind a 2pt rule in `line` 8pt
// from the edge; a graded row's mark; a hint under the chips.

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

    /// The rule is the 2pt from 8 to 10 points in: 8pt from the stack's edge, then the
    /// rule, then 12pt to the label and chips.
    @Test func theUnderRuleSitsEightPointsIn() throws {
        let rule = try #require(try RenderedView(group(.under)).span(of: Midad.line, tolerance: 1))
        // Drawn positions are thirds of a point, so they are compared to within a hair.
        #expect(abs(rule.lowerBound - 8) < 0.01)
        #expect(abs(rule.upperBound - 10) < 0.01)
    }

    /// A graded row's ✓ or ✕ is drawn at its label's far end, in its own colour.
    @Test func aGradedGroupDrawsItsMark() throws {
        func voice(_ mark: VerdictMark?) throws -> RenderedView {
            try RenderedView(AxisGroup("Voice", mark: mark, level: .top) {
                Chip(ChipLabel(english: "maʿrūf"), isSelected: true) {}
            })
        }
        let unmarked = try voice(nil)
        #expect(try voice(.tick).contains(Midad.correct))
        #expect(!unmarked.contains(Midad.correct))
        // A chip's light text on its dark fill passes near `wrong` at its edges, so
        // the ✕ is found by the area it adds.
        #expect(try voice(.cross).area(of: Midad.wrong) - unmarked.area(of: Midad.wrong) > 10)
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

    /// A collapsed group is one line, its label beside the chip, so it is as tall as the
    /// chip: the label's 18pt line and the 8pt under it go.
    @Test func aCollapsedGroupIsOneLine() throws {
        func tense(isCollapsed: Bool) throws -> RenderedView {
            try RenderedView(AxisGroup("Tense", mark: .tick, level: .top, isCollapsed: isCollapsed) {
                Chip(ChipLabel(english: "present", arabic: "مُضَارِع"), answer: .correct, picking: .one) {}
            }.frame(width: 360))
        }
        #expect(try tense(isCollapsed: true).size.height < tense(isCollapsed: false).size.height - 20)
    }
}
