// What an axis group draws: an `under` group sits 22pt in, behind a 2pt rule in `line` 8pt
// from the edge; a graded row's mark.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct AxisGroupTests {
    private func group(_ level: AxisLevel) -> some View {
        AxisGroup("Iʿrāb", aside: .howToAnswer("select all that apply"), level: level) {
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

    private func missedRow(_ label: String, width: CGFloat, size: DynamicTypeSize) throws -> RenderedView {
        try RenderedView(AxisGroup(label, mark: .cross, level: .top, why: AnswerSheetButton("Explain") {}) {
            Chip(ChipLabel(english: "he"), answer: .wrong, picking: .many) {}
        }
        .frame(width: width)
        .environment(\.dynamicTypeSize, size))
    }

    /// The button stands beside every row's name on the narrowest phone, so a missed row is
    /// as tall as it is with all the room it could want.
    @Test(arguments: ["Form", "Tense", "Iʿrāb", "Voice", "Pronoun", "Subject", "Gender", "Person", "Number"])
    func theButtonStandsBesideTheName(label: String) throws {
        let narrow = try missedRow(label, width: 288, size: .large)
        let wide = try missedRow(label, width: 1000, size: .large)
        #expect(abs(narrow.size.height - wide.size.height) < 0.01)
    }

    /// At the largest text Pronoun and the button don't fit side by side, so the button goes
    /// under the name, which keeps its one line: the row grows by the button, not by a line of
    /// a broken word.
    @Test(arguments: [288.0, 343.0, 361.0])
    func atTheLargestTextTheButtonGoesUnderTheName(width: CGFloat) throws {
        let row = try missedRow("Pronoun", width: width, size: .accessibility5)
        let name = try RenderedView(SectionLabel("Pronoun", mark: .cross).frame(width: 1000)
            .environment(\.dynamicTypeSize, .accessibility5))
        let button = try RenderedView(AxisGroupWhyButton(button: AnswerSheetButton("Explain") {})
            .environment(\.dynamicTypeSize, .accessibility5))
        let chip = try RenderedView(Chip(ChipLabel(english: "he"), answer: .wrong, picking: .many) {}
            .environment(\.dynamicTypeSize, .accessibility5))
        let expected = name.size.height + button.size.height + chip.size.height + 2 * Midad.space2
        #expect(abs(row.size.height - expected) < 1, "\(row.size) \(expected)")
    }

    /// Check moves nothing: a row is the same size before Check, right, and missed with its
    /// Explain button, though the chips gain marks and the row an outline.
    @Test(arguments: [AxisLevel.top, .under])
    func aRowKeepsItsSizeOnCheck(level: AxisLevel) throws {
        func row(_ states: [AnswerState], aside: AxisGroupAside?, mark: VerdictMark?, why: Bool) throws -> CGSize {
            try RenderedView(AxisGroup("Pronoun", aside: aside, mark: mark, level: level,
                                       why: why ? AnswerSheetButton("Explain") {} : nil) {
                Chip(ChipLabel(english: "she", arabic: "هِيَ"), answer: states[0], picking: .many) {}
                Chip(ChipLabel(english: "you two (m)", arabic: "أَنْتُمَا"), answer: states[1], picking: .many) {}
                Chip(ChipLabel(english: "we", arabic: "نَحْنُ"), answer: states[2], picking: .many) {}
            }.frame(width: 361)).size
        }
        let before = try row([.untouched, .picked, .untouched], aside: .howToAnswer("select all that apply"),
                             mark: nil, why: false)
        let right = try row([.rest, .correct, .rest], aside: nil, mark: .tick, why: false)
        let missed = try row([.missed, .correct, .rest], aside: .found("1 of 2 found"), mark: .cross, why: true)
        #expect(abs(before.height - right.height) < 0.01)
        #expect(abs(before.height - missed.height) < 0.01)
    }

    /// A missed row is outlined; a right one is not.
    @Test func onlyAMissedRowIsOutlined() throws {
        func outline(_ mark: VerdictMark) throws -> CGFloat {
            try RenderedView(AxisGroup("Tense", mark: mark, level: .top) {
                Chip(ChipLabel(english: "past"), answer: .rest, picking: .one) {}
            }.frame(width: 300).padding(12)).area(of: Midad.wrong)
        }
        #expect(try outline(.cross) > outline(.tick) + 300)
    }
}
