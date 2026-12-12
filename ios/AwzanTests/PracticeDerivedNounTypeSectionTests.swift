// The derived noun chips from the draft: one per kind in case order, the glossary's English and Arabic, ticked as the draft has them, each tapping its own kind.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct PracticeDerivedNounTypeSectionTests {
    @Test func oneChipPerKindWithItsArabic() {
        let chips = PracticeDerivedNounTypeSection.chips(.firstOpen(length: .fixed(15))) { _ in }
        #expect(chips.map(\.label) == [
            ChipLabel(english: "ism fāʿil", arabic: "اسْم فَاعِل"),
            ChipLabel(english: "ism mafʿūl", arabic: "اسْم مَفْعُول"),
            ChipLabel(english: "maṣdar", arabic: "مَصْدَر"),
            ChipLabel(english: "ism ẓarf", arabic: "اسْم ظَرْف"),
            ChipLabel(english: "ism āla", arabic: "اسْم آلَة"),
        ])
    }

    /// Every kind is ticked on first open; each chip shows its own kind's choice.
    @Test func eachChipShowsItsOwnKindsChoice() {
        var draft = PlanDraft.firstOpen(length: .fixed(15))
        #expect(PracticeDerivedNounTypeSection.chips(draft) { _ in }.map(\.isSelected) == [true, true, true, true, true])
        draft.toggle(DerivedNounType.ismMaful)
        #expect(PracticeDerivedNounTypeSection.chips(draft) { _ in }.map(\.isSelected) == [true, false, true, true, true])
    }

    @Test func eachChipTapsItsOwnKind() {
        let kinds = TapRecorder<DerivedNounType>()
        PracticeDerivedNounTypeSection.chips(.firstOpen(length: .fixed(15)), toggle: kinds.record).forEach { $0.action() }
        #expect(kinds.values == [.ismFail, .ismMaful, .masdar, .ismZarf, .ismAla])
    }
}
