// Which row Practice names as empty: none on first open, the first in card order, a row only while it applies, and its words above Start.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@Suite("Practice's empty rows")
struct PracticeEmptyRowTests {
    private let playable: [VerbType] = [.salim]

    @Test func firstOpenHasNoEmptyRow() {
        #expect(PracticeEmptyRow.first(in: .firstOpen(length: .fixed(10)), playableTypes: playable) == nil)
    }

    /// No form and no tense: the form comes first, on the earlier card.
    @Test func theFirstInCardOrderIsNamed() {
        var draft = PlanDraft.firstOpen(ticking: [])
        for form in PracticeFormSection.offeredForms where draft.forms.contains(form) { draft.toggle(form) }
        #expect(PracticeEmptyRow.first(in: draft, playableTypes: playable) == .form)
    }

    /// The voice row is empty only while a tense with a voice is ticked.
    @Test func aRowIsEmptyOnlyWhileItApplies() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.toggle(Voice.malum)
        #expect(PracticeEmptyRow.first(in: draft, playableTypes: playable) == .voice)
        var amrAlone = PlanDraft.firstOpen(ticking: [.amr])
        amrAlone.toggle(Voice.malum)
        #expect(PracticeEmptyRow.first(in: amrAlone, playableTypes: playable) == nil)
    }

    /// Derived nouns have no chart rows, only their own.
    @Test func derivedNounsHaveTheirOwnRow() {
        var draft = PlanDraft.firstOpen(ticking: [])
        draft.quizType = .derived
        #expect(PracticeEmptyRow.first(in: draft, playableTypes: playable) == nil)
        for type in DerivedNounType.allCases where draft.derivedNounTypes.contains(type) { draft.toggle(type) }
        #expect(PracticeEmptyRow.first(in: draft, playableTypes: playable) == .derivedNounType)
    }

    @Test func theLineAboveStart() {
        #expect(PracticeEmptyRow.allCases.map(PracticeWording.select) == [
            "Select a verb type", "Select a form", "Select a tense", "Select a voice", "Select an iʿrāb",
            "Select a derived noun",
        ])
    }
}
