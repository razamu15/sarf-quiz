// The verb-type chips: a chip for each group with a playable type, in the groups' order, picked from the draft, each toggling its own group; the rest named in one sentence.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct PracticeVerbTypeSectionTests {
    let rig: PracticeRig
    /// The types the app plays as it ships: mahmūz and lafīf held back.
    let shipped: [VerbType]

    init() throws {
        rig = try PracticeRig()
        shipped = rig.lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false),
                                             conjugation: rig.conjugation)
    }

    @Test func asShippedFiveGroupsHaveChipsAndTwoComeLater() {
        #expect(PracticeVerbTypeSection.offeredGroups(playableTypes: shipped)
            == [.salim, .mudaaf, .mithal, .ajwaf, .naqis])
        #expect(PracticeVerbTypeSection.heldBackGroups(playableTypes: shipped) == [.mahmuz, .lafif])
        #expect(PracticeVerbTypeSection.arriveLaterSentence(playableTypes: shipped)
            == "Hamzated and lafīf verbs arrive in a later version.")
    }

    /// Releasing mahmūz gives it a chip in its place in the groups' order, and the
    /// sentence names only lafīf.
    @Test func aReleasedGroupGetsItsChipInOrder() {
        let released = rig.lexicon.availableTypes(gate: ContentGate(mahmuz: true, lafif: false),
                                                  conjugation: rig.conjugation)
        #expect(PracticeVerbTypeSection.offeredGroups(playableTypes: released)
            == [.salim, .mahmuz, .mudaaf, .mithal, .ajwaf, .naqis])
        #expect(PracticeVerbTypeSection.heldBackGroups(playableTypes: released) == [.lafif])
        #expect(PracticeVerbTypeSection.arriveLaterSentence(playableTypes: released)
            == "Lafīf verbs arrive in a later version.")
    }

    /// With every type playable, every group has a chip and there is no sentence.
    @Test func everyGroupPlayableHasNoSentence() {
        #expect(PracticeVerbTypeSection.offeredGroups(playableTypes: VerbType.allCases) == VerbTypeGroup.allCases)
        #expect(PracticeVerbTypeSection.arriveLaterSentence(playableTypes: VerbType.allCases) == nil)
    }

    /// One playable type is enough for its group's chip.
    @Test func aGroupWithAnyPlayableTypeHasAChip() {
        #expect(PracticeVerbTypeSection.offeredGroups(playableTypes: [.ajwafYa]) == [.ajwaf])
        #expect(PracticeVerbTypeSection.heldBackGroups(playableTypes: [.ajwafYa])
            == [.salim, .mahmuz, .mudaaf, .mithal, .naqis, .lafif])
    }

    @Test func eachChipSaysItsGroupsNameAndArabic() {
        let chips = PracticeVerbTypeSection.chips(.firstOpen(length: .fixed(10)), playableTypes: shipped) { _ in }
        #expect(chips.map(\.label) == [
            ChipLabel(english: "Sound", arabic: "سَالِم"),
            ChipLabel(english: "Doubled", arabic: "مُضَاعَف"),
            ChipLabel(english: "Assimilated", arabic: "مِثَال"),
            ChipLabel(english: "Hollow", arabic: "أَجْوَف"),
            ChipLabel(english: "Defective", arabic: "نَاقِص"),
        ])
    }

    /// On first open only Sound is picked; picking Hollow puts both its types in,
    /// and its chip shows picked.
    @Test func aChipIsPickedWhenItsGroupIsInTheDraft() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        #expect(PracticeVerbTypeSection.chips(draft, playableTypes: shipped) { _ in }.map(\.isSelected)
            == [true, false, false, false, false])
        draft.toggle(.ajwaf, playableTypes: shipped)
        draft.toggle(.salim, playableTypes: shipped)
        #expect(PracticeVerbTypeSection.chips(draft, playableTypes: shipped) { _ in }.map(\.isSelected)
            == [false, false, false, true, false])
    }

    @Test func eachChipTogglesItsOwnGroup() {
        let toggled = TapRecorder<VerbTypeGroup>()
        let chips = PracticeVerbTypeSection.chips(.firstOpen(length: .fixed(10)), playableTypes: shipped,
                                                  toggle: toggled.record)
        for chip in chips { chip.action() }
        #expect(toggled.values == [.salim, .mudaaf, .mithal, .ajwaf, .naqis])
    }
}
