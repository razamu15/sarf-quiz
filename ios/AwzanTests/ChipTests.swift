// What a chip draws: 40pt high in every role, a tick box on a many row before grading, its
// verdict after the label once graded and in the mark's colour, a wrong pick's strike, and a
// chip the set lacks dimmed.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ChipTests {
    private let she = ChipLabel(english: "she", arabic: "هِيَ")

    private func width(_ state: AnswerState, _ picking: AnswerPicking) throws -> CGFloat {
        try RenderedView(Chip(she, answer: state, picking: picking) {}).size.width
    }

    @Test func everyChipIsFortyPointsHigh() throws {
        let chips = [
            try RenderedView(Chip(ChipLabel(numeral: "II", arabic: "فَعَّلَ"), isSelected: false) {}),
            try RenderedView(Chip(she, answer: .picked, picking: .many) {}),
            try RenderedView(Chip(she, answer: .missed, picking: .many) {}),
        ]
        #expect(chips.map(\.size.height) == [40, 40, 40])
    }

    /// The box is 18pt, and 8pt sit between it and the label.
    @Test func aManyRowsChipIsWiderByItsTickBox() throws {
        // Drawn sizes are thirds of a point, so they are compared to within a hair.
        #expect(try abs(width(.untouched, .many) - width(.untouched, .one) - 26) < 0.01)
        #expect(try abs(width(.picked, .many) - width(.picked, .one) - 26) < 0.01)
    }

    @Test func aGradedChipDrawsNoTickBox() throws {
        for state in AnswerState.allCases where state.isGraded {
            #expect(try abs(width(state, .many) - width(state, .one)) < 0.01, "\(state)")
        }
    }

    /// A ✓ or ✕ after the label, and `· missed` before the ✓ of a missed answer.
    @Test func aGradedChipDrawsItsVerdictAfterItsLabel() throws {
        let plain = try width(.untouched, .one)
        #expect(try width(.correct, .one) > plain)
        #expect(try width(.wrong, .one) > plain)
        #expect(try width(.missed, .one) > width(.correct, .one))
        #expect(try abs(width(.rest, .one) - plain) < 0.01)
    }

    /// The strike is one long line of ink across the English; the letters alone
    /// have only short stretches.
    @Test func aWrongPicksEnglishIsStruckThrough() throws {
        let label = ChipLabel(english: "command", arabic: "أَمْر")
        let wrong = try RenderedView(Chip(label, answer: .wrong, picking: .one) {})
        let correct = try RenderedView(Chip(label, answer: .correct, picking: .one) {})
        #expect(wrong.longestRun(of: Midad.ink) > 30)
        #expect(correct.longestRun(of: Midad.ink) < 10)
    }

    /// A wrong form's numeral is struck too: `III` is three upright strokes until the
    /// strike joins them.
    @Test func aWrongPicksNumeralIsStruckThrough() throws {
        let label = ChipLabel(numeral: "III", arabic: "فَاعَلَ")
        let wrong = try RenderedView(Chip(label, answer: .wrong, picking: .one) {})
        let correct = try RenderedView(Chip(label, answer: .correct, picking: .one) {})
        #expect(wrong.longestRun(of: Midad.ink) > 6)
        #expect(correct.longestRun(of: Midad.ink) < 3)
    }

    /// A missed chip adds `· missed` and 8pt before its ✓, which a right one has too.
    @Test func aMissedChipPrintsADotBeforeItsWord() throws {
        let word = try RenderedView(Text("· missed".bidiIsolated).typeStyle(.caption)).size.width
        let added = try width(.missed, .one) - width(.correct, .one)
        // The `· ` alone is 7pt, so a tolerance of half a point tells them apart.
        #expect(abs(added - (word + Midad.space2)) < 0.5)
    }

    /// A missed chip's word is drawn in its mark's colour, not its label's: a chip
    /// whose label is Arabic alone, in `inkMuted`, draws nothing in `ink`.
    @Test func aMissedChipsWordIsInItsMarksColour() throws {
        let missed = try RenderedView(Chip(ChipLabel(arabic: "أَنْتَ"), answer: .missed, picking: .many) {})
        #expect(missed.contains(Midad.correct))
        #expect(!missed.contains(Midad.ink))
    }

    /// Form IX, which كَتَبَ lacks, is a disabled button, which dims it: on the page,
    /// its numeral is lighter than `inkFaint`.
    @Test func aChipTheSetLacksIsDimmed() throws {
        let formIX = try RenderedView(
            Chip(ChipLabel(numeral: "IX", arabic: "اِفْعَلَّ"), isSelected: false, isEnabled: false) {}
                .padding(Midad.space2)
                .background(Midad.ground)
        )
        #expect(!formIX.contains(Midad.inkFaint))
    }

    @Test func aGradedChipKeepsItsColoursUndimmed() throws {
        let correct = try RenderedView(Chip(she, answer: .correct, picking: .many) {})
        #expect(correct.contains(Midad.correctSoft))
        #expect(correct.contains(Midad.correct))
    }
}
