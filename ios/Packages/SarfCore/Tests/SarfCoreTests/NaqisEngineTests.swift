// The nāqiṣ engine, through the service. The hand-typed words are the nāqiṣ ones from the JS smoke
// test (test/smoke.mjs: the رمي rows of `cases`, the nāqiṣ rows of `weakDerivedCases`, the
// "Nāqiṣ mazīd" block, and the دعو routing check), typed there independently of the templates, and
// ported unchanged. The sweeps over every nāqiṣ word are the smoke test's, cut to this type.
//
// The sukūn words after them are the ones the JS engine's header works through by hand, and the
// last tests pin the recorded decisions in docs/KNOWN_CONJUGATION_ERRORS.md.
//
// Words are compared scalar by scalar: Swift's `String ==` treats two orders of a letter's marks as
// equal, and a wrong order is exactly what a broken `norm` would produce.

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
private let amr = shape(.amr, .malum, nil)

/// One word, typed by hand.
///
/// Used by: smokeWords, controlWords, nasbWords, jazmAndAmrWords, sukunWords.
private struct WordCase {
    let root: String
    let form: VerbForm
    let shape: ChartShape
    let slot: PronounSlot
    let word: String
}

/// One chart typed by hand, every slot of it.
///
/// Used by: charts.
private struct ChartCase {
    let root: String
    let form: VerbForm
    let shape: ChartShape
    let words: [PronounSlot: String]
    let label: String
}

/// The رمي rows of smoke.mjs's `cases`.
///
/// Used by: theRamaWordsAreWhatTheEngineBuilds.
private let smokeWords: [WordCase] = [
    WordCase(root: "رمي", form: .i, shape: madiMalum, slot: .p3ms, word: "رَمَى"),
    WordCase(root: "رمي", form: .i, shape: madiMalum, slot: .p3mp, word: "رَمَوْا"),
    WordCase(root: "رمي", form: .i, shape: mudariMalumRaf, slot: .p3ms, word: "يَرْمِي"),
    WordCase(root: "رمي", form: .i, shape: madiMajhul, slot: .p3ms, word: "رُمِيَ"),
    WordCase(root: "رمي", form: .i, shape: mudariMajhulRaf, slot: .p3ms, word: "يُرْمَى"),
    WordCase(root: "رمي", form: .i, shape: amr, slot: .p2ms, word: "اِرْمِ"),
    WordCase(root: "رمي", form: .i, shape: mudariMalumNasb, slot: .p3ms, word: "يَرْمِيَ"),
    WordCase(root: "رمي", form: .i, shape: mudariMalumJazm, slot: .p3ms, word: "يَرْمِ"),
]

/// The nāqiṣ rows of smoke.mjs's `weakDerivedCases`: ـِي for the fāʿil, ـَى for the mafʿūl, ء on
/// every ـَال masdar.
///
/// Used by: derivedNouns.
private let smokeNouns: [(root: String, form: VerbForm, type: DerivedNounType, word: String)] = [
    ("رمي", .i, .ismFail, "رَامِي"),
    ("دعو", .i, .ismFail, "دَاعِي"),
    ("رمي", .i, .ismMaful, "مَرْمِيّ"),
    ("دعو", .i, .ismMaful, "مَدْعُوّ"),
    ("قضي", .viii, .ismFail, "مُقْتَضِي"),
    ("قضي", .viii, .ismMaful, "مُقْتَضَى"),
    ("قضي", .viii, .masdar, "اِقْتِضَاء"),
    ("قضي", .iii, .masdar, "مُقَاضَاة"),
    ("رضي", .iv, .masdar, "إِرْضَاء"),
    ("رضي", .vi, .masdar, "تَرَاضِي"),
    ("سعي", .x, .ismFail, "مُسْتَسْعِي"),
]

/// The whole charts of smoke.mjs's nāqiṣ mazīd block. A yāʾ lām and a wāw lām conjugate alike in
/// the mazīd: دعو VI is تَدَاعَيْتُ, with an alif maqṣūra in تَدَاعَى.
///
/// 2mp ends in a bare mīm (اِقْتَضَيْتُم, no sukūn) throughout: a deliberate convention, not a
/// missing mark.
///
/// Used by: theMazidChartsAreWhatTheEngineBuilds.
private let charts: [ChartCase] = [
    ChartCase(root: "قضي", form: .viii, shape: madiMalum, words: [
        .p3ms: "اِقْتَضَى",    .p3md: "اِقْتَضَيَا",      .p3mp: "اِقْتَضَوْا",
        .p3fs: "اِقْتَضَتْ",   .p3fd: "اِقْتَضَتَا",      .p3fp: "اِقْتَضَيْنَ",
        .p2ms: "اِقْتَضَيْتَ", .p2md: "اِقْتَضَيْتُمَا",  .p2mp: "اِقْتَضَيْتُم",
        .p2fs: "اِقْتَضَيْتِ", .p2fd: "اِقْتَضَيْتُمَا",  .p2fp: "اِقْتَضَيْتُنَّ",
        .p1s: "اِقْتَضَيْتُ",  .p1p: "اِقْتَضَيْنَا",
    ], label: "قضي VIII māḍī maʿlūm"),
    ChartCase(root: "قضي", form: .viii, shape: mudariMalumRaf, words: [
        .p3ms: "يَقْتَضِي",    .p3md: "يَقْتَضِيَانِ",    .p3mp: "يَقْتَضُونَ",
        .p3fs: "تَقْتَضِي",    .p3fd: "تَقْتَضِيَانِ",    .p3fp: "يَقْتَضِينَ",
        .p2ms: "تَقْتَضِي",    .p2md: "تَقْتَضِيَانِ",    .p2mp: "تَقْتَضُونَ",
        .p2fs: "تَقْتَضِينَ",  .p2fd: "تَقْتَضِيَانِ",    .p2fp: "تَقْتَضِينَ",
        .p1s: "أَقْتَضِي",     .p1p: "نَقْتَضِي",
    ], label: "قضي VIII muḍāriʿ marfūʿ"),
    ChartCase(root: "قضي", form: .viii, shape: madiMajhul, words: [
        .p3ms: "اُقْتُضِيَ",   .p3md: "اُقْتُضِيَا",      .p3mp: "اُقْتُضُوا",
        .p3fs: "اُقْتُضِيَتْ", .p3fd: "اُقْتُضِيَتَا",    .p3fp: "اُقْتُضِينَ",
        .p2ms: "اُقْتُضِيتَ",  .p2md: "اُقْتُضِيتُمَا",   .p2mp: "اُقْتُضِيتُم",
        .p2fs: "اُقْتُضِيتِ",  .p2fd: "اُقْتُضِيتُمَا",   .p2fp: "اُقْتُضِيتُنَّ",
        .p1s: "اُقْتُضِيتُ",   .p1p: "اُقْتُضِينَا",
    ], label: "قضي VIII māḍī majhūl"),
    ChartCase(root: "دعو", form: .vi, shape: madiMalum, words: [
        .p3ms: "تَدَاعَى",     .p3md: "تَدَاعَيَا",       .p3mp: "تَدَاعَوْا",
        .p3fs: "تَدَاعَتْ",    .p3fd: "تَدَاعَتَا",       .p3fp: "تَدَاعَيْنَ",
        .p2ms: "تَدَاعَيْتَ",  .p2md: "تَدَاعَيْتُمَا",   .p2mp: "تَدَاعَيْتُم",
        .p2fs: "تَدَاعَيْتِ",  .p2fd: "تَدَاعَيْتُمَا",   .p2fp: "تَدَاعَيْتُنَّ",
        .p1s: "تَدَاعَيْتُ",   .p1p: "تَدَاعَيْنَا",
    ], label: "دعو VI māḍī maʿlūm — the waw lām turns yaa in the mazīd"),
]

/// The control: in Form I the same root keeps its wāw, and its alif is the full one.
///
/// Used by: formIKeepsTheWawLam.
private let controlWords: [WordCase] = [
    WordCase(root: "دعو", form: .i, shape: madiMalum, slot: .p3ms, word: "دَعَا"),
    WordCase(root: "دعو", form: .i, shape: madiMalum, slot: .p1s, word: "دَعَوْتُ"),
]

/// The naṣb: a kasra-ʿayn form puts the fatḥa on the lām. A fatḥa-ʿayn form can't, and its manṣūb
/// is its marfūʿ (`aFathaAynMazidsNasbIsItsRaf`).
///
/// Used by: aKasraAynMazidTakesTheNasbFatha.
private let nasbWords: [WordCase] = [
    WordCase(root: "قضي", form: .viii, shape: mudariMalumNasb, slot: .p3ms, word: "يَقْتَضِيَ"),
    WordCase(root: "رضي", form: .iv, shape: mudariMalumNasb, slot: .p3ms, word: "يُرْضِيَ"),
]

/// The jazm and the command drop the weak letter, in the mazīd as in Form I.
///
/// Used by: theJazmAndTheCommandDropTheLam.
private let jazmAndAmrWords: [WordCase] = [
    WordCase(root: "قضي", form: .viii, shape: mudariMalumJazm, slot: .p3ms, word: "يَقْتَضِ"),
    WordCase(root: "قضي", form: .viii, shape: amr, slot: .p2ms, word: "اِقْتَضِ"),
    // Form IV keeps its qaṭʿ hamza.
    WordCase(root: "رضي", form: .iv, shape: amr, slot: .p2ms, word: "أَرْضِ"),
    WordCase(root: "رضي", form: .vi, shape: mudariMalumJazm, slot: .p3ms, word: "يَتَرَاضَ"),
    WordCase(root: "سعي", form: .x, shape: amr, slot: .p2ms, word: "اِسْتَسْعِ"),
    // Opens on a vowel: no waṣl hamza.
    WordCase(root: "قضي", form: .iii, shape: amr, slot: .p2ms, word: "قَاضِ"),
]

/// The pairs the JS engine's header gives for the one rule behind every sukūn here: the same slot
/// and the same ending, told apart only by the ḥaraka before the weak letter.
///
/// CHOICE: ported beside smoke.mjs's words, since this rule is where reading a `Character` for a
/// scalar would go wrong.
///
/// Used by: theHarakaBeforeTheWeakLetterDecidesTheSukun.
private let sukunWords: [WordCase] = [
    // past 1s: fatḥa + yāʾ is a consonant and takes a sukūn; kasra + yāʾ is a long ī.
    WordCase(root: "رمي", form: .i, shape: madiMalum, slot: .p1s, word: "رَمَيْتُ"),
    WordCase(root: "رمي", form: .i, shape: madiMajhul, slot: .p1s, word: "رُمِيتُ"),
    // past 3mp: fatḥa + wāw, then ḍamma + wāw.
    WordCase(root: "رمي", form: .i, shape: madiMalum, slot: .p3mp, word: "رَمَوْا"),
    WordCase(root: "رمي", form: .i, shape: madiMajhul, slot: .p3mp, word: "رُمُوا"),
    // present 3fp: the weak letter is the stem's.
    WordCase(root: "رمي", form: .i, shape: mudariMajhulRaf, slot: .p3fp, word: "يُرْمَيْنَ"),
    WordCase(root: "رمي", form: .i, shape: mudariMalumRaf, slot: .p3fp, word: "يَرْمِينَ"),
    // present 2fs: the weak letter is the ending's.
    WordCase(root: "رمي", form: .i, shape: mudariMajhulRaf, slot: .p2fs, word: "تُرْمَيْنَ"),
    WordCase(root: "رمي", form: .i, shape: mudariMalumRaf, slot: .p2fs, word: "تَرْمِينَ"),
]

@Suite("Nāqiṣ engine")
struct NaqisEngineTests {
    let service: ConjugationService
    let lexicon: LexiconService

    init() throws {
        let corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        // CHOICE: withEngine, not load(), so these test this engine even if the switch to it is undone.
        service = try ConjugationService.withEngine(NaqisConjugator(), for: .naqis, corpus: corpus)
        lexicon = try LexiconService.load()
    }

    /// A root from the lexicon, by its letters.
    ///
    /// Used by: word and the tests below.
    private func root(_ letters: String) throws -> Root {
        try #require(lexicon.root(forKey: letters), "\(letters)")
    }

    /// One word through the service.
    ///
    /// Used by: problems and the tests below.
    private func word(_ letters: String, _ form: VerbForm, _ shape: ChartShape, _ slot: PronounSlot) throws -> String? {
        service.conjugate(ConjugationSpec(root: try root(letters), form: form, shape: shape), slot: slot)
    }

    /// One line for each case the engine doesn't build as typed.
    ///
    /// Used by: the tests below that check hand-typed words.
    private func problems(_ cases: [WordCase]) throws -> [String] {
        var problems: [String] = []
        for c in cases {
            let got = try word(c.root, c.form, c.shape, c.slot)
            if scalars(got) != scalars(Templates.norm(c.word)) {
                problems.append("\(c.root) \(c.form) \(c.shape) \(c.slot): \(got ?? "nil") ≠ \(c.word)")
            }
        }
        return problems
    }

    /// Every nāqiṣ root-form the lexicon records, and every word the service gives for it.
    ///
    /// Used by: the sweeps below.
    private func everyNaqisWord() -> [(label: String, word: String)] {
        var words: [(String, String)] = []
        for root in lexicon.roots where root.verbType.group == .naqis {
            for form in root.recordedForms {
                for shape in ChartShape.all {
                    for slot in shape.tense.slots {
                        guard let word = service.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot) else { continue }
                        words.append(("\(root.key) \(form) \(shape) \(slot)", word))
                    }
                }
            }
        }
        return words
    }

    /// Clean Arabic, as the JS test's character class has it: U+0621 to U+0655, and the dagger alif
    /// (U+0670), in NFC, with no template digit left in it.
    ///
    /// Used by: everyCellIsCleanArabic, everyDerivedNounIsCleanArabic.
    private func isClean(_ word: String) -> Bool {
        let arabic = word.unicodeScalars.allSatisfy { (0x0621...0x0655).contains($0.value) || $0.value == 0x0670 }
        return arabic && scalars(word) == scalars(Templates.norm(word))
    }

    // MARK: From smoke.mjs

    @Test func theRamaWordsAreWhatTheEngineBuilds() throws {
        #expect(smokeWords.count == 8)
        let wrong = try problems(smokeWords)
        #expect(wrong.isEmpty, "\(wrong)")
    }

    @Test func derivedNouns() throws {
        #expect(smokeNouns.count == 11)
        for (letters, form, type, want) in smokeNouns {
            let got = service.derivedNoun(try root(letters), form: form, type: type)
            #expect(scalars(got) == scalars(Templates.norm(want)), "\(letters) \(form) \(type): got \(got ?? "nil")")
        }
    }

    /// Form VIII's tāʾ would assimilate into دعو's dāl (اِدَّعَى), and no engine writes that, so every
    /// noun is declined. A fāʾ that doesn't assimilate still answers.
    @Test func formVIIIDeclinesWhereTheTaaWouldAssimilate() throws {
        for type in DerivedNounType.inTheWebEngines {
            #expect(service.derivedNoun(try root("دعو"), form: .viii, type: type) == nil, "\(type)")
        }
        #expect(service.derivedNoun(try root("قضي"), form: .viii, type: .ismFail) != nil)
    }

    /// Every derived noun of a nāqiṣ root is clean NFC Arabic with no template digit.
    @Test func everyDerivedNounIsCleanArabic() {
        var unclean: [String] = []
        for root in lexicon.roots where root.verbType.group == .naqis {
            for form in root.recordedForms {
                for type in DerivedNounType.inTheWebEngines {
                    guard let noun = service.derivedNoun(root, form: form, type: type) else { continue }
                    if !isClean(noun) { unclean.append("\(root.key) \(form) \(type): \(noun)") }
                }
            }
        }
        #expect(unclean.isEmpty, "\(unclean.prefix(5))")
    }

    /// Both nāqiṣ types make an ism fāʿil somewhere.
    @Test func eachTypeProducesAnIsmFail() {
        for type in VerbTypeGroup.naqis.verbTypes {
            let some = lexicon.roots.contains { root in
                root.verbType == type && root.recordedForms.contains { service.derivedNoun(root, form: $0, type: .ismFail) != nil }
            }
            #expect(some, "\(type)")
        }
    }

    @Test func theMazidChartsAreWhatTheEngineBuilds() throws {
        #expect(charts.count == 4)
        for chart in charts {
            let table = service.fullTable(ConjugationSpec(root: try root(chart.root), form: chart.form, shape: chart.shape)) ?? [:]
            let wrong = chart.shape.tense.slots.filter { scalars(table[$0]) != scalars(chart.words[$0].map(Templates.norm)) }
            #expect(wrong.isEmpty, "\(chart.label): \(wrong.map { "\($0) got \(table[$0] ?? "nil") want \(chart.words[$0] ?? "nil")" })")
        }
    }

    /// The rule that turns دعو's lām into a yāʾ in the mazīd does not reach Form I.
    @Test func formIKeepsTheWawLam() throws {
        let wrong = try problems(controlWords)
        #expect(wrong.isEmpty, "\(wrong)")
    }

    @Test func aKasraAynMazidTakesTheNasbFatha() throws {
        let wrong = try problems(nasbWords)
        #expect(wrong.isEmpty, "\(wrong)")
    }

    /// A fatḥa-ʿayn mazīd ends in an alif maqṣūra, which takes no ḥaraka.
    @Test func aFathaAynMazidsNasbIsItsRaf() throws {
        let nasb = try word("رضي", .vi, mudariMalumNasb, .p3ms)
        let raf = try word("رضي", .vi, mudariMalumRaf, .p3ms)
        #expect(nasb != nil)
        #expect(scalars(nasb) == scalars(raf))
    }

    @Test func theJazmAndTheCommandDropTheLam() throws {
        #expect(jazmAndAmrWords.count == 6)
        let wrong = try problems(jazmAndAmrWords)
        #expect(wrong.isEmpty, "\(wrong)")
    }

    /// Form VII is lāzim and has no passive.
    @Test func formVIIHasNoPassivePast() throws {
        #expect(service.fullTable(ConjugationSpec(root: try root("قضي"), form: .vii, shape: madiMajhul)) == nil)
    }

    /// Every form the lexicon records for a nāqiṣ root has words, except دعو VIII, whose tāʾ would
    /// assimilate.
    @Test func everyRecordedFormConjugatesButOne() {
        var empty: [String] = []
        for root in lexicon.roots where root.verbType.group == .naqis {
            for form in root.recordedForms {
                let any = ChartShape.all.contains { service.fullTable(ConjugationSpec(root: root, form: form, shape: $0)) != nil }
                if !any { empty.append("\(root.key) \(form.rawValue)") }
            }
        }
        #expect(empty == ["دعو VIII"])
    }

    @Test func everyCellIsCleanArabic() {
        let words = everyNaqisWord()
        #expect(!words.isEmpty)
        let unclean = words.filter { !isClean($0.word) }
        #expect(unclean.isEmpty, "\(unclean.prefix(5))")
    }

    /// Seating a word the engine made changes nothing: the engine already ran the pass. أدي's hamza
    /// is the one it moves (يُؤَدِّي).
    @Test func everyWordIsAlreadySeated() {
        let unseated = everyNaqisWord().filter { scalars(HamzaSeating.seatHamzas($0.word)) != scalars($0.word) }
        #expect(unseated.isEmpty, "\(unseated.prefix(5))")
    }

    /// A wāw root goes to the one nāqiṣ engine through its group, and comes back with a full alif.
    @Test func aWawRootRoutesThroughItsGroup() throws {
        #expect(scalars(try word("دعو", .i, madiMalum, .p3ms)) == scalars(Templates.norm("دَعَا")))
    }

    // MARK: The weak lām and the ending

    @Test func theHarakaBeforeTheWeakLetterDecidesTheSukun() throws {
        let wrong = try problems(sukunWords)
        #expect(wrong.isEmpty, "\(wrong)")
    }

    // MARK: The recorded decisions

    /// 2mp ends in a bare mīm in every nāqiṣ past: رَمَيْتُم, not رَمَيْتُمْ.
    @Test func everyPast2mpEndsInABareMim() {
        var checked = 0
        for root in lexicon.roots where root.verbType.group == .naqis {
            for form in root.recordedForms {
                for past in [madiMalum, madiMajhul] {
                    guard let word = service.conjugate(ConjugationSpec(root: root, form: form, shape: past), slot: .p2mp) else { continue }
                    #expect(word.unicodeScalars.last == "م", "\(root.key) \(form) \(past.voice): \(word)")
                    checked += 1
                }
            }
        }
        #expect(checked > 0)
    }

    /// دعو in Form VIII is declined whole: the 118 cells of a verb with an object, its three nouns
    /// and its citation, as docs/KNOWN_CONJUGATION_ERRORS.md counts them per root.
    @Test func daaInFormVIIIIsDeclinedWhole() throws {
        let daa = try root("دعو")
        #expect(daa.forms[.viii]?.isTransitive == true)
        let cells = ChartShape.all.flatMap { shape in shape.tense.slots.map { (shape, $0) } }
        #expect(cells.count == 118)
        #expect(cells.allSatisfy { service.conjugate(ConjugationSpec(root: daa, form: .viii, shape: $0), slot: $1) == nil })
        #expect(DerivedNounType.inTheWebEngines.allSatisfy { service.derivedNoun(daa, form: .viii, type: $0) == nil })
        #expect(service.citation(daa, form: .viii) == nil)
    }
}
