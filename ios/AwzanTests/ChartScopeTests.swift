// What the chart scope draws: Tense, Iʿrāb only when handed one, then Voice, as chip groups on one left edge, each with its sentence; Voice's chips disabled in place with their choice shown; every chip in order; each hint under its own chips.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ChartScopeTests {
    /// Tense, with māḍī and muḍāriʿ both chosen.
    private static func tense(label: String = "Tense", chipNames: [String] = ["māḍī", "muḍāriʿ"],
                              hint: String? = nil) -> ChartScopeAxis {
        ChartScopeAxis(label, sentence: "Select some.", hint: hint, applies: true, chips: [
            ChartScopeChip(ChipLabel(english: chipNames[0], arabic: "مَاضٍ"), isSelected: true) {},
            ChartScopeChip(ChipLabel(english: chipNames[1], arabic: "مُضَارِع"), isSelected: true) {},
        ])
    }

    /// Iʿrāb, with marfūʿ chosen.
    private static func mood(label: String = "Iʿrāb", firstChip: String = "marfūʿ") -> ChartScopeAxis {
        ChartScopeAxis(label, sentence: "Select some.", hint: nil, applies: true, chips: [
            ChartScopeChip(ChipLabel(english: firstChip, arabic: "مَرْفُوع"), isSelected: true) {},
            ChartScopeChip(ChipLabel(english: "manṣūb", arabic: "مَنْصُوب"), isSelected: false) {},
        ])
    }

    /// Voice, with maʿrūf chosen unless told otherwise.
    private static func voice(applies: Bool = true, hint: String? = nil, label: String = "Voice",
                              firstChip: String = "maʿrūf", maarufIsChosen: Bool = true) -> ChartScopeAxis {
        ChartScopeAxis(label, sentence: "Select some.", hint: hint, applies: applies, chips: [
            ChartScopeChip(ChipLabel(english: firstChip, arabic: "مَعْرُوف"), isSelected: maarufIsChosen) {},
            ChartScopeChip(ChipLabel(english: "majhūl", arabic: "مَجْهُول"), isSelected: false) {},
        ])
    }

    /// Voice's hint, cut to one line so a changed word keeps the scope's height.
    private static let voiceHint = "Tick māḍī or muḍāriʿ to choose a voice."

    private func scope(
        tense: ChartScopeAxis = ChartScopeTests.tense(),
        mood: ChartScopeAxis? = ChartScopeTests.mood(),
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

    /// With no Iʿrāb handed over there is no row: the scope is the Tense and Voice
    /// groups in their stack.
    @Test func withNoIʿrābThereIsNoRow() throws {
        let drawn = try scope(mood: nil)
        let groups = try RenderedView(
            ChipGroupStack {
                ChipGroup("Tense", sentence: "Select some.", hint: nil) {
                    Chip(ChipLabel(english: "māḍī", arabic: "مَاضٍ"), isSelected: true) {}
                    Chip(ChipLabel(english: "muḍāriʿ", arabic: "مُضَارِع"), isSelected: true) {}
                }
                ChipGroup("Voice", sentence: "Select some.", hint: nil) {
                    Chip(ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف"), isSelected: true) {}
                    Chip(ChipLabel(english: "majhūl", arabic: "مَجْهُول"), isSelected: false) {}
                }
            }
            .frame(width: 360)
        )
        #expect(try drawn.difference(from: groups).area == 0)
        #expect(try scope().size.height > drawn.size.height + 40)
    }

    /// Tense's hint is a line under Tense's chips, above Voice.
    @Test func tensesHintIsUnderItsChips() throws {
        let drawn = try scope(tense: Self.tense(hint: "Tick muḍāriʿ to choose iʿrāb."), mood: nil)
        let plain = try scope(mood: nil)
        #expect(drawn.size.height - plain.size.height > 15, "\(plain.size) \(drawn.size)")
        let hint = try #require(drawn.difference(from: scope(tense: Self.tense(hint: "Tick muḍāriʿ to pick iʿrāb."),
                                                             mood: nil)).bounds)
        let chips = try #require(drawn.difference(from: scope(tense: Self.tense(chipNames: ["past", "muḍāriʿ"],
                                                                                hint: "Tick muḍāriʿ to choose iʿrāb."),
                                                              mood: nil)).bounds)
        let voice = try #require(drawn.difference(from: scope(tense: Self.tense(hint: "Tick muḍāriʿ to choose iʿrāb."),
                                                              mood: nil, voice: Self.voice(label: "Voices"))).bounds)
        #expect(chips.maxY < hint.minY && hint.maxY < voice.minY, "\(chips) \(hint) \(voice)")
    }

    /// Under Iʿrāb come Voice, then its hint.
    @Test func voiceAndItsHintFollowIʿrāb() throws {
        let drawn = try scope(voice: Self.voice(applies: false, hint: Self.voiceHint))
        let irab = try #require(drawn.difference(from: scope(mood: Self.mood(label: "Xʿrāb", firstChip: "rafʿ"),
                                                             voice: Self.voice(applies: false, hint: Self.voiceHint))).bounds)
        let voice = try #require(drawn.difference(from: scope(
            voice: Self.voice(applies: false, hint: Self.voiceHint, label: "Voices", firstChip: "active"))).bounds)
        let hint = try #require(drawn.difference(from: scope(
            voice: Self.voice(applies: false, hint: "Tick māḍī or muḍāriʿ to pick a voice."))).bounds)
        #expect(irab.maxY < voice.minY, "Voice under Iʿrāb: \(irab) \(voice)")
        #expect(voice.maxY < hint.minY, "the hint under Voice's chips: \(voice) \(hint)")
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

    @Test func theHintIsALineUnderVoice() throws {
        let plain = try scope(voice: Self.voice(applies: false))
        let hinted = try scope(voice: Self.voice(applies: false, hint: Self.voiceHint))
        #expect(hinted.size.height - plain.size.height > 15)
    }

    /// The scope is exactly its three chip groups in their stack: nothing follows Voice.
    @Test func theScopeIsItsGroups() throws {
        let drawn = try scope()
        let groups = try RenderedView(
            ChipGroupStack {
                ChipGroup("Tense", sentence: "Select some.", hint: nil) {
                    Chip(ChipLabel(english: "māḍī", arabic: "مَاضٍ"), isSelected: true) {}
                    Chip(ChipLabel(english: "muḍāriʿ", arabic: "مُضَارِع"), isSelected: true) {}
                }
                ChipGroup("Iʿrāb", sentence: "Select some.", hint: nil) {
                    Chip(ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع"), isSelected: true) {}
                    Chip(ChipLabel(english: "manṣūb", arabic: "مَنْصُوب"), isSelected: false) {}
                }
                ChipGroup("Voice", sentence: "Select some.", hint: nil) {
                    Chip(ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف"), isSelected: true) {}
                    Chip(ChipLabel(english: "majhūl", arabic: "مَجْهُول"), isSelected: false) {}
                }
            }
            .frame(width: 360)
        )
        #expect(try drawn.difference(from: groups).area == 0)
    }

    /// Each axis draws its own sentence, under its label and above its chips.
    @Test func eachAxisDrawsItsSentence() throws {
        func withSentence(_ sentence: String) -> ChartScopeAxis {
            ChartScopeAxis("Voice", sentence: sentence, hint: nil, applies: true, chips: [
                ChartScopeChip(ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف"), isSelected: true) {},
                ChartScopeChip(ChipLabel(english: "majhūl", arabic: "مَجْهُول"), isSelected: false) {},
            ])
        }
        let drawn = try scope(voice: withSentence("Select some."))
        let sentence = try #require(drawn.difference(from: scope(voice: withSentence("Xelect some."))).bounds)
        let label = try #require(drawn.difference(from: scope(voice: Self.voice(label: "Xoice"))).bounds)
        let chips = try #require(drawn.difference(from: scope(voice: Self.voice(firstChip: "active"))).bounds)
        #expect(label.maxY < sentence.minY && sentence.maxY < chips.minY, "\(label) \(sentence) \(chips)")
    }
}
