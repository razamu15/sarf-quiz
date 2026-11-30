// Each slot's person, number and gender, typed out for all fourteen, and the stored names of the three chip sets.
// Typed by hand from a sarf chart: the first person's gender is common, and نَحْنُ is two or more.

import Testing
@testable import SarfCore

@Suite("A slot's person, number and gender")
struct PronounSlotPersonNumberGenderTests {
    /// The fourteen slots as a chart reads them: هُوَ is third, singular, masculine.
    @Test func everySlotsPersonNumberAndGender() {
        let expected: [PronounSlot: (GrammaticalPerson, PronounNumber, PronounGender)] = [
            .p3ms: (.third, .singular, .masculine),  .p3md: (.third, .dual, .masculine),
            .p3mp: (.third, .plural, .masculine),
            .p3fs: (.third, .singular, .feminine),   .p3fd: (.third, .dual, .feminine),
            .p3fp: (.third, .plural, .feminine),
            .p2ms: (.second, .singular, .masculine), .p2md: (.second, .dual, .masculine),
            .p2mp: (.second, .plural, .masculine),
            .p2fs: (.second, .singular, .feminine),  .p2fd: (.second, .dual, .feminine),
            .p2fp: (.second, .plural, .feminine),
            .p1s:  (.first, .singular, .common),     .p1p:  (.first, .plural, .common),
        ]
        #expect(PronounSlot.allCases.count == expected.count)
        for slot in PronounSlot.allCases {
            let (person, number, gender) = expected[slot]!
            #expect(slot.person == person, "\(slot)")
            #expect(slot.number == number, "\(slot)")
            #expect(slot.gender == gender, "\(slot)")
        }
    }

    /// No two slots share all three, so the three rows together name one slot.
    @Test func theThreeTogetherNameOneSlot() {
        let triples = PronounSlot.allCases.map { "\($0.person) \($0.number) \($0.gender)" }
        #expect(Set(triples).count == PronounSlot.allCases.count)
    }

    /// The command's six slots are all second person.
    @Test func theCommandIsAllSecondPerson() {
        #expect(Set(Tense.amr.slots.map(\.person)) == [.second])
    }

    /// A common slot is right for both genders; every other value for one.
    @Test func theChipsEachDeclaredValueIsRightFor() {
        #expect(PronounGender.masculine.grammaticalGenders == [.masculine])
        #expect(PronounGender.feminine.grammaticalGenders == [.feminine])
        #expect(PronounGender.common.grammaticalGenders == [.masculine, .feminine])
        #expect(PronounNumber.singular.grammaticalNumbers == [.singular])
        #expect(PronounNumber.dual.grammaticalNumbers == [.dual])
        #expect(PronounNumber.plural.grammaticalNumbers == [.plural])
    }

    /// Saved with every answer that picks one, so pinned, in the order a card offers them.
    @Test func theChipSetsStoredNamesInCardOrder() {
        #expect(GrammaticalGender.allCases.map(\.rawValue) == ["masculine", "feminine"])
        #expect(GrammaticalPerson.allCases.map(\.rawValue) == ["first", "second", "third"])
        #expect(GrammaticalNumber.allCases.map(\.rawValue) == ["singular", "dual", "plural"])
    }
}
