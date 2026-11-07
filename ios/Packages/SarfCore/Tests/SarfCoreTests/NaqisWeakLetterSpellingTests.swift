// The nāqiṣ engine's weak lām after the other letter's vowel: ḍamma + ي spelled و, kasra + و spelled ي.

import Testing
@testable import SarfCore

private func scalars(_ text: String?) -> [UInt32]? {
    text.map { $0.unicodeScalars.map(\.value) }
}

// CHOICE: a real root's letters in a bāb that doesn't suit its lām, with the engine called directly,
// as the seating order test does. No lexicon root reaches these two spellings: every wāw root is bāb
// au, every yāʾ root ai, aa or ia, and every mazīd stem writes ي.
@Suite("Nāqiṣ engine: the weak lām after the other letter's vowel")
struct NaqisWeakLetterSpellingTests {
    /// A ḍamma spells a yāʾ lām as و: رمي in bāb au gives يَرْمُو, the JS engine's word for the same
    /// letters and bāb.
    @Test func aDammaSpellsAYaLamAsWaw() {
        let root = testRoot("رمي", .naqisYa, forms: [.i: true], bab: .au)
        let got = NaqisConjugator().conjugate(ConjugationSpec(root: root, form: .i, shape: .mudariMalumRaf), slot: .p3ms)
        #expect(scalars(got) == scalars(Templates.norm("يَرْمُو")))
    }

    /// A kasra spells a wāw lām as ي: دعو in bāb ai gives يَدْعِي, the JS engine's word for the same
    /// letters and bāb.
    @Test func aKasraSpellsAWawLamAsYa() {
        let root = testRoot("دعو", .naqisWaw, forms: [.i: true], bab: .ai)
        let got = NaqisConjugator().conjugate(ConjugationSpec(root: root, form: .i, shape: .mudariMalumRaf), slot: .p3ms)
        #expect(scalars(got) == scalars(Templates.norm("يَدْعِي")))
    }
}
