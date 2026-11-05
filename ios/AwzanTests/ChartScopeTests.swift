// What the chart scope draws: chips disabled in place with their choice shown, Iʿrāb under Tense behind its rule, the note, the hint, the count.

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

    /// A chosen chip on an axis that cannot apply still shows its choice: its dashed
    /// border stays `select`, dimmed with the chip, so marfūʿ differs from manṣūb.
    @Test func aChosenChipStillShowsItsChoiceWhileItsAxisIsOff() throws {
        func drawn(marfuIsChosen: Bool) throws -> RenderedView {
            let irab = ChartScopeAxis("Iʿrāb", note: "needs the muḍāriʿ", hint: nil, applies: false, chips: [
                ChartScopeChip(ChipLabel(english: "marfūʿ"), isSelected: marfuIsChosen) {},
                ChartScopeChip(ChipLabel(english: "manṣūb"), isSelected: false) {},
            ])
            return try RenderedView(ChartScope(tense: tense, mood: irab, voice: voice(applies: true, hint: nil),
                                               count: "2 of 9", countLabel: "charts in scope")
                .frame(width: 360))
        }
        let border = try areaThatDiffers(drawn(marfuIsChosen: true), drawn(marfuIsChosen: false))
        // The dashed border round marfūʿ is about 130 square points.
        #expect(border > 65, "\(border)")
    }

    /// The area, in square points, where two drawings of the same size differ.
    ///
    /// Used by: aChosenChipStillShowsItsChoiceWhileItsAxisIsOff, where the disabled
    /// chip's dimmed border is no token's colour.
    private func areaThatDiffers(_ first: RenderedView, _ second: RenderedView) -> CGFloat {
        // One step is one pixel at the 3x the view is drawn at.
        let step: CGFloat = 1 / 3
        var count = 0
        for row in stride(from: step / 2, to: first.size.height, by: step) {
            for column in stride(from: step / 2, to: first.size.width, by: step) {
                let point = CGPoint(x: column, y: row)
                if first.pixel(at: point) != second.pixel(at: point) { count += 1 }
            }
        }
        return CGFloat(count) * step * step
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

    /// Iʿrāb's note follows its label in faint ink, whether the axis applies or not.
    @Test func theNoteFollowsItsLabelInFaintInk() throws {
        for (applies, note) in [(true, "of the muḍāriʿ"), (false, "needs the muḍāriʿ")] {
            func drawn(_ note: String?) throws -> RenderedView {
                let irab = ChartScopeAxis("Iʿrāb", note: note, hint: nil, applies: applies,
                                          chips: mood(applies: applies).chips)
                return try RenderedView(ChartScope(tense: tense, mood: irab, voice: voice(applies: true, hint: nil),
                                                   count: "2 of 9", countLabel: "charts in scope")
                    .frame(width: 360))
            }
            let faint = try drawn(note).area(of: Midad.inkFaint) - drawn(nil).area(of: Midad.inkFaint)
            // Each note is about 150 to 200 square points of it.
            #expect(faint > 70, "\(note): \(faint)")
        }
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
