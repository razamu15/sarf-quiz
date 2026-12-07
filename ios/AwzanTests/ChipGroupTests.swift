// What a chip group draws: its label in ink, its sentence in muted ink under it, then its chips 12pt under that, then its line 12pt under them, or no line; and a stack of groups 20pt apart.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ChipGroupTests {
    private func group(label: String = "Verb type", sentence: String = "Select verb types.",
                       chip: String = "Sound", hint: String? = "Tick a tense first.") throws -> RenderedView {
        try RenderedView(
            ChipGroup(label, sentence: sentence, hint: hint) {
                Chip(ChipLabel(english: chip, arabic: "سَالِم"), isSelected: true) {}
                Chip(ChipLabel(english: "Hollow", arabic: "أَجْوَف"), isSelected: false) {}
            }
            .frame(width: 320))
    }

    /// The label, the sentence, the chips and the line, top to bottom, on one left edge.
    @Test func itReadsLabelSentenceChipsLine() throws {
        let drawn = try group()
        let label = try #require(drawn.difference(from: group(label: "Xerb type")).bounds)
        let sentence = try #require(drawn.difference(from: group(sentence: "Xelect verb types.")).bounds)
        let chips = try #require(drawn.difference(from: group(chip: "Xound")).bounds)
        let line = try #require(drawn.difference(from: group(hint: "Xick a tense first.")).bounds)
        #expect(label.maxY < sentence.minY && sentence.maxY < chips.minY && chips.maxY < line.minY,
                "\(label) \(sentence) \(chips) \(line)")
        #expect(abs(label.minX - line.minX) < 1 && abs(label.minX - sentence.minX) < 1,
                "\(label) \(sentence) \(line)")
    }

    /// The label is a heading in ink, taller than the muted sentence under it.
    @Test func theLabelIsInkAndTheSentenceIsMuted() throws {
        let labelOnly = try RenderedView(ChipGroup("Verb type", sentence: "", hint: nil) { EmptyView() }
            .frame(width: 320))
        let label = try #require(labelOnly.bounds(of: Midad.ink, tolerance: 2))
        #expect(labelOnly.area(of: Midad.inkMuted, tolerance: 2) < 1)
        let withSentence = try RenderedView(ChipGroup("", sentence: "Select verb types.", hint: nil) { EmptyView() }
            .frame(width: 320))
        let sentence = try #require(withSentence.bounds(of: Midad.inkMuted, tolerance: 2))
        #expect(withSentence.area(of: Midad.ink, tolerance: 2) < 1)
        #expect(label.height > sentence.height - 1, "\(label) \(sentence)")
    }

    /// No line draws nothing in its place: the group is the line's 16pt and its 12pt
    /// gap shorter.
    @Test func withNoLineThereIsNone() throws {
        let withLine = try group()
        let withoutLine = try group(hint: nil)
        #expect(abs(withLine.size.height - withoutLine.size.height - (12 + 16)) < 0.5,
                "\(withLine.size) \(withoutLine.size)")
    }

    /// Groups in a stack are 20pt apart.
    @Test func groupsInAStackAreTwentyPointsApart() throws {
        let one = try group(hint: nil)
        let two = try RenderedView(
            ChipGroupStack {
                ChipGroup("Verb type", sentence: "Select verb types.", hint: nil) {
                    Chip(ChipLabel(english: "Sound", arabic: "سَالِم"), isSelected: true) {}
                    Chip(ChipLabel(english: "Hollow", arabic: "أَجْوَف"), isSelected: false) {}
                }
                ChipGroup("Verb type", sentence: "Select verb types.", hint: nil) {
                    Chip(ChipLabel(english: "Sound", arabic: "سَالِم"), isSelected: true) {}
                    Chip(ChipLabel(english: "Hollow", arabic: "أَجْوَف"), isSelected: false) {}
                }
            }
            .frame(width: 320))
        #expect(abs(two.size.height - (2 * one.size.height + 20)) < 0.5, "\(one.size) \(two.size)")
    }
}
