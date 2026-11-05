// What the chart scope draws: an axis that cannot apply disables its chips in place, Iʿrāb sits under Tense
// behind its rule, the hint follows Voice, and the count closes the stack.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ChartScopeTests {
    private let tense = ChartScopeAxis("Tense", note: nil, hint: nil, applies: true, chips: [
        ChartScopeChip(ChipLabel(english: "māḍī", arabic: "مَاضٍ"), isSelected: true) {},
        ChartScopeChip(ChipLabel(english: "muḍāriʿ", arabic: "مُضَارِع"), isSelected: true) {},
    ])

    private func mood(applies: Bool) -> ChartScopeAxis {
        ChartScopeAxis("Iʿrāb", note: applies ? "of the muḍāriʿ" : "needs the muḍāriʿ", hint: nil,
                       applies: applies, chips: [
                           ChartScopeChip(ChipLabel(english: "marfūʿ"), isSelected: true) {},
                           ChartScopeChip(ChipLabel(english: "manṣūb"), isSelected: false) {},
                       ])
    }

    private func voice(applies: Bool, hint: String?) -> ChartScopeAxis {
        ChartScopeAxis("Voice", note: nil, hint: hint, applies: applies, chips: [
            ChartScopeChip(ChipLabel(english: "maʿrūf"), isSelected: true) {},
            ChartScopeChip(ChipLabel(english: "majhūl"), isSelected: false) {},
        ])
    }

    private func scope(moodApplies: Bool = true, voiceApplies: Bool = true, hint: String? = nil) throws -> RenderedView {
        try RenderedView(ChartScope(tense: tense, mood: mood(applies: moodApplies),
                                    voice: voice(applies: voiceApplies, hint: hint),
                                    count: "2 of 9", countLabel: "charts in scope")
            .frame(width: 360))
    }

    /// A chosen chip is filled with `select`; once its axis cannot apply it is drawn
    /// dashed instead, and nothing moves.
    @Test func anAxisThatCannotApplyDisablesItsChipsInPlace() throws {
        let applying = try scope()
        let off = try scope(voiceApplies: false)
        // The maʿrūf chip is about 40pt by 70pt.
        #expect(applying.area(of: Midad.select) - off.area(of: Midad.select) > 1_500)
        #expect(abs(applying.size.height - off.size.height) < 0.01)
        let moodOff = try scope(moodApplies: false)
        #expect(applying.area(of: Midad.select) - moodOff.area(of: Midad.select) > 1_500)
    }

    /// The only rule in `line` is Iʿrāb's, between Tense's chips and Voice's label.
    @Test func iʿrābSitsUnderTenseBehindItsRule() throws {
        let drawn = try scope()
        let rule = try #require(drawn.bounds(of: Midad.line, tolerance: 1))
        // Tense is a label and a row of chips, about 66pt; Voice and the count take
        // about 100pt under the rule.
        #expect(rule.minY > 60, "\(rule)")
        #expect(drawn.size.height - rule.maxY > 90, "\(rule) \(drawn.size)")
        // 8pt in from the edge, 2pt wide.
        #expect(abs(rule.minX - 8) < 0.5 && abs(rule.width - 2) < 0.5, "\(rule)")
    }

    @Test func theHintIsALineUnderVoice() throws {
        let plain = try scope(voiceApplies: false)
        let hinted = try scope(voiceApplies: false,
                               hint: "The amr has neither voice nor iʿrāb — it is one chart on its own.")
        #expect(hinted.size.height - plain.size.height > 15)
    }

    /// The scope is the three groups, then 16pt, then the count's 18pt line.
    @Test func theCountClosesTheStack() throws {
        let drawn = try scope()
        let groups = try RenderedView(
            AxisStack {
                AxisGroup("Tense", level: .top) {
                    Chip(ChipLabel(english: "māḍī", arabic: "مَاضٍ"), isSelected: true) {}
                    Chip(ChipLabel(english: "muḍāriʿ", arabic: "مُضَارِع"), isSelected: true) {}
                }
                AxisGroup("Iʿrāb", note: "of the muḍāriʿ", level: .under) {
                    Chip(ChipLabel(english: "marfūʿ"), isSelected: true) {}
                    Chip(ChipLabel(english: "manṣūb"), isSelected: false) {}
                }
                AxisGroup("Voice", level: .top) {
                    Chip(ChipLabel(english: "maʿrūf"), isSelected: true) {}
                    Chip(ChipLabel(english: "majhūl"), isSelected: false) {}
                }
            }
            .frame(width: 360)
        )
        #expect(abs(drawn.size.height - groups.size.height - (16 + 18)) < 0.5, "\(drawn.size) \(groups.size)")
    }
}
