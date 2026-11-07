// What a parse row needs of the drawn word: the other voice exists, and another slot is spelt differently.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Draw requirements")
struct DrawRequirementTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The word the service writes for this cell, as a drawn word. Used by: the tests below.
    private func drawn(_ key: String, _ form: VerbForm, _ shape: ChartShape, _ slot: PronounSlot) throws -> DrawnWord {
        let root = try #require(lexicon.root(forKey: key), "\(key) is not in the lexicon")
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: slot), "\(key) \(form.rawValue) has no such word")
        return DrawnWord(conjugationSpec: spec, slot: slot, word: word)
    }

    /// One of the nine charts. Used by: the tests below.
    private func shape(_ tense: Tense, _ voice: Voice, _ mood: Mood?) throws -> ChartShape {
        try #require(ChartShape(tense: tense, voice: voice, mood: mood))
    }

    /// نَصَرَ has نُصِرَ.
    @Test func nasaraHasItsPassive() throws {
        let nasara = try drawn("نصر", .i, .madiMalum, .p3ms)
        #expect(nasara.word == "نَصَرَ")
        #expect(DrawRequirement.oppositeVoiceExists.isMet(by: nasara, conjugation: conjugation))
    }

    /// خَرَجَ takes no object, so it has no passive.
    @Test func kharajaHasNoPassive() throws {
        let kharaja = try drawn("خرج", .i, .madiMalum, .p3ms)
        #expect(kharaja.word == "خَرَجَ")
        #expect(!DrawRequirement.oppositeVoiceExists.isMet(by: kharaja, conjugation: conjugation))
    }

    /// نُصِرَ has نَصَرَ: a passive word's opposite is the active.
    @Test func aPassiveWordHasItsActive() throws {
        let nusira = try drawn("نصر", .i, try shape(.madi, .majhul, nil), .p3ms)
        #expect(nusira.word == "نُصِرَ")
        #expect(DrawRequirement.oppositeVoiceExists.isMet(by: nusira, conjugation: conjugation))
    }

    /// A made-up majhūl of خَرَجَ, which has none, still has its maʿlūm: the
    /// opposite of a passive is looked up in the active chart.
    @Test func aPassiveCellLooksUpTheActive() throws {
        let kharaja = try #require(lexicon.root(forKey: "خرج"))
        let spec = ConjugationSpec(root: kharaja, form: .i, shape: try shape(.madi, .majhul, nil))
        try #require(conjugation.conjugate(spec, slot: .p3ms) == nil, "خرج I now has a majhūl")
        let passive = DrawnWord(conjugationSpec: spec, slot: .p3ms, word: "خُرِجَ")
        #expect(DrawRequirement.oppositeVoiceExists.isMet(by: passive, conjugation: conjugation))
    }

    /// تُنْصَرَ, manṣūb and passive, has تَنْصُرَ: the mood is kept. Every mood has
    /// the same slots, so this catches a dropped mood but not a swapped one.
    @Test func aPresentWordKeepsItsMood() throws {
        let tunsara = try drawn("نصر", .i, try shape(.mudari, .majhul, .nasb), .p3fs)
        #expect(tunsara.word == "تُنْصَرَ")
        #expect(DrawRequirement.oppositeVoiceExists.isMet(by: tunsara, conjugation: conjugation))
    }

    /// اُنْصُرْ: the command has no passive chart.
    @Test func aCommandHasNoOppositeVoice() throws {
        let unsur = try drawn("نصر", .i, try shape(.amr, .malum, nil), .p2ms)
        #expect(!DrawRequirement.oppositeVoiceExists.isMet(by: unsur, conjugation: conjugation))
    }

    /// تَنْصُرُ is she and you (m), and يَنْصُرُ is he.
    @Test func taNsuruHasAnotherSpelling() throws {
        let taNsuru = try drawn("نصر", .i, .mudariMalumRaf, .p3fs)
        #expect(taNsuru.word == "تَنْصُرُ")
        #expect(DrawRequirement.anotherSlotIsSpeltDifferently.isMet(by: taNsuru, conjugation: conjugation))
    }

    /// No slot of نَصَرَ's active māḍī holds نُصِرَ, so every slot there is spelt
    /// differently from it: the check compares each slot with the drawn word.
    /// Every chart has many spellings, so this can't tell that from comparing slots.
    @Test func aWordTheChartLacksHasAnotherSpelling() throws {
        let nasara = try #require(lexicon.root(forKey: "نصر"))
        let spec = ConjugationSpec(root: nasara, form: .i, shape: .madiMalum)
        try #require(!spec.tense.slots.contains { conjugation.conjugate(spec, slot: $0) == "نُصِرَ" },
                     "نصر I's active māḍī now holds نُصِرَ")
        let notInChart = DrawnWord(conjugationSpec: spec, slot: .p3ms, word: "نُصِرَ")
        #expect(DrawRequirement.anotherSlotIsSpeltDifferently.isMet(by: notInChart, conjugation: conjugation))
    }

    /// A slot with no word is not spelt differently: نصر has no Form II, so its
    /// chart there has no other word.
    @Test func aSlotWithNoWordIsNotAnotherSpelling() throws {
        let nasara = try #require(lexicon.root(forKey: "نصر"))
        let missing = DrawnWord(
            conjugationSpec: ConjugationSpec(root: nasara, form: .ii, shape: .madiMalum),
            slot: .p3ms, word: "نَصَّرَ")
        #expect(!DrawRequirement.anotherSlotIsSpeltDifferently.isMet(by: missing, conjugation: conjugation))
    }
}
