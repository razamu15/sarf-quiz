// The sālim engine, through the public service. The hand-typed words are the
// sālim ones from the JS smoke test (test/smoke.mjs, the `cases` list), typed
// there independently of the template constants, and ported unchanged.
//
// Words are compared scalar by scalar: Swift's `String ==` treats two orders of
// a letter's marks as equal, and a wrong order is exactly what a broken `norm`
// would produce.

import Foundation
import Testing
@testable import SarfCore

private func scalars(_ text: String?) -> [UInt32]? {
    text.map { $0.unicodeScalars.map(\.value) }
}

/// One word the JS test typed by hand.
private struct Case {
    let root: String
    let form: VerbForm
    let shape: ChartShape
    let slot: PronounSlot
    let word: String?
}

private func shape(_ tense: Tense, _ voice: Voice, _ mood: Mood?) -> ChartShape {
    ChartShape(tense: tense, voice: voice, mood: mood)!
}

private func madi(_ root: String, _ form: VerbForm, voice: Voice = .malum, _ slot: PronounSlot, _ word: String?) -> Case {
    Case(root: root, form: form, shape: shape(.madi, voice, nil), slot: slot, word: word)
}

private func mudari(_ root: String, _ form: VerbForm, voice: Voice = .malum, mood: Mood = .raf, _ slot: PronounSlot, _ word: String?) -> Case {
    Case(root: root, form: form, shape: shape(.mudari, voice, mood), slot: slot, word: word)
}

private func amr(_ root: String, _ form: VerbForm, _ slot: PronounSlot, _ word: String?) -> Case {
    Case(root: root, form: form, shape: shape(.amr, .malum, nil), slot: slot, word: word)
}

/// 2mp ends in a bare mīm (كَتَبْتُم, no sukūn) throughout: a deliberate
/// convention, not a missing mark. Do not "restore" the sukūn.
private let words: [Case] = [
    // Form I past across the six abwāb and the suffixes
    madi("كتب", .i, .p3ms, "كَتَبَ"),
    madi("كتب", .i, .p3mp, "كَتَبُوا"),
    madi("كتب", .i, .p3fs, "كَتَبَتْ"),
    madi("كتب", .i, .p3fp, "كَتَبْنَ"),
    madi("كتب", .i, .p2mp, "كَتَبْتُم"),
    madi("كتب", .i, .p2fp, "كَتَبْتُنَّ"),
    madi("كتب", .i, .p1p, "كَتَبْنَا"),
    madi("سمع", .i, .p3ms, "سَمِعَ"),
    madi("كرم", .i, .p3ms, "كَرُمَ"),
    madi("حسب", .i, .p3ms, "حَسِبَ"),

    // Form I present across the abwāb
    mudari("كتب", .i, .p3ms, "يَكْتُبُ"),
    mudari("ضرب", .i, .p3ms, "يَضْرِبُ"),
    mudari("فتح", .i, .p3ms, "يَفْتَحُ"),
    mudari("سمع", .i, .p3ms, "يَسْمَعُ"),
    mudari("كرم", .i, .p3ms, "يَكْرُمُ"),
    mudari("حسب", .i, .p3ms, "يَحْسِبُ"),
    mudari("كتب", .i, .p3mp, "يَكْتُبُونَ"),
    mudari("كتب", .i, .p2fs, "تَكْتُبِينَ"),
    mudari("كتب", .i, .p3fp, "يَكْتُبْنَ"),
    mudari("كتب", .i, .p3md, "يَكْتُبَانِ"),
    mudari("كتب", .i, .p1s, "أَكْتُبُ"),
    mudari("كتب", .i, .p1p, "نَكْتُبُ"),

    // Form I passive
    madi("كتب", .i, voice: .majhul, .p3ms, "كُتِبَ"),
    mudari("كتب", .i, voice: .majhul, .p3ms, "يُكْتَبُ"),

    // Form I command (ḍamma or kasra on the hamza)
    amr("نصر", .i, .p2ms, "اُنْصُرْ"),
    amr("ضرب", .i, .p2ms, "اِضْرِبْ"),
    amr("فتح", .i, .p2ms, "اِفْتَحْ"),
    amr("كتب", .i, .p2mp, "اُكْتُبُوا"),
    amr("كتب", .i, .p2fs, "اُكْتُبِي"),

    // The mazīd forms
    madi("علم", .ii, .p3ms, "عَلَّمَ"),
    mudari("علم", .ii, .p3ms, "يُعَلِّمُ"),
    madi("علم", .ii, voice: .majhul, .p3ms, "عُلِّمَ"),
    mudari("علم", .ii, voice: .majhul, .p3ms, "يُعَلَّمُ"),
    madi("علم", .ii, .p3fp, "عَلَّمْنَ"),
    amr("علم", .ii, .p2ms, "عَلِّمْ"),
    madi("قتل", .iii, .p3ms, "قَاتَلَ"),
    mudari("قتل", .iii, .p3ms, "يُقَاتِلُ"),
    madi("قتل", .iii, voice: .majhul, .p3ms, "قُوتِلَ"),
    madi("كرم", .iv, .p3ms, "أَكْرَمَ"),
    mudari("كرم", .iv, .p3ms, "يُكْرِمُ"),
    amr("كرم", .iv, .p2ms, "أَكْرِمْ"),
    madi("علم", .v, .p3ms, "تَعَلَّمَ"),
    mudari("علم", .v, .p3ms, "يَتَعَلَّمُ"),
    madi("ظهر", .vi, .p3ms, "تَظَاهَرَ"),
    mudari("ظهر", .vi, .p3ms, "يَتَظَاهَرُ"),
    madi("كسر", .vii, .p3ms, "اِنْكَسَرَ"),
    mudari("كسر", .vii, .p3ms, "يَنْكَسِرُ"),
    madi("جمع", .viii, .p3ms, "اِجْتَمَعَ"),
    mudari("جمع", .viii, .p3ms, "يَجْتَمِعُ"),
    madi("غفر", .x, .p3ms, "اِسْتَغْفَرَ"),
    mudari("غفر", .x, .p3ms, "يَسْتَغْفِرُ"),
    amr("غفر", .x, .p2ms, "اِسْتَغْفِرْ"),
    madi("غفر", .x, voice: .majhul, .p3ms, "اُسْتُغْفِرَ"),

    // Blocked: Form VII is lāzim, جلس takes no object, Form IX has no words
    madi("كسر", .vii, voice: .majhul, .p3ms, nil),
    madi("جلس", .i, voice: .majhul, .p3ms, nil),
    madi("حمر", .ix, .p3ms, nil),

    // The manṣūb and the majzūm
    mudari("كتب", .i, mood: .nasb, .p3ms, "يَكْتُبَ"),
    mudari("كتب", .i, mood: .jazm, .p3ms, "يَكْتُبْ"),
    mudari("كتب", .i, mood: .nasb, .p3mp, "يَكْتُبُوا"),
    mudari("كتب", .i, mood: .jazm, .p3mp, "يَكْتُبُوا"),
    mudari("كتب", .i, mood: .jazm, .p2fs, "تَكْتُبِي"),
    mudari("كتب", .i, mood: .jazm, .p3fp, "يَكْتُبْنَ"),
    mudari("كتب", .i, mood: .nasb, .p3md, "يَكْتُبَا"),
    mudari("علم", .ii, mood: .jazm, .p3ms, "يُعَلِّمْ"),
    mudari("كتب", .i, voice: .majhul, mood: .jazm, .p3ms, "يُكْتَبْ"),
    mudari("غفر", .x, mood: .nasb, .p1p, "نَسْتَغْفِرَ"),
]

@Suite("Sālim engine")
struct SalimEngineTests {
    let service: ConjugationService
    let lexicon: LexiconService

    init() throws {
        service = try ConjugationService.load()
        lexicon = try LexiconService.load()
    }

    private func root(_ letters: String) throws -> Root {
        try #require(lexicon.root(forKey: letters), "\(letters)")
    }

    @Test func sālimIsGeneratedNotLookedUp() {
        #expect(engineBacking(for: .salim) == .engine)
        #expect(ConjugationService.engines[.salim] is SalimConjugator)
    }

    @Test func everyHandTypedWordIsWhatTheEngineBuilds() throws {
        var problems: [String] = []
        for c in words {
            let spec = ConjugationSpec(root: try root(c.root), form: c.form, shape: c.shape)
            let got = service.conjugate(spec, slot: c.slot)
            if scalars(got) != scalars(c.word.map(Templates.norm)) {
                problems.append("\(c.root) \(c.form) \(c.shape.tense) \(c.shape.voice) \(String(describing: c.shape.mood)) \(c.slot): \(got ?? "nil") ≠ \(c.word ?? "nil")")
            }
        }
        #expect(words.count == 66)
        #expect(problems.isEmpty, "\(problems)")
    }

    @Test func derivedNouns() throws {
        let nouns: [(String, VerbForm, DerivedNounType, String)] = [
            ("كتب", .i, .ismFail, "كَاتِب"),
            ("كتب", .i, .ismMaful, "مَكْتُوب"),
            ("كتب", .i, .masdar, "كِتَابَة"),
            ("علم", .ii, .ismFail, "مُعَلِّم"),
            ("علم", .ii, .ismMaful, "مُعَلَّم"),
            ("علم", .ii, .masdar, "تَعْلِيم"),
            ("قتل", .iii, .masdar, "مُقَاتَلَة"),
            ("كرم", .iv, .masdar, "إِكْرَام"),
            ("علم", .v, .masdar, "تَعَلُّم"),
            ("كسر", .vii, .masdar, "اِنْكِسَار"),
            ("جمع", .viii, .masdar, "اِجْتِمَاع"),
            ("حمر", .ix, .masdar, "اِحْمِرَار"),
            ("غفر", .x, .masdar, "اِسْتِغْفَار"),
            ("غفر", .x, .ismFail, "مُسْتَغْفِر"),
        ]
        for (letters, form, type, want) in nouns {
            let got = service.derivedNoun(try root(letters), form: form, type: type)
            #expect(scalars(got) == scalars(Templates.norm(want)), "\(letters) \(form) \(type)")
        }
    }

    /// Patterns are the engine run on the reference root ف-ع-ل.
    @Test func patterns() {
        func pattern(_ form: VerbForm, _ shape: ChartShape, bab: Bab? = .au) -> String? {
            service.waznOf(form: form, shape: shape, slot: .p3ms, bab: bab)
        }
        #expect(scalars(pattern(.ii, shape(.madi, .malum, nil))) == scalars(Templates.norm("فَعَّلَ")))
        #expect(scalars(pattern(.x, shape(.mudari, .malum, .raf))) == scalars(Templates.norm("يَسْتَفْعِلُ")))
        #expect(scalars(pattern(.i, shape(.madi, .majhul, nil))) == scalars(Templates.norm("فُعِلَ")))
    }

    /// Form IX has no chart, so its name is built from the stems.
    @Test func formIXIsNamedFromItsStems() throws {
        let citation = service.citation(try root("حمر"), form: .ix)
        #expect(scalars(citation) == scalars(Templates.norm("اِحْمَرَّ يَحْمَرُّ")))
        #expect(scalars(service.waznCitation(form: .ix, bab: nil)) == scalars(Templates.norm("اِفْعَلَّ يَفْعَلُّ")))
    }

    /// Form I's bāb decides the ʿayn's vowel, and without one there is no word,
    /// not a default. The passive needs none.
    @Test func formIWithoutABabHasNoActiveWord() throws {
        let unrecorded = testRoot("كتب", .salim, forms: [.i: true], bab: nil)
        for slot in PronounSlot.allCases {
            #expect(service.conjugate(ConjugationSpec(root: unrecorded, form: .i, shape: .madiMalum), slot: slot) == nil, "\(slot)")
        }
        #expect(service.conjugate(ConjugationSpec(root: unrecorded, form: .i, shape: shape(.madi, .majhul, nil)), slot: .p3ms) != nil)
        #expect(service.conjugate(ConjugationSpec(root: unrecorded, form: .i, shape: shape(.amr, .malum, nil)), slot: .p2ms) == nil)
    }

    /// The bāb changes the ʿayn's vowel and nothing else.
    @Test func sixAbwabSixWords() throws {
        let expected: [Bab: (madi: String, mudari: String)] = [
            .au: ("كَتَبَ", "يَكْتُبُ"), .ai: ("كَتَبَ", "يَكْتِبُ"), .aa: ("كَتَبَ", "يَكْتَبُ"),
            .ia: ("كَتِبَ", "يَكْتَبُ"), .uu: ("كَتُبَ", "يَكْتُبُ"), .ii: ("كَتِبَ", "يَكْتِبُ"),
        ]
        for bab in Bab.allCases {
            let sample = testRoot("كتب", .salim, forms: [.i: true], bab: bab)
            let past = service.conjugate(ConjugationSpec(root: sample, form: .i, shape: .madiMalum), slot: .p3ms)
            let present = service.conjugate(ConjugationSpec(root: sample, form: .i, shape: .mudariMalumRaf), slot: .p3ms)
            #expect(scalars(past) == scalars(Templates.norm(expected[bab]!.madi)), "\(bab) madi")
            #expect(scalars(present) == scalars(Templates.norm(expected[bab]!.mudari)), "\(bab) mudari")
        }
    }
}
