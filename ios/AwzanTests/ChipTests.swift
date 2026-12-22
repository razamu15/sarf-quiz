// What a chip draws: 40pt high in every role, a tick box on a many row, the same size before
// Check and after it, its verdict on its corner in the mark's colour, a wrong pick's strike,
// and a chip the set lacks dimmed.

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

    /// Check moves no chip: every state is the untouched chip's size, at the shipped text size
    /// and at the largest.
    @Test(arguments: AnswerPicking.allCases, [DynamicTypeSize.large, .accessibility5])
    func aChipKeepsItsSizeInEveryState(picking: AnswerPicking, textSize: DynamicTypeSize) throws {
        func size(_ state: AnswerState) throws -> CGSize {
            try RenderedView(Chip(she, answer: state, picking: picking) {}
                .environment(\.dynamicTypeSize, textSize)).size
        }
        let untouched = try size(.untouched)
        for state in AnswerState.allCases {
            let drawn = try size(state)
            #expect(abs(drawn.width - untouched.width) < 0.01, "\(state)")
            #expect(abs(drawn.height - untouched.height) < 0.01, "\(state)")
        }
    }

    /// The verdict sits on the top left corner, half out of the chip, so it is read with room round it.
    @Test func aGradedChipDrawsItsVerdictOnItsCorner() throws {
        func corner(_ state: AnswerState, _ color: Color) throws -> CGFloat {
            let room = Chip(she, answer: state, picking: .one) {}.padding(16).background(Midad.ground)
            // The chip starts 16pt down, so this strip holds only what stands out of it.
            return try RenderedView(room.frame(height: 72, alignment: .top).frame(height: 14, alignment: .top).clipped())
                .area(of: color)
        }
        #expect(try corner(.correct, Midad.correct) > 10)
        #expect(try corner(.wrong, Midad.wrong) > 10)
        #expect(try corner(.missed, Midad.correctSoft) > corner(.correct, Midad.correctSoft) + 20)
        #expect(try corner(.rest, Midad.correct) == 0)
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
