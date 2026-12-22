// The chip's two roles: choosing keeps the look Tables' chips have always had; answering takes
// the six answer states on the chip surface, with a tick box on a many row.

import SwiftUI
import Testing
@testable import Awzan

struct ChipRoleTests {
    // MARK: Choosing — Tables' form chips, as they were

    @Test func aSelectedChipIsFilledWithSelect() {
        let role = ChipRole.choosing(isSelected: true, isEnabled: true)
        #expect(role.fill == Midad.select)
        #expect(role.englishInk == Midad.onSelect)
        #expect(role.arabicInk == Midad.onSelect)
        #expect(role.borderColor == Midad.selectLine)
        #expect(role.borderStyle == StrokeStyle(lineWidth: 1))
    }

    @Test func anUnselectedChipIsRaisedWithMutedArabic() {
        let role = ChipRole.choosing(isSelected: false, isEnabled: true)
        #expect(role.fill == Midad.raised)
        #expect(role.englishInk == Midad.ink)
        #expect(role.arabicInk == Midad.inkMuted)
        #expect(role.borderColor == Midad.lineStrong)
        #expect(role.borderStyle == StrokeStyle(lineWidth: 1))
    }

    /// Form IX, which كَتَبَ lacks: faint and dashed, and it takes no taps.
    @Test func aChipTheSetLacksIsFaintAndDashed() {
        let role = ChipRole.choosing(isSelected: false, isEnabled: false)
        #expect(role.fill == Midad.raised)
        #expect(role.englishInk == Midad.inkFaint)
        #expect(role.arabicInk == Midad.inkFaint)
        #expect(role.borderColor == Midad.lineStrong)
        #expect(role.borderStyle == StrokeStyle(lineWidth: 1, dash: [4, 3]))
        #expect(!role.isEnabled)
    }

    /// Practice's iʿrāb group keeps its choice while greyed out: the chosen chip is
    /// faint and unfilled like the others, but its dashed border stays `selectLine`, as
    /// bundle.css's `.sq-chip:disabled` leaves the chosen chip's border colour.
    @Test func aChosenChipThatIsDisabledKeepsOnlyItsBorder() {
        let role = ChipRole.choosing(isSelected: true, isEnabled: false)
        #expect(role.fill == Midad.raised)
        #expect(role.englishInk == Midad.inkFaint)
        #expect(role.arabicInk == Midad.inkFaint)
        #expect(role.borderColor == Midad.selectLine)
        #expect(role.borderStyle == StrokeStyle(lineWidth: 1, dash: [4, 3]))
    }

    @Test func aChoosingChipHasNoBoxMarkWordOrStrike() {
        for isSelected in [true, false] {
            for isEnabled in [true, false] {
                let role = ChipRole.choosing(isSelected: isSelected, isEnabled: isEnabled)
                #expect(!role.showsTickBox)
                #expect(!role.isTicked)
                #expect(role.mark == nil)
                #expect(role.verdictText == nil)
                #expect(!role.strikesEnglish)
                #expect(role.isButton)
                #expect(role.answerState == nil)
            }
        }
    }

    @Test func aChoosingChipSaysWhetherItIsSelected() {
        #expect(ChipRole.choosing(isSelected: true, isEnabled: true).accessibilityTraits == [.isButton, .isSelected])
        #expect(ChipRole.choosing(isSelected: false, isEnabled: true).accessibilityTraits == .isButton)
    }

    // MARK: Answering — a row of the parse card

    /// Every look comes from AnswerState on the chip surface, so a chip and an option
    /// can never disagree about what a state means.
    @Test func anAnswerChipTakesEachStatesChipLook() {
        for picking in AnswerPicking.allCases {
            for state in AnswerState.allCases {
                let role = ChipRole.answering(state, picking: picking)
                #expect(role.fill == state.fill(on: .chip), "\(state)")
                #expect(role.englishInk == state.englishInk(on: .chip), "\(state)")
                #expect(role.arabicInk == state.arabicInk(on: .chip), "\(state)")
                #expect(role.borderColor == state.borderColor, "\(state)")
                #expect(role.borderStyle == state.borderStyle, "\(state)")
                #expect(role.mark == state.mark, "\(state)")
                #expect(role.verdictText == state.verdictText(followsLabel: false), "\(state)")
                #expect(role.strikesEnglish == state.strikesEnglish, "\(state)")
                #expect(role.answerState == state)
            }
        }
    }

    /// The word sits on the chip's corner beside the ✓, so it needs no dot before it.
    @Test func onlyAMissedChipHasAWordOnItsCorner() {
        #expect(ChipRole.answering(.missed, picking: .many).verdictText == "missed")
        #expect(ChipRole.answering(.correct, picking: .many).verdictText == nil)
    }

    /// The box stays once graded, so a chip keeps its width on Check.
    @Test func everyChipOfAManyRowShowsATickBox() {
        for state in AnswerState.allCases {
            #expect(ChipRole.answering(state, picking: .many).showsTickBox, "\(state)")
            #expect(!ChipRole.answering(state, picking: .one).showsTickBox, "\(state)")
        }
    }

    /// A graded box still says what was picked: a missed answer's is empty.
    @Test func whatWasPickedStaysTicked() {
        let ticked = AnswerState.allCases.filter { ChipRole.answering($0, picking: .many).isTicked }
        #expect(ticked == [.picked, .correct, .wrong])
    }

    /// A graded chip is drawn without a button, so it keeps its colours: a disabled
    /// button would be dimmed.
    @Test func aGradedAnswerIsNotAButton() {
        let buttons = AnswerState.allCases.filter { ChipRole.answering($0, picking: .many).isButton }
        #expect(buttons == [.untouched, .picked])
        #expect(AnswerState.allCases.allSatisfy { ChipRole.answering($0, picking: .one).isEnabled })
    }

    @Test func anAnswerChipIsWhatItsPickingSays() {
        #expect(ChipRole.answering(.picked, picking: .many).accessibilityTraits == [.isToggle, .isSelected])
        #expect(ChipRole.answering(.untouched, picking: .one).accessibilityTraits == .isButton)
        #expect(ChipRole.answering(.correct, picking: .many).accessibilityTraits == [])
    }
}
