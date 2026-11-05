// The muḍāʿaf engine, through the service. The hand-typed words are the
// muḍāʿaf ones from the JS smoke test (test/smoke.mjs, the "Muḍāʿaf parity
// suite" and the stem checks before it), typed there from the paper tables
// independently of the templates, and ported unchanged.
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

private func shape(_ tense: Tense, _ voice: Voice, _ mood: Mood?) -> ChartShape {
    ChartShape(tense: tense, voice: voice, mood: mood)!
}

private let madiMalum = shape(.madi, .malum, nil)
private let madiMajhul = shape(.madi, .majhul, nil)
private let mudariMalumRaf = shape(.mudari, .malum, .raf)
private let mudariMalumNasb = shape(.mudari, .malum, .nasb)
private let mudariMalumJazm = shape(.mudari, .malum, .jazm)
private let mudariMajhulRaf = shape(.mudari, .majhul, .raf)
private let mudariMajhulJazm = shape(.mudari, .majhul, .jazm)
private let amr = shape(.amr, .malum, nil)

/// One chart the JS test typed by hand, every slot of it.
private struct Chart {
    let root: String
    let form: VerbForm
    let shape: ChartShape
    let words: [PronounSlot: String]
    let label: String
}

/// 2mp ends in a bare mīm (مَدَدْتُم, no sukūn) throughout: a deliberate
/// convention, not a missing mark. Do not "restore" the sukūn.
private let charts: [Chart] = [
    Chart(root: "مدد", form: .i, shape: madiMalum, words: [
        .p3ms: "مَدَّ",     .p3md: "مَدَّا",      .p3mp: "مَدُّوا",
        .p3fs: "مَدَّتْ",   .p3fd: "مَدَّتَا",    .p3fp: "مَدَدْنَ",
        .p2ms: "مَدَدْتَ",  .p2md: "مَدَدْتُمَا", .p2mp: "مَدَدْتُم",
        .p2fs: "مَدَدْتِ",  .p2fd: "مَدَدْتُمَا", .p2fp: "مَدَدْتُنَّ",
        .p1s: "مَدَدْتُ",   .p1p: "مَدَدْنَا",
    ], label: "مدّ I māḍī maʿlūm"),

    Chart(root: "مدد", form: .i, shape: madiMajhul, words: [
        .p3ms: "مُدَّ",     .p3md: "مُدَّا",      .p3mp: "مُدُّوا",
        .p3fs: "مُدَّتْ",   .p3fd: "مُدَّتَا",    .p3fp: "مُدِدْنَ",
        .p2ms: "مُدِدْتَ",  .p2md: "مُدِدْتُمَا", .p2mp: "مُدِدْتُم",
        .p2fs: "مُدِدْتِ",  .p2fd: "مُدِدْتُمَا", .p2fp: "مُدِدْتُنَّ",
        .p1s: "مُدِدْتُ",   .p1p: "مُدِدْنَا",
    ], label: "مدّ I māḍī majhūl"),

    Chart(root: "مدد", form: .i, shape: mudariMalumRaf, words: [
        .p3ms: "يَمُدُّ",   .p3md: "يَمُدَّانِ",  .p3mp: "يَمُدُّونَ",
        .p3fs: "تَمُدُّ",   .p3fd: "تَمُدَّانِ",  .p3fp: "يَمْدُدْنَ",
        .p2ms: "تَمُدُّ",   .p2md: "تَمُدَّانِ",  .p2mp: "تَمُدُّونَ",
        .p2fs: "تَمُدِّينَ", .p2fd: "تَمُدَّانِ", .p2fp: "تَمْدُدْنَ",
        .p1s: "أَمُدُّ",    .p1p: "نَمُدُّ",
    ], label: "مدّ I muḍāriʿ maʿlūm rafʿ"),

    Chart(root: "مدد", form: .i, shape: mudariMalumNasb, words: [
        .p3ms: "يَمُدَّ",   .p3md: "يَمُدَّا",    .p3mp: "يَمُدُّوا",
        .p3fs: "تَمُدَّ",   .p3fd: "تَمُدَّا",    .p3fp: "يَمْدُدْنَ",
        .p2ms: "تَمُدَّ",   .p2md: "تَمُدَّا",    .p2mp: "تَمُدُّوا",
        .p2fs: "تَمُدِّي",  .p2fd: "تَمُدَّا",    .p2fp: "تَمْدُدْنَ",
        .p1s: "أَمُدَّ",    .p1p: "نَمُدَّ",
    ], label: "مدّ I muḍāriʿ maʿlūm naṣb"),

    // A merging form puts no sukūn on its lām in the majzūm: the jazm takes the
    // manṣūb row, so لَمْ يَمُدَّ rather than لَمْ يَمْدُدْ. Both are classical.
    Chart(root: "مدد", form: .i, shape: mudariMalumJazm, words: [
        .p3ms: "يَمُدَّ",   .p3md: "يَمُدَّا",    .p3mp: "يَمُدُّوا",
        .p3fs: "تَمُدَّ",   .p3fd: "تَمُدَّا",    .p3fp: "يَمْدُدْنَ",
        .p2ms: "تَمُدَّ",   .p2md: "تَمُدَّا",    .p2mp: "تَمُدُّوا",
        .p2fs: "تَمُدِّي",  .p2fd: "تَمُدَّا",    .p2fp: "تَمْدُدْنَ",
        .p1s: "أَمُدَّ",    .p1p: "نَمُدَّ",
    ], label: "مدّ I muḍāriʿ maʿlūm jazm — manṣūb row, no fakk"),

    Chart(root: "مدد", form: .i, shape: mudariMajhulRaf, words: [
        .p3ms: "يُمَدُّ",   .p3md: "يُمَدَّانِ",  .p3mp: "يُمَدُّونَ",
        .p3fs: "تُمَدُّ",   .p3fd: "تُمَدَّانِ",  .p3fp: "يُمْدَدْنَ",
        .p2ms: "تُمَدُّ",   .p2md: "تُمَدَّانِ",  .p2mp: "تُمَدُّونَ",
        .p2fs: "تُمَدِّينَ", .p2fd: "تُمَدَّانِ", .p2fp: "تُمْدَدْنَ",
        .p1s: "أُمَدُّ",    .p1p: "نُمَدُّ",
    ], label: "مدّ I muḍāriʿ majhūl rafʿ"),

    // The command follows the majzūm: merged with a fatḥa (مُدَّ), not unfolded
    // (اُمْدُدْ). 2fp still unfolds, and takes the hamzat al-waṣl its sākin
    // opening needs.
    Chart(root: "مدد", form: .i, shape: amr, words: [
        .p2ms: "مُدَّ",     .p2md: "مُدَّا",      .p2mp: "مُدُّوا",
        .p2fs: "مُدِّي",    .p2fd: "مُدَّا",      .p2fp: "اُمْدُدْنَ",
    ], label: "مدّ I amr"),

    // Bāb ai: the merge hides a fatḥa in the past and a kasra in the present,
    // and both come back on unfolding.
    Chart(root: "ظلل", form: .i, shape: madiMalum, words: [
        .p3ms: "ظَلَّ",     .p3md: "ظَلَّا",      .p3mp: "ظَلُّوا",
        .p3fs: "ظَلَّتْ",   .p3fd: "ظَلَّتَا",    .p3fp: "ظَلَلْنَ",
        .p2ms: "ظَلَلْتَ",  .p2md: "ظَلَلْتُمَا", .p2mp: "ظَلَلْتُم",
        .p2fs: "ظَلَلْتِ",  .p2fd: "ظَلَلْتُمَا", .p2fp: "ظَلَلْتُنَّ",
        .p1s: "ظَلَلْتُ",   .p1p: "ظَلَلْنَا",
    ], label: "ظلّ I māḍī maʿlūm (bāb ai)"),

    Chart(root: "ظلل", form: .i, shape: mudariMalumRaf, words: [
        .p3ms: "يَظِلُّ",   .p3md: "يَظِلَّانِ",  .p3mp: "يَظِلُّونَ",
        .p3fs: "تَظِلُّ",   .p3fd: "تَظِلَّانِ",  .p3fp: "يَظْلِلْنَ",
        .p2ms: "تَظِلُّ",   .p2md: "تَظِلَّانِ",  .p2mp: "تَظِلُّونَ",
        .p2fs: "تَظِلِّينَ", .p2fd: "تَظِلَّانِ", .p2fp: "تَظْلِلْنَ",
        .p1s: "أَظِلُّ",    .p1p: "نَظِلُّ",
    ], label: "ظلّ I muḍāriʿ maʿlūm rafʿ (bāb ai)"),
]

/// One word the JS test typed by hand.
private struct Word {
    let root: String
    let form: VerbForm
    let shape: ChartShape
    let slot: PronounSlot
    let word: String
}

/// Forms II and V never merge, so they take the sukūn the merging forms refuse.
private let takesSukun: [Word] = [
    Word(root: "ظلل", form: .ii, shape: mudariMalumJazm, slot: .p3ms, word: "يُظَلِّلْ"),
    Word(root: "ظلل", form: .ii, shape: mudariMajhulJazm, slot: .p3ms, word: "يُظَلَّلْ"),
    Word(root: "ظلل", form: .ii, shape: amr, slot: .p2ms, word: "ظَلِّلْ"),
    Word(root: "مرر", form: .ii, shape: mudariMalumJazm, slot: .p3ms, word: "يُمَرِّرْ"),
    Word(root: "ردد", form: .v, shape: mudariMalumJazm, slot: .p3ms, word: "يَتَرَدَّدْ"),
    Word(root: "ردد", form: .v, shape: amr, slot: .p2ms, word: "تَرَدَّدْ"),
    Word(root: "حبب", form: .v, shape: mudariMalumJazm, slot: .p3ms, word: "يَتَحَبَّبْ"),
]

/// The merging forms are untouched by that: every form the lexicon declares
/// except II and V keeps the fatḥa.
private let keepsFatha: [Word] = [
    Word(root: "مدد", form: .i, shape: mudariMalumJazm, slot: .p3ms, word: "يَمُدَّ"),
    Word(root: "مدد", form: .i, shape: amr, slot: .p2ms, word: "مُدَّ"),
    Word(root: "مدد", form: .iv, shape: mudariMalumJazm, slot: .p3ms, word: "يُمِدَّ"),
    Word(root: "مدد", form: .viii, shape: mudariMalumJazm, slot: .p3ms, word: "يَمْتَدَّ"),
    Word(root: "مدد", form: .x, shape: mudariMalumJazm, slot: .p3ms, word: "يَسْتَمِدَّ"),
    Word(root: "مسس", form: .iii, shape: mudariMalumJazm, slot: .p3ms, word: "يُمَاسَّ"),
    Word(root: "حبب", form: .vi, shape: mudariMalumJazm, slot: .p3ms, word: "يَتَحَابَّ"),
    Word(root: "قدد", form: .vii, shape: mudariMalumJazm, slot: .p3ms, word: "يَنْقَدَّ"),
]

/// The mazīd forms: the same rule, one layer out.
private let mazeed: [Word] = [
    Word(root: "مدد", form: .viii, shape: madiMalum, slot: .p3ms, word: "اِمْتَدَّ"),
    Word(root: "مدد", form: .viii, shape: madiMalum, slot: .p1s, word: "اِمْتَدَدْتُ"),
    Word(root: "مدد", form: .viii, shape: mudariMalumRaf, slot: .p3ms, word: "يَمْتَدُّ"),
    Word(root: "مدد", form: .viii, shape: mudariMalumRaf, slot: .p3fp, word: "يَمْتَدِدْنَ"),
    Word(root: "مدد", form: .x, shape: madiMalum, slot: .p3ms, word: "اِسْتَمَدَّ"),
    Word(root: "مدد", form: .x, shape: madiMalum, slot: .p2ms, word: "اِسْتَمْدَدْتَ"),
    Word(root: "مدد", form: .x, shape: mudariMalumRaf, slot: .p3ms, word: "يَسْتَمِدُّ"),
    Word(root: "مدد", form: .x, shape: madiMajhul, slot: .p3ms, word: "اُسْتُمِدَّ"),
    Word(root: "مدد", form: .x, shape: mudariMajhulRaf, slot: .p3ms, word: "يُسْتَمَدُّ"),
    Word(root: "ردد", form: .i, shape: madiMalum, slot: .p3ms, word: "رَدَّ"),
    Word(root: "ردد", form: .i, shape: madiMalum, slot: .p1s, word: "رَدَدْتُ"),
    Word(root: "ردد", form: .i, shape: mudariMalumRaf, slot: .p3ms, word: "يَرُدُّ"),
    Word(root: "ردد", form: .viii, shape: madiMalum, slot: .p3ms, word: "اِرْتَدَّ"),
    Word(root: "ردد", form: .viii, shape: mudariMalumRaf, slot: .p3ms, word: "يَرْتَدُّ"),
    Word(root: "حبب", form: .iv, shape: madiMalum, slot: .p3ms, word: "أَحَبَّ"),
    Word(root: "حبب", form: .iv, shape: madiMalum, slot: .p1s, word: "أَحْبَبْتُ"),
    Word(root: "حبب", form: .iv, shape: mudariMalumRaf, slot: .p3ms, word: "يُحِبُّ"),
    Word(root: "حبب", form: .iv, shape: mudariMalumRaf, slot: .p3fp, word: "يُحْبِبْنَ"),
    Word(root: "حبب", form: .iv, shape: mudariMajhulRaf, slot: .p3ms, word: "يُحَبُّ"),
    // Merged, and Form IV keeps its hamzat al-qaṭʿ.
    Word(root: "حبب", form: .iv, shape: amr, slot: .p2ms, word: "أَحِبَّ"),
    Word(root: "حبب", form: .iv, shape: amr, slot: .p2mp, word: "أَحِبُّوا"),
]

/// Derived nouns: merged wherever the ʿayn and the lām land side by side, and
/// apart where the pattern separates them (مَمْدُود).
private let nouns: [(root: String, form: VerbForm, type: DerivedNounType, word: String)] = [
    ("مدد", .i, .ismFail, "مَادّ"),
    ("مدد", .i, .ismMaful, "مَمْدُود"),
    ("مدد", .i, .masdar, "مَدّ"),
    ("مدد", .x, .ismFail, "مُسْتَمِدّ"),
    ("مدد", .x, .ismMaful, "مُسْتَمَدّ"),
    ("مدد", .x, .masdar, "اِسْتِمْدَاد"),
    ("مدد", .viii, .ismFail, "مُمْتَدّ"),
    ("مدد", .viii, .masdar, "اِمْتِدَاد"),
    ("حبب", .iv, .ismFail, "مُحِبّ"),
    ("حبب", .iv, .ismMaful, "مُحَبّ"),
]

@Suite("Muḍāʿaf engine")
struct MudaafEngineTests {
    let service: ConjugationService
    let lexicon: LexiconService

    init() throws {
        let corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        service = try ConjugationService.withEngine(MudaafConjugator(), for: .mudaaf, corpus: corpus)
        lexicon = try LexiconService.load()
    }

    private func root(_ letters: String) throws -> Root {
        try #require(lexicon.root(forKey: letters), "\(letters)")
    }

    private func check(_ words: [Word]) throws -> [String] {
        var problems: [String] = []
        for w in words {
            let got = service.conjugate(ConjugationSpec(root: try root(w.root), form: w.form, shape: w.shape), slot: w.slot)
            if scalars(got) != scalars(Templates.norm(w.word)) {
                problems.append("\(w.root) \(w.form) \(w.shape.tense) \(w.shape.voice) \(String(describing: w.shape.mood)) \(w.slot): got \(got ?? "nil") want \(w.word)")
            }
        }
        return problems
    }

    /// Every chart is checked whole: where it flips between the merged word and
    /// the one apart is the thing to get right.
    @Test func everyHandTypedChartIsWhatTheEngineBuilds() throws {
        for chart in charts {
            let spec = ConjugationSpec(root: try root(chart.root), form: chart.form, shape: chart.shape)
            let table = service.fullTable(spec) ?? [:]
            let wrong = chart.shape.tense.slots.filter { scalars(table[$0]) != scalars(chart.words[$0].map(Templates.norm)) }
            #expect(wrong.isEmpty, "\(chart.label): \(wrong.map { "\($0) got \(table[$0] ?? "nil") want \(chart.words[$0] ?? "nil")" })")
        }
        #expect(charts.count == 9)
    }

    @Test func aFormThatNeverMergesTakesTheSukun() throws {
        let problems = try check(takesSukun)
        #expect(problems.isEmpty, "\(problems)")
        #expect(takesSukun.count == 7)
    }

    @Test func aMergingFormKeepsTheFatha() throws {
        let problems = try check(keepsFatha)
        #expect(problems.isEmpty, "\(problems)")
        #expect(keepsFatha.count == 8)
    }

    @Test func theMazeedForms() throws {
        let problems = try check(mazeed)
        #expect(problems.isEmpty, "\(problems)")
        #expect(mazeed.count == 21)
    }

    @Test func derivedNouns() throws {
        for (letters, form, type, want) in nouns {
            let got = service.derivedNoun(try root(letters), form: form, type: type)
            #expect(scalars(got) == scalars(Templates.norm(want)), "\(letters) \(form) \(type): got \(got ?? "nil")")
        }
        #expect(nouns.count == 10)
    }

    /// A muḍāʿaf root goes to the one muḍāʿaf engine through its group.
    @Test func anUnsplitTypeRoutesThroughItsGroup() throws {
        let word = service.conjugate(ConjugationSpec(root: try root("مدد"), form: .i, shape: madiMalum), slot: .p3ms)
        #expect(scalars(word) == scalars(Templates.norm("مَدَّ")))
    }

    /// Every muḍāʿaf word is NFC Arabic letters and marks, with no template
    /// digit left in it.
    @Test func everyCellIsCleanArabic() throws {
        var unclean: [String] = []
        for root in lexicon.roots where root.verbType.group == .mudaaf {
            for form in root.recordedForms {
                for shape in ChartShape.all {
                    for slot in shape.tense.slots {
                        guard let word = service.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot) else { continue }
                        // U+0621 to U+0655, and the dagger alif (U+0670): the JS test's character class.
                        let arabic = word.unicodeScalars.allSatisfy { (0x0621...0x0655).contains($0.value) || $0.value == 0x0670 }
                        if scalars(word) != scalars(Templates.norm(word)) || !arabic {
                            unclean.append("\(root.key) \(form) \(shape) \(slot): \(word)")
                        }
                    }
                }
            }
        }
        #expect(unclean.isEmpty, "\(unclean.prefix(5))")
    }

    // MARK: The recorded decisions

    /// Every merging form's majzūm is its manṣūb, word for word, in both voices:
    /// the idghām is kept.
    @Test func aMergingFormsMajzumIsItsMansub() throws {
        var checked = 0
        for root in lexicon.roots where root.verbType.group == .mudaaf {
            for form in root.recordedForms where form != .ii && form != .v {
                for voice in Voice.allCases {
                    let nasb = service.fullTable(ConjugationSpec(root: root, form: form, shape: shape(.mudari, voice, .nasb)))
                    let jazm = service.fullTable(ConjugationSpec(root: root, form: form, shape: shape(.mudari, voice, .jazm)))
                    #expect(nasb == jazm, "\(root.key) \(form) \(voice)")
                    if jazm != nil { checked += 1 }
                }
            }
        }
        #expect(checked > 0)
    }

    /// Forms II and V take the sālim majzūm: their five mood-bearing slots end
    /// on a sukūn, so the majzūm and the manṣūb differ there.
    @Test func formsIIAndVMajzumIsNotTheirMansub() throws {
        for root in lexicon.roots where root.verbType.group == .mudaaf {
            for form in root.recordedForms where form == .ii || form == .v {
                let nasb = service.fullTable(ConjugationSpec(root: root, form: form, shape: mudariMalumNasb)) ?? [:]
                let jazm = service.fullTable(ConjugationSpec(root: root, form: form, shape: mudariMalumJazm)) ?? [:]
                let differ = Set(PronounSlot.allCases.filter { nasb[$0] != jazm[$0] })
                #expect(differ == Set(PronounSlot.allCases.filter(\.marksMoodOnLastRadical)), "\(root.key) \(form)")
            }
        }
    }

    /// Form III's māḍī majhūl keeps its radicals apart, the sākin slots too:
    /// رُودِدَ, not رُودَّ.
    @Test func formIIIPassivePastKeepsItsRadicalsApart() throws {
        let radd = try root("ردد")
        let table = service.fullTable(ConjugationSpec(root: radd, form: .iii, shape: madiMajhul)) ?? [:]
        #expect(scalars(table[.p3ms]) == scalars(Templates.norm("رُودِدَ")))
        #expect(scalars(table[.p3mp]) == scalars(Templates.norm("رُودِدُوا")))
        #expect(scalars(table[.p1s]) == scalars(Templates.norm("رُودِدْتُ")))
    }

    // MARK: The stem checks

    /// مدد in Form I with the bāb given, or none.
    private func stem(_ bab: Bab?, _ shape: ChartShape, _ slot: PronounSlot) -> String? {
        let madd = testRoot("مدد", .mudaaf, forms: [.i: true], bab: bab)
        return MudaafConjugator().stem(for: ConjugationSpec(root: madd, form: .i, shape: shape), slot: slot)
    }

    /// The merge took the ʿayn's vowel, so all six abwāb collapse to مَدَّ.
    @Test func thePastNeedsNoBab() {
        #expect(stem(nil, madiMalum, .p3ms) != nil)
    }

    /// The present keeps the abwāb apart, because the vowel survives on the fāʾ.
    @Test func thePresentStillNeedsABab() {
        #expect(stem(nil, mudariMalumRaf, .p3ms) == nil)
        #expect(stem(.au, mudariMalumRaf, .p3ms) != stem(.ai, mudariMalumRaf, .p3ms))
    }

    @Test func thePassivePresentNeedsNoBab() {
        #expect(stem(nil, mudariMajhulRaf, .p3ms) != nil)
    }

    /// Nūn al-niswa makes the present mabnī and opens the lām: another stem.
    @Test func nunAlNiswaTakesAnotherStem() {
        #expect(stem(.au, mudariMalumRaf, .p3fp) != stem(.au, mudariMalumRaf, .p3ms))
    }
}
