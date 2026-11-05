// What the chart scope draws: chips disabled in place with their choice shown, Tense, Iʿrāb behind its rule, then Voice, every chip, the note, the hint, the count and its words.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ChartScopeTests {
    /// Tense, with māḍī and muḍāriʿ both chosen.
    private static func tense(label: String = "Tense", chipNames: [String] = ["māḍī", "muḍāriʿ"]) -> ChartScopeAxis {
        ChartScopeAxis(label, note: nil, hint: nil, applies: true, chips: [
            ChartScopeChip(ChipLabel(english: chipNames[0], arabic: "مَاضٍ"), isSelected: true) {},
            ChartScopeChip(ChipLabel(english: chipNames[1], arabic: "مُضَارِع"), isSelected: true) {},
        ])
    }

    /// Iʿrāb, with marfūʿ chosen, and the note the screen gives it while it applies or not.
    private static func mood(applies: Bool = true, label: String = "Iʿrāb", firstChip: String = "marfūʿ",
                             marfuIsChosen: Bool = true) -> ChartScopeAxis {
        ChartScopeAxis(label, note: applies ? "of the muḍāriʿ" : "needs the muḍāriʿ", hint: nil,
                       applies: applies, chips: [
                           ChartScopeChip(ChipLabel(english: firstChip), isSelected: marfuIsChosen) {},
                           ChartScopeChip(ChipLabel(english: "manṣūb"), isSelected: false) {},
                       ])
    }

    /// Voice, with maʿrūf chosen.
    private static func voice(applies: Bool = true, hint: String? = nil, label: String = "Voice",
                              firstChip: String = "maʿrūf") -> ChartScopeAxis {
        ChartScopeAxis(label, note: nil, hint: hint, applies: applies, chips: [
            ChartScopeChip(ChipLabel(english: firstChip), isSelected: true) {},
            ChartScopeChip(ChipLabel(english: "majhūl"), isSelected: false) {},
        ])
    }

    /// The amr's hint, cut to one line so a changed word keeps the scope's height.
    private static let amrHint = "The amr has neither voice nor iʿrāb."

    private func scope(
        tense: ChartScopeAxis = ChartScopeTests.tense(),
        mood: ChartScopeAxis = ChartScopeTests.mood(),
        voice: ChartScopeAxis = ChartScopeTests.voice(),
        count: String = "2 of 9",
        countLabel: String = "charts in scope"
    ) throws -> RenderedView {
        try RenderedView(ChartScope(tense: tense, mood: mood, voice: voice, count: count, countLabel: countLabel)
            .frame(width: 360))
    }

    /// A chosen chip is filled with `select`; once its axis cannot apply it is drawn
    /// dashed instead, and nothing moves.
    @Test func anAxisThatCannotApplyDisablesItsChipsInPlace() throws {
        let applying = try scope()
        let off = try scope(voice: Self.voice(applies: false))
        // The maʿrūf chip is about 40pt by 70pt.
        #expect(applying.area(of: Midad.select) - off.area(of: Midad.select) > 1_500)
        #expect(abs(applying.size.height - off.size.height) < 0.01)
        let moodOff = try scope(mood: Self.mood(applies: false))
        #expect(applying.area(of: Midad.select) - moodOff.area(of: Midad.select) > 1_500)
    }

    /// A chosen chip on an axis that cannot apply still shows its choice: its dashed
    /// border stays `select`, dimmed with the chip, so marfūʿ differs from manṣūb.
    @Test func aChosenChipStillShowsItsChoiceWhileItsAxisIsOff() throws {
        let chosen = try scope(mood: Self.mood(applies: false, marfuIsChosen: true))
        let unchosen = try scope(mood: Self.mood(applies: false, marfuIsChosen: false))
        // The dimmed border is no token's colour, so it is found where the two differ:
        // about 130 square points round marfūʿ.
        let border = try chosen.difference(from: unchosen).area
        #expect(border > 65, "\(border)")
    }

    /// The only rule in `line` is Iʿrāb's: Tense's label and chips are drawn above it,
    /// Iʿrāb's beside it.
    @Test func iʿrābSitsUnderTenseBehindItsRule() throws {
        let drawn = try scope()
        let rule = try #require(drawn.bounds(of: Midad.line, tolerance: 1))
        // 8pt in from the edge, 2pt wide.
        #expect(abs(rule.minX - 8) < 0.5 && abs(rule.width - 2) < 0.5, "\(rule)")
        // An axis is found where it changes when its label and first chip are renamed.
        let tense = try #require(drawn.difference(from: scope(tense: Self.tense(label: "Tenses",
                                                                                chipNames: ["past", "muḍāriʿ"]))).bounds)
        let irab = try #require(drawn.difference(from: scope(mood: Self.mood(label: "Iʿrābs", firstChip: "rafʿ"))).bounds)
        #expect(tense.maxY < rule.minY, "Tense above the rule: \(tense) \(rule)")
        #expect(irab.minY > rule.minY - 0.5 && irab.maxY < rule.maxY + 0.5, "Iʿrāb beside the rule: \(irab) \(rule)")
        #expect(irab.minX > rule.maxX, "\(irab) \(rule)")
    }

    /// Under Iʿrāb's rule come Voice, its hint, and last the count with its words after
    /// it on one line.
    @Test func voiceItsHintAndTheCountFollowIʿrāb() throws {
        let drawn = try scope(voice: Self.voice(applies: false, hint: Self.amrHint))
        let rule = try #require(drawn.bounds(of: Midad.line, tolerance: 1))
        let voice = try #require(drawn.difference(from: scope(
            voice: Self.voice(applies: false, hint: Self.amrHint, label: "Voices", firstChip: "active"))).bounds)
        let hint = try #require(drawn.difference(from: scope(
            voice: Self.voice(applies: false, hint: "The amr has neither voice nor mood."))).bounds)
        let count = try #require(drawn.difference(from: scope(
            voice: Self.voice(applies: false, hint: Self.amrHint), count: "3 of 9")).bounds)
        let words = try #require(drawn.difference(from: scope(
            voice: Self.voice(applies: false, hint: Self.amrHint), countLabel: "charts in reach")).bounds)
        #expect(rule.maxY < voice.minY, "Voice under the rule: \(rule) \(voice)")
        #expect(voice.maxY < hint.minY, "the hint under Voice's chips: \(voice) \(hint)")
        #expect(hint.maxY < count.minY, "the count after the hint: \(hint) \(count)")
        #expect(count.maxX < words.minX, "the words after the count: \(count) \(words)")
        #expect(words.minY < count.maxY && words.maxY > count.minY, "on one line: \(count) \(words)")
    }

    /// Each chip is drawn, in the order the axis lists them.
    @Test func everyChipIsDrawnInTheOrderGiven() throws {
        let drawn = try scope()
        let first = try #require(drawn.difference(from: scope(tense: Self.tense(chipNames: ["past", "muḍāriʿ"]))).bounds)
        let second = try #require(drawn.difference(from: scope(tense: Self.tense(chipNames: ["māḍī", "present"]))).bounds)
        #expect(first.minX < second.minX, "\(first) \(second)")
        // A rename moves only its own chip and what follows it.
        #expect(second.minX > 60, "\(second)")
    }

    /// Iʿrāb's note follows its label in faint ink, whether the axis applies or not.
    @Test func theNoteFollowsItsLabelInFaintInk() throws {
        for (applies, note) in [(true, "of the muḍāriʿ"), (false, "needs the muḍāriʿ")] {
            func drawn(_ note: String?, label: String = "Iʿrāb") throws -> RenderedView {
                let irab = ChartScopeAxis(label, note: note, hint: nil, applies: applies,
                                          chips: Self.mood(applies: applies).chips)
                return try scope(mood: irab)
            }
            let faint = try drawn(note).area(of: Midad.inkFaint) - drawn(nil).area(of: Midad.inkFaint)
            // Each note is about 150 to 200 square points of it.
            #expect(faint > 70, "\(note): \(faint)")
            let label = try #require(drawn(nil).difference(from: drawn(nil, label: "Irab")).bounds)
            let noted = try #require(drawn(note).difference(from: drawn(nil)).bounds)
            #expect(noted.minX > label.maxX, "\(note) after the label: \(label) \(noted)")
            #expect(noted.minY < label.maxY && noted.maxY > label.minY, "\(note) on the label's line: \(label) \(noted)")
        }
    }

    @Test func theHintIsALineUnderVoice() throws {
        let plain = try scope(voice: Self.voice(applies: false))
        let hinted = try scope(voice: Self.voice(applies: false, hint: Self.amrHint))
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
