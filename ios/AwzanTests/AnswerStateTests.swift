// The six answer states: which one an answer is in, and the look of each on an
// option and on a chip. The expected looks are bundle.css's option and chip states.

import SwiftUI
import Testing
@testable import Awzan

struct AnswerStateTests {
    // MARK: Which state

    @Test func beforeGradingAnAnswerIsPickedOrUntouched() {
        #expect(AnswerState.ungraded(isPicked: true) == .picked)
        #expect(AnswerState.ungraded(isPicked: false) == .untouched)
    }

    /// تَنْصُرُ is هِيَ and أَنْتَ. Picking only هِيَ makes هِيَ correct, أَنْتَ missed,
    /// a wrong pick wrong, and every other option rest.
    @Test func afterGradingRightnessAndPickingDecideTheState() {
        #expect(AnswerState.graded(isPicked: true, isRight: true) == .correct)
        #expect(AnswerState.graded(isPicked: false, isRight: true) == .missed)
        #expect(AnswerState.graded(isPicked: true, isRight: false) == .wrong)
        #expect(AnswerState.graded(isPicked: false, isRight: false) == .rest)
    }

    @Test func onlyTheFourAfterGradingAreGraded() {
        let graded = AnswerState.allCases.filter(\.isGraded)
        #expect(graded == [.correct, .missed, .wrong, .rest])
    }

    // MARK: The look shared by both surfaces

    @Test func eachStateHasItsBorder() {
        #expect(AnswerState.untouched.borderColor == Midad.lineStrong)
        #expect(AnswerState.picked.borderColor == Midad.selectLine)
        #expect(AnswerState.correct.borderColor == Midad.correct)
        #expect(AnswerState.missed.borderColor == Midad.correct)
        #expect(AnswerState.wrong.borderColor == Midad.wrong)
        #expect(AnswerState.rest.borderColor == Midad.line)
    }

    @Test func gradedRightOrWrongIsTwoPointsAndOnlyMissedIsDashed() {
        #expect(AnswerState.untouched.borderStyle == StrokeStyle(lineWidth: 1))
        #expect(AnswerState.picked.borderStyle == StrokeStyle(lineWidth: 1))
        #expect(AnswerState.correct.borderStyle == StrokeStyle(lineWidth: 2))
        #expect(AnswerState.missed.borderStyle == StrokeStyle(lineWidth: 2, dash: [6, 4]))
        #expect(AnswerState.wrong.borderStyle == StrokeStyle(lineWidth: 2))
        #expect(AnswerState.rest.borderStyle == StrokeStyle(lineWidth: 1))
    }

    @Test func aRightAnswerIsTickedAndAWrongPickCrossed() {
        #expect(AnswerState.untouched.mark == nil)
        #expect(AnswerState.picked.mark == nil)
        #expect(AnswerState.correct.mark == .tick)
        #expect(AnswerState.missed.mark == .tick)
        #expect(AnswerState.wrong.mark == .cross)
        #expect(AnswerState.rest.mark == nil)
    }

    @Test func onlyAMissedAnswerHasAWord() {
        #expect(AnswerState.missed.word == "missed")
        #expect(AnswerState.allCases.filter { $0.word != nil } == [.missed])
    }

    /// The word is drawn in the mark's colour, so a state with a word needs a mark.
    @Test func everyStateWithAWordHasAMark() {
        for state in AnswerState.allCases where state.word != nil {
            #expect(state.mark != nil, "\(state)")
        }
    }

    @Test func onlyAWrongPickStrikesItsEnglish() {
        #expect(AnswerState.allCases.filter(\.strikesEnglish) == [.wrong])
    }

    // MARK: The fill

    @Test func theGradedFillsAreTheSameOnBothSurfaces() {
        for surface in AnswerSurface.allCases {
            #expect(AnswerState.untouched.fill(on: surface) == Midad.raised)
            #expect(AnswerState.correct.fill(on: surface) == Midad.correctSoft)
            #expect(AnswerState.missed.fill(on: surface) == Midad.raised)
            #expect(AnswerState.wrong.fill(on: surface) == Midad.wrongSoft)
        }
    }

    /// A picked chip is filled like a chosen chip; a picked option only tints.
    @Test func pickedFillsDifferBySurface() {
        #expect(AnswerState.picked.fill(on: .option) == Midad.selectSoft)
        #expect(AnswerState.picked.fill(on: .chip) == Midad.select)
    }

    @Test func aChipAtRestLosesItsFillAndAnOptionKeepsIt() {
        #expect(AnswerState.rest.fill(on: .option) == Midad.raised)
        #expect(AnswerState.rest.fill(on: .chip) == Color.clear)
    }

    // MARK: The text

    @Test func anOptionsEnglishIsAlwaysMuted() {
        for state in AnswerState.allCases {
            #expect(state.englishInk(on: .option) == Midad.inkMuted, "\(state)")
        }
    }

    @Test func anOptionsArabicDimsOnlyAtRest() {
        for state in AnswerState.allCases where state != .rest {
            #expect(state.arabicInk(on: .option) == Midad.ink, "\(state)")
        }
        #expect(AnswerState.rest.arabicInk(on: .option) == Midad.inkMuted)
    }

    @Test func aChipsTextFollowsItsFill() {
        let english = AnswerState.allCases.map { $0.englishInk(on: .chip) }
        #expect(english == [Midad.ink, Midad.onSelect, Midad.ink, Midad.ink, Midad.ink, Midad.inkFaint])
        let arabic = AnswerState.allCases.map { $0.arabicInk(on: .chip) }
        #expect(arabic == [Midad.inkMuted, Midad.onSelect, Midad.inkMuted, Midad.inkMuted, Midad.inkMuted, Midad.inkFaint])
    }

    // MARK: The shadow

    @Test func anOptionLiftsUntilGradedAndAChipNeverDoes() {
        #expect(ShadowLayers(AnswerState.untouched.shadow(on: .option)) == ShadowLayers(.raised))
        #expect(ShadowLayers(AnswerState.picked.shadow(on: .option)) == ShadowLayers(.raised))
        for state in AnswerState.allCases where state.isGraded {
            #expect(state.shadow(on: .option) == nil, "\(state)")
        }
        for state in AnswerState.allCases {
            #expect(state.shadow(on: .chip) == nil, "\(state)")
        }
    }

    /// The order the states are listed in, which the chip-text test above reads.
    @Test func theStatesAreListedInTheSpecsOrder() {
        #expect(AnswerState.allCases == [.untouched, .picked, .correct, .missed, .wrong, .rest])
    }
}
