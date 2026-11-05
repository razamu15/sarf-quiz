// The past and present ending classes of each slot, and the slots that mark the mood on the last radical.
// Typed by hand from vocabulary.js, then checked against the sālim endings.

import Testing
@testable import SarfCore

@Suite("Ending classes")
struct EndingClassTests {
    /// مَدَّ مَدَّا مَدُّوا مَدَّتْ مَدَّتَا are sākin; مَدَدْنَ and every 2nd and
    /// 1st person (مَدَدْتَ … مَدَدْنَا) are mutaḥarrik.
    @Test func thePastClassOfEverySlot() {
        let expected: [PronounSlot: MadiEndingClass] = [
            .p3ms: .sakin,      .p3md: .sakin,      .p3mp: .sakin,
            .p3fs: .sakin,      .p3fd: .sakin,      .p3fp: .mutaharrik,
            .p2ms: .mutaharrik, .p2md: .mutaharrik, .p2mp: .mutaharrik,
            .p2fs: .mutaharrik, .p2fd: .mutaharrik, .p2fp: .mutaharrik,
            .p1s:  .mutaharrik, .p1p:  .mutaharrik,
        ]
        #expect(PronounSlot.allCases.count == expected.count)
        for slot in PronounSlot.allCases {
            #expect(slot.madiEndingClass == expected[slot], "\(slot)")
        }
    }

    /// Only nūn al-niswa is mabnī: يَمْدُدْنَ and تَمْدُدْنَ.
    @Test func thePresentClassOfEverySlot() {
        let expected: [PronounSlot: MudariEndingClass] = [
            .p3ms: .murab, .p3md: .murab, .p3mp: .murab,
            .p3fs: .murab, .p3fd: .murab, .p3fp: .mabni,
            .p2ms: .murab, .p2md: .murab, .p2mp: .murab,
            .p2fs: .murab, .p2fd: .murab, .p2fp: .mabni,
            .p1s:  .murab, .p1p:  .murab,
        ]
        #expect(PronounSlot.allCases.count == expected.count)
        for slot in PronounSlot.allCases {
            #expect(slot.mudariEndingClass == expected[slot], "\(slot)")
        }
    }

    /// يَفْعَلُ تَفْعَلُ (هِيَ) تَفْعَلُ (أَنْتَ) أَفْعَلُ نَفْعَلُ.
    @Test func theFiveSlotsThatMarkTheMoodOnTheLastRadical() {
        let expected: Set<PronounSlot> = [.p3ms, .p3fs, .p2ms, .p1s, .p1p]
        for slot in PronounSlot.allCases {
            #expect(slot.marksMoodOnLastRadical == expected.contains(slot), "\(slot)")
        }
    }

    /// Of the command's six slots, only أَنْتَ has no suffix: اُكْتُبْ.
    @Test func theCommandMarksItsMoodOnTheLastRadicalOnlyInTheSecondMasculineSingular() {
        let marking = Tense.amr.slots.filter(\.marksMoodOnLastRadical)
        #expect(marking == [.p2ms])
    }

    // MARK: Against the sālim endings

    /// A mutaḥarrik pronoun is what puts the sukūn on the last radical: كَتَبْتُ.
    @Test func aPastSlotIsMutaharrikExactlyWhereItsEndingPutsASukunOnTheLastRadical() {
        for slot in PronounSlot.allCases {
            let sukun = SalimGrammar.ending(.madi, slot).mark == .sukun
            #expect((slot.madiEndingClass == .mutaharrik) == sukun, "\(slot)")
        }
    }

    /// A mabnī word is one whose ending is the same in all three moods.
    @Test func aPresentSlotIsMabniExactlyWhereItsEndingIsTheSameInEveryMood() {
        for slot in PronounSlot.allCases {
            let raf = SalimGrammar.ending(.mudariRaf, slot)
            let unchanged = raf == SalimGrammar.ending(.mudariNasb, slot) && raf == SalimGrammar.ending(.mudariJazm, slot)
            #expect((slot.mudariEndingClass == .mabni) == unchanged, "\(slot)")
        }
    }

    /// No suffix in any mood, and a different mark on the last radical in each.
    @Test func theMoodIsOnTheLastRadicalExactlyWhereNoMoodHasASuffix() {
        for slot in PronounSlot.allCases {
            let endings = [EndingSet.mudariRaf, .mudariNasb, .mudariJazm].map { SalimGrammar.ending($0, slot) }
            let onLastRadical = endings.allSatisfy { $0.suffix.isEmpty } && Set(endings.map(\.mark)).count == 3
            #expect(slot.marksMoodOnLastRadical == onLastRadical, "\(slot)")
        }
    }
}
