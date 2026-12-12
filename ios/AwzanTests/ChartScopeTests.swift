// What the chart scope draws: Tense, Iʿrāb, then Voice, always, as chip groups on one left edge, each with its sentence; a row that cannot apply has its chips disabled in place with their choice shown and its reason in the sentence's place.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ChartScopeTests {
    private static let sentence = "Select some."
    private static let reason = "Tick a tense first."

    /// Tense, with māḍī and muḍāriʿ both chosen.
    private static func tense(label: String = "Tense", chipNames: [String] = ["māḍī", "muḍāriʿ"]) -> ChartScopeAxis {
        ChartScopeAxis(label, sentence: sentence, reasonWhenOff: nil, applies: true, chips: [
            ChartScopeChip(ChipLabel(english: chipNames[0], arabic: "مَاضٍ"), isSelected: true) {},
            ChartScopeChip(ChipLabel(english: chipNames[1], arabic: "مُضَارِع"), isSelected: true) {},
        ])
    }

    /// Iʿrāb, with marfūʿ chosen.
    private static func mood(applies: Bool = true, reason: String = reason, label: String = "Iʿrāb",
                             firstChip: String = "marfūʿ") -> ChartScopeAxis {
        ChartScopeAxis(label, sentence: sentence, reasonWhenOff: reason, applies: applies, chips: [
            ChartScopeChip(ChipLabel(english: firstChip, arabic: "مَرْفُوع"), isSelected: true) {},
            ChartScopeChip(ChipLabel(english: "manṣūb", arabic: "مَنْصُوب"), isSelected: false) {},
        ])
    }

    /// Voice, with maʿrūf chosen unless told otherwise.
    private static func voice(applies: Bool = true, reason: String = reason, label: String = "Voice",
                              firstChip: String = "maʿrūf", maarufIsChosen: Bool = true,
                              sentence: String = sentence) -> ChartScopeAxis {
        ChartScopeAxis(label, sentence: sentence, reasonWhenOff: reason, applies: applies, chips: [
            ChartScopeChip(ChipLabel(english: firstChip, arabic: "مَعْرُوف"), isSelected: maarufIsChosen) {},
            ChartScopeChip(ChipLabel(english: "majhūl", arabic: "مَجْهُول"), isSelected: false) {},
        ])
    }

    private func scope(
        tense: ChartScopeAxis = ChartScopeTests.tense(),
        mood: ChartScopeAxis = ChartScopeTests.mood(),
        voice: ChartScopeAxis = ChartScopeTests.voice()
    ) throws -> RenderedView {
        try RenderedView(ChartScope(tense: tense, mood: mood, voice: voice).frame(width: 360))
    }

    /// A chosen chip is filled with `select`; once Voice cannot apply it is drawn
    /// dashed instead, and nothing moves.
    @Test func voiceThatCannotApplyDisablesItsChipsInPlace() throws {
        let applying = try scope()
        let off = try scope(voice: Self.voice(applies: false))
        // The maʿrūf chip is about 40pt by 110pt.
        #expect(applying.area(of: Midad.select) - off.area(of: Midad.select) > 1_500)
        #expect(abs(applying.size.height - off.size.height) < 0.01)
    }

    /// Iʿrāb is drawn the same way: off, its chips are disabled where they are and the page keeps its height.
    @Test func iʿrābThatCannotApplyDisablesItsChipsInPlace() throws {
        let applying = try scope()
        let off = try scope(mood: Self.mood(applies: false))
        #expect(applying.area(of: Midad.select) - off.area(of: Midad.select) > 1_000)
        #expect(abs(applying.size.height - off.size.height) < 0.01)
    }

    /// A chosen chip on an axis that cannot apply still shows its choice: its dashed
    /// border stays `select`, dimmed with the chip, so maʿrūf chosen differs from not.
    @Test func aChosenChipStillShowsItsChoiceWhileItsAxisIsOff() throws {
        let chosen = try scope(voice: Self.voice(applies: false, maarufIsChosen: true))
        let unchosen = try scope(voice: Self.voice(applies: false, maarufIsChosen: false))
        // The dimmed border is no token's colour, so it is found where the two differ.
        let border = try chosen.difference(from: unchosen).area
        #expect(border > 65, "\(border)")
    }

    /// Tense, then Iʿrāb, then Voice, each starting at the same left edge.
    @Test func iʿrābSitsBetweenTenseAndVoiceOnOneEdge() throws {
        let drawn = try scope()
        // An axis is found where it changes when its label's first letter and its first
        // chip are renamed.
        let tense = try #require(drawn.difference(from: scope(tense: Self.tense(label: "Xense",
                                                                                chipNames: ["past", "muḍāriʿ"]))).bounds)
        let irab = try #require(drawn.difference(from: scope(mood: Self.mood(label: "Xʿrāb", firstChip: "rafʿ"))).bounds)
        let voice = try #require(drawn.difference(from: scope(voice: Self.voice(label: "Xoice", firstChip: "active"))).bounds)
        #expect(tense.maxY < irab.minY && irab.maxY < voice.minY, "\(tense) \(irab) \(voice)")
        #expect(abs(tense.minX - irab.minX) < 1 && abs(irab.minX - voice.minX) < 1, "\(tense) \(irab) \(voice)")
        #expect(!drawn.contains(Midad.line, tolerance: 1))
    }

    /// The scope is exactly its three chip groups in their stack: nothing follows Voice.
    @Test func theScopeIsItsGroups() throws {
        let drawn = try scope()
        let groups = try RenderedView(
            ChipGroupStack {
                ChipGroup("Tense", sentence: Self.sentence, hint: nil) {
                    Chip(ChipLabel(english: "māḍī", arabic: "مَاضٍ"), isSelected: true) {}
                    Chip(ChipLabel(english: "muḍāriʿ", arabic: "مُضَارِع"), isSelected: true) {}
                }
                ChipGroup("Iʿrāb", sentence: Self.sentence, hint: nil) {
                    Chip(ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع"), isSelected: true) {}
                    Chip(ChipLabel(english: "manṣūb", arabic: "مَنْصُوب"), isSelected: false) {}
                }
                ChipGroup("Voice", sentence: Self.sentence, hint: nil) {
                    Chip(ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف"), isSelected: true) {}
                    Chip(ChipLabel(english: "majhūl", arabic: "مَجْهُول"), isSelected: false) {}
                }
            }
            .frame(width: 360)
        )
        #expect(try drawn.difference(from: groups).area == 0)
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

    /// Each axis draws its own sentence, under its label and above its chips.
    @Test func eachAxisDrawsItsSentence() throws {
        let drawn = try scope()
        let sentence = try #require(drawn.difference(from: scope(voice: Self.voice(sentence: "Xelect some."))).bounds)
        let label = try #require(drawn.difference(from: scope(voice: Self.voice(label: "Xoice"))).bounds)
        let chips = try #require(drawn.difference(from: scope(voice: Self.voice(firstChip: "active"))).bounds)
        #expect(label.maxY < sentence.minY && sentence.maxY < chips.minY, "\(label) \(sentence) \(chips)")
    }

    // MARK: The reason takes the sentence's place

    /// While an axis is off its reason is drawn where its sentence was, under the label and over the chips,
    /// and the sentence is not drawn.
    @Test func theReasonIsDrawnInTheSentencesPlace() throws {
        let off = try scope(voice: Self.voice(applies: false))
        let reasonChanged = try #require(off.difference(from: scope(voice: Self.voice(applies: false, reason: "Xick a tense first."))).bounds)
        let label = try #require(off.difference(from: scope(voice: Self.voice(applies: false, label: "Xoice"))).bounds)
        let chips = try #require(off.difference(from: scope(voice: Self.voice(applies: false, firstChip: "active"))).bounds)
        #expect(label.maxY < reasonChanged.minY && reasonChanged.maxY < chips.minY, "\(label) \(reasonChanged) \(chips)")
        // The sentence it was given draws nothing while the axis is off.
        #expect(try off.difference(from: scope(voice: Self.voice(applies: false, sentence: "Xelect some."))).area == 0)
        // And the reason draws nothing while it applies.
        #expect(try scope().difference(from: scope(voice: Self.voice(reason: "Xick a tense first."))).area == 0)
    }

    /// A reason longer than the sentence is given the room it needs the whole time, so turning the
    /// axis on and off moves nothing under it, even with the two wrapping to different line counts.
    @Test func theTallerOfTheTwoSetsTheHeight() throws {
        let longReason = String(repeating: "Tick a tense first. ", count: 8)
        let on = try scope(voice: Self.voice(applies: true, reason: longReason))
        let off = try scope(voice: Self.voice(applies: false, reason: longReason))
        #expect(abs(on.size.height - off.size.height) < 0.01, "\(on.size) \(off.size)")
        let shortOn = try scope(voice: Self.voice(applies: true))
        #expect(on.size.height > shortOn.size.height + 20, "the long reason's room is kept: \(shortOn.size) \(on.size)")
    }

    /// An axis that does not apply says why: with no reason it would show nothing.
    @Test func theAxisThatAppliesHasItsSentenceAndTheOneThatDoesNotHasItsReason() {
        let applying = Self.mood()
        #expect(applying.shownSentence == Self.sentence)
        #expect(applying.sentenceNotShown == Self.reason)
        let off = Self.mood(applies: false)
        #expect(off.shownSentence == Self.reason)
        #expect(off.sentenceNotShown == Self.sentence)
        #expect(Self.tense().shownSentence == Self.sentence)
        #expect(Self.tense().sentenceNotShown == nil)
    }
}
