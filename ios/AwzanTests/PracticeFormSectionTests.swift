// The form chips: every form the engine conjugates, in form order, numeral and wazn, ticked from the draft, each toggling its own form.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct PracticeFormSectionTests {
    /// The list written out in the section is the conjugation service's own: I–VIII and X.
    @Test func theFormsOfferedAreTheOnesTheEngineConjugates() throws {
        let conjugation = try ConjugationService.load()
        #expect(PracticeFormSection.offeredForms == VerbForm.allCases.filter { conjugation.conjugates($0) })
        #expect(PracticeFormSection.offeredForms == [.i, .ii, .iii, .iv, .v, .vi, .vii, .viii, .x])
    }

    @Test func eachChipSaysItsNumeralAndWazn() {
        let chips = PracticeFormSection.chips(.firstOpen(length: .fixed(10))) { _ in }
        #expect(chips.map(\.label) == PracticeFormSection.offeredForms.map {
            ChipLabel(numeral: $0.term.english, arabic: $0.term.arabic)
        })
        #expect(chips[0].label == ChipLabel(numeral: "I", arabic: "مُجَرَّد"))
        #expect(chips[8].label == ChipLabel(numeral: "X", arabic: "اِسْتَفْعَلَ"))
    }

    @Test func onFirstOpenFormsOneTwoAndTenAreTicked() {
        let chips = PracticeFormSection.chips(.firstOpen(length: .fixed(10))) { _ in }
        #expect(chips.map(\.isSelected) == [true, true, false, false, false, false, false, false, true])
    }

    @Test func aChipIsTickedWhenItsFormIsInTheDraft() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.toggle(VerbForm.i)
        draft.toggle(VerbForm.vii)
        let chips = PracticeFormSection.chips(draft) { _ in }
        #expect(chips.map(\.isSelected) == [false, true, false, false, false, false, true, false, true])
    }

    @Test func eachChipTogglesItsOwnForm() {
        let toggled = TapRecorder<VerbForm>()
        let chips = PracticeFormSection.chips(.firstOpen(length: .fixed(10)), toggle: toggled.record)
        for chip in chips { chip.action() }
        #expect(toggled.values == [.i, .ii, .iii, .iv, .v, .vi, .vii, .viii, .x])
    }
}
