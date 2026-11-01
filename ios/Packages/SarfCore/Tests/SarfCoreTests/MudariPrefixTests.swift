// The muḍāriʿ prefix: its letter by pronoun, its ḥaraka by form and voice.
// Typed from the grammar, not from the table.

import Testing
@testable import SarfCore

@Suite("Muḍāriʿ prefix")
struct MudariPrefixTests {
    /// يَفْعَلُ هُوَ · هُمَا يَفْعَلَانِ · هُمْ يَفْعَلُونَ · هِيَ تَفْعَلُ · هُمَا تَفْعَلَانِ · هُنَّ يَفْعَلْنَ ·
    /// أَنْتَ، أَنْتُمَا، أَنْتُمْ، أَنْتِ، أَنْتُمَا، أَنْتُنَّ: تَـ · أَنَا أَفْعَلُ · نَحْنُ نَفْعَلُ.
    @Test func theLetterByPronoun() {
        let expected: [PronounSlot: Unicode.Scalar] = [
            .p3ms: "ي", .p3md: "ي", .p3mp: "ي",
            .p3fs: "ت", .p3fd: "ت", .p3fp: "ي",
            .p2ms: "ت", .p2md: "ت", .p2mp: "ت", .p2fs: "ت", .p2fd: "ت", .p2fp: "ت",
            .p1s: "أ", .p1p: "ن",
        ]
        #expect(PronounSlot.allCases.count == expected.count)
        for slot in PronounSlot.allCases {
            #expect(slot.mudariPrefixLetter == expected[slot], "\(slot)")
        }
    }

    @Test func theMajhulAlwaysTakesDamma() {
        for form in VerbForm.allCases {
            #expect(form.mudariPrefixHaraka[.majhul] == .damma, "\(form)")
        }
    }

    /// يُفَعِّلُ · يُفَاعِلُ · يُفْعِلُ take ḍamma; يَفْعَلُ · يَتَفَعَّلُ · يَتَفَاعَلُ ·
    /// يَنْفَعِلُ · يَفْتَعِلُ · يَسْتَفْعِلُ take fatḥa.
    @Test func theMaarufTakesDammaInFormsTwoThreeAndFourAndFathaInTheRest() {
        for form in VerbForm.allCases {
            let expected: Haraka = [.ii, .iii, .iv].contains(form) ? .damma : .fatha
            #expect(form.mudariPrefixHaraka[.malum] == expected, "\(form)")
        }
    }

    @Test func aVoiceSelectsItsOwnHaraka() {
        let prefix = MudariPrefixHaraka(malum: .fatha, majhul: .damma)
        #expect(prefix[.malum] == .fatha)
        #expect(prefix[.majhul] == .damma)
    }
}
