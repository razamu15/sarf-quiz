// What a chip group draws: its label, then its chips 12pt under it, then its line 12pt under them, or no line; and a stack of groups 20pt apart.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ChipGroupTests {
    private func group(label: String = "Verb type", chip: String = "Sound",
                       hint: String? = "Hamzated verbs arrive later.") throws -> RenderedView {
        try RenderedView(
            ChipGroup(label, hint: hint) {
                Chip(ChipLabel(english: chip, arabic: "سَالِم"), isSelected: true) {}
                Chip(ChipLabel(english: "Hollow", arabic: "أَجْوَف"), isSelected: false) {}
            }
            .frame(width: 320))
    }

    /// The label, the chips and the line, top to bottom, on one left edge.
    @Test func itReadsLabelChipsLine() throws {
        let drawn = try group()
        let label = try #require(drawn.difference(from: group(label: "Xerb type")).bounds)
        let chips = try #require(drawn.difference(from: group(chip: "Xound")).bounds)
        let line = try #require(drawn.difference(from: group(hint: "Xamzated verbs arrive later.")).bounds)
        #expect(label.maxY < chips.minY && chips.maxY < line.minY, "\(label) \(chips) \(line)")
        #expect(abs(label.minX - line.minX) < 1, "\(label) \(line)")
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
                ChipGroup("Verb type", hint: nil) {
                    Chip(ChipLabel(english: "Sound", arabic: "سَالِم"), isSelected: true) {}
                    Chip(ChipLabel(english: "Hollow", arabic: "أَجْوَف"), isSelected: false) {}
                }
                ChipGroup("Verb type", hint: nil) {
                    Chip(ChipLabel(english: "Sound", arabic: "سَالِم"), isSelected: true) {}
                    Chip(ChipLabel(english: "Hollow", arabic: "أَجْوَف"), isSelected: false) {}
                }
            }
            .frame(width: 320))
        #expect(abs(two.size.height - (2 * one.size.height + 20)) < 0.5, "\(one.size) \(two.size)")
    }
}
