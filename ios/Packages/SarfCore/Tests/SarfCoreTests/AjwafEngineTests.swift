// The ajwaf engine, through the service. The first words are the ajwaf ones
// from the JS smoke test (test/smoke.mjs: the قول rows of `cases`, the ajwaf rows
// of `weakDerivedCases`, and the قول and نوم checks on charts and routing),
// typed there independently of the template constants, and ported unchanged.
// The rest pin the recorded decisions in docs/KNOWN_CONJUGATION_ERRORS.md.
//
// CHOICE: the 19 ajwaf rows, plus the قول and نوم checks on charts and routing.
// The voice-axis check is ported as the engine fact under it (خِفْتَ is one word
// in both voices). The check that every word is already seated is not ported:
// see the hamza-seating FUTURE FIX in AjwafConjugator.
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

/// One word, typed by hand.
///
/// Used by: smokeWords and the recorded-decision tests.
private struct Case {
    let root: String
    let form: VerbForm
    let shape: ChartShape
    let slot: PronounSlot
    let word: String
}

/// The قول words of smoke.mjs's `cases`.
///
/// Used by: everyHandTypedWordIsWhatTheEngineBuilds.
private let smokeWords: [Case] = [
    Case(root: "قول", form: .i, shape: shape(.madi, .malum, nil), slot: .p3ms, word: "قَالَ"),
    Case(root: "قول", form: .i, shape: shape(.madi, .malum, nil), slot: .p3fp, word: "قُلْنَ"),
    Case(root: "قول", form: .i, shape: shape(.mudari, .malum, .raf), slot: .p2fs, word: "تَقُولِينَ"),
    Case(root: "قول", form: .i, shape: shape(.amr, .malum, nil), slot: .p2ms, word: "قُلْ"),
    Case(root: "قول", form: .i, shape: shape(.madi, .majhul, nil), slot: .p3ms, word: "قِيلَ"),
    Case(root: "قول", form: .i, shape: shape(.mudari, .majhul, .raf), slot: .p3ms, word: "يُقَالُ"),
    Case(root: "قول", form: .i, shape: shape(.mudari, .malum, .nasb), slot: .p3ms, word: "يَقُولَ"),
    Case(root: "قول", form: .i, shape: shape(.mudari, .malum, .jazm), slot: .p3ms, word: "يَقُلْ"),
    Case(root: "قول", form: .i, shape: shape(.mudari, .majhul, .jazm), slot: .p3ms, word: "يُقَلْ"),
]

/// The ajwaf rows of smoke.mjs's `weakDerivedCases`.
///
/// Used by: derivedNouns.
private let smokeNouns: [(root: String, form: VerbForm, type: DerivedNounType, word: String)] = [
    ("قول", .i, .ismFail, "قَائِل"),
    ("بيع", .i, .ismFail, "بَائِع"),
    ("قول", .i, .ismMaful, "مَقُول"),
    ("بيع", .i, .ismMaful, "مَبِيع"),
    ("خوف", .iv, .ismFail, "مُخِيف"),
    ("خوف", .iv, .masdar, "إِخَافَة"),
    ("بيع", .viii, .ismFail, "مُبْتَاع"),
    ("بيع", .viii, .ismMaful, "مُبْتَاع"),
    ("بيع", .viii, .masdar, "اِبْتِيَاع"),
    ("نوم", .x, .masdar, "اِسْتِنَامَة"),
]

@Suite("Ajwaf engine")
struct AjwafEngineTests {
    let service: ConjugationService
    let lexicon: LexiconService

    init() throws {
        let corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        // CHOICE: withEngine, not load(), so these test this engine even if the
        // switch to it is undone.
        service = try ConjugationService.withEngine(AjwafConjugator(), for: .ajwaf, corpus: corpus)
        lexicon = try LexiconService.load()
    }

    /// A root from the lexicon, by its letters.
    ///
    /// Used by: word and the tests below.
    private func root(_ letters: String) throws -> Root {
        try #require(lexicon.root(forKey: letters), "\(letters)")
    }

    /// One word through the service, from a lexicon root.
    ///
    /// Used by: problems and the tests below.
    private func word(_ letters: String, _ form: VerbForm, _ shape: ChartShape, _ slot: PronounSlot) throws -> String? {
        service.conjugate(ConjugationSpec(root: try root(letters), form: form, shape: shape), slot: slot)
    }

    /// One line for each case the engine doesn't build as typed.
    ///
    /// Used by: the tests below that check hand-typed words.
    private func problems(_ cases: [Case]) throws -> [String] {
        var problems: [String] = []
        for c in cases {
            let got = try word(c.root, c.form, c.shape, c.slot)
            if scalars(got) != scalars(Templates.norm(c.word)) {
                problems.append("\(c.root) \(c.form) \(c.shape) \(c.slot): \(got ?? "nil") ≠ \(c.word)")
            }
        }
        return problems
    }

    // MARK: From smoke.mjs

    @Test func everyHandTypedWordIsWhatTheEngineBuilds() throws {
        #expect(smokeWords.count == 9)
        let wrong = try problems(smokeWords)
        #expect(wrong.isEmpty, "\(wrong)")
    }

    @Test func derivedNouns() throws {
        #expect(smokeNouns.count == 10)
        for noun in smokeNouns {
            let got = service.derivedNoun(try root(noun.root), form: noun.form, type: noun.type)
            #expect(scalars(got) == scalars(Templates.norm(noun.word)), "\(noun.root) \(noun.form) \(noun.type)")
        }
    }

    /// قول in Form I has all nine charts, and the present one has all 14 rows.
    @Test func qaalaHasEveryChartAndEveryRow() throws {
        let qaal = try root("قول")
        let charts = ChartShape.all.filter { service.fullTable(ConjugationSpec(root: qaal, form: .i, shape: $0)) != nil }
        #expect(charts.count == 9)
        #expect(service.fullTable(ConjugationSpec(root: qaal, form: .i, shape: .mudariMalumRaf))?.count == 14)
    }

    /// Both verb types reach the one engine through their group.
    @Test func bothWeakLettersRouteToTheOneEngine() throws {
        #expect(scalars(try word("قول", .i, .madiMalum, .p3ms)) == scalars(Templates.norm("قَالَ")))
        #expect(scalars(try word("نوم", .i, .madiMalum, .p3ms)) == scalars(Templates.norm("نَامَ")))
    }

    // MARK: The recorded decisions

    /// The majhūl māḍī takes a pure kasra, so in ai and aa the mutaḥarrik past is
    /// one word in both voices.
    @Test func theMajhulPastTakesAPureKasra() throws {
        let passive = shape(.madi, .majhul, nil)
        #expect(scalars(try word("خوف", .i, passive, .p1s)) == scalars(Templates.norm("خِفْتُ")))
        #expect(scalars(try word("بيع", .i, passive, .p1s)) == scalars(Templates.norm("بِعْتُ")))
        for letters in ["خوف", "بيع"] {
            #expect(try word(letters, .i, .madiMalum, .p2ms) == word(letters, .i, passive, .p2ms), "\(letters)")
        }
    }

    /// The command of a fatḥa-ʿayn verb keeps its fatḥa: the 8 cells the doc counts.
    @Test func theFathaAynCommandKeepsItsFatha() throws {
        let amr = shape(.amr, .malum, nil)
        let commands: [Case] = [
            Case(root: "نوم", form: .i, shape: amr, slot: .p2ms, word: "نَمْ"),
            Case(root: "نوم", form: .i, shape: amr, slot: .p2fp, word: "نَمْنَ"),
            Case(root: "نيل", form: .i, shape: amr, slot: .p2ms, word: "نَلْ"),
            Case(root: "نيل", form: .i, shape: amr, slot: .p2fp, word: "نَلْنَ"),
            Case(root: "خوف", form: .i, shape: amr, slot: .p2ms, word: "خَفْ"),
            Case(root: "خوف", form: .i, shape: amr, slot: .p2fp, word: "خَفْنَ"),
            Case(root: "هيب", form: .i, shape: amr, slot: .p2ms, word: "هَبْ"),
            Case(root: "هيب", form: .i, shape: amr, slot: .p2fp, word: "هَبْنَ"),
        ]
        let wrong = try problems(commands)
        #expect(wrong.isEmpty, "\(wrong)")
        #expect(try recordedCells(.fathaAynAmr).count == commands.count)
    }

    /// A lām ت meets a tāʾ suffix and the two merge: the 56 cells the doc counts,
    /// and its five examples.
    @Test func aTaaLamMergesWithATaaSuffix() throws {
        let past = ChartShape.madiMalum
        let examples: [Case] = [
            Case(root: "بيت", form: .i, shape: past, slot: .p1s, word: "بِتُّ"),
            Case(root: "موت", form: .i, shape: past, slot: .p1s, word: "مُتُّ"),
            Case(root: "بيت", form: .iv, shape: past, slot: .p1s, word: "أَبَتُّ"),
            Case(root: "موت", form: .iv, shape: past, slot: .p1s, word: "أَمَتُّ"),
            Case(root: "موت", form: .vi, shape: past, slot: .p1s, word: "تَمَاوَتُّ"),
        ]
        let wrong = try problems(examples)
        #expect(wrong.isEmpty, "\(wrong)")

        // Merged, the two are one ت carrying a shadda (مُتُّ); apart, a sākin ت then another (مُتْتُ).
        let merged = try recordedCells(.mergedTaa)
        #expect(merged.count == 56)
        for (label, word) in merged {
            let letters = Array(word)
            #expect(letters.contains { $0.unicodeScalars.first == "ت" && $0.unicodeScalars.contains(Mark.shadda) }, "\(label) \(word)")
            #expect(!zip(letters, letters.dropFirst()).contains { $0.unicodeScalars.elementsEqual(["ت", Mark.sukun]) && $1.unicodeScalars.first == "ت" },
                    "\(label) \(word)")
        }
    }

    /// Every word the decision covers, over every hollow root-form in the lexicon.
    ///
    /// Used by: theFathaAynCommandKeepsItsFatha, aTaaLamMergesWithATaaSuffix.
    private func recordedCells(_ decision: AjwafRecordedDecision) throws -> [(label: String, word: String)] {
        var cells: [(String, String)] = []
        for root in lexicon.roots where root.verbType.group == .ajwaf {
            for form in root.recordedForms {
                for shape in ChartShape.all {
                    for slot in shape.tense.slots where AjwafRecordedDecision.of(root, form, shape, slot) == decision {
                        guard let word = service.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot) else { continue }
                        cells.append(("\(root.key) \(form) \(shape) \(slot)", word))
                    }
                }
            }
        }
        return cells
    }

    // MARK: What the tables answer

    /// Form I's maʿlūm depends on the bāb, and without one there is no word, not a
    /// default. The passive needs none, in either tense.
    @Test func formIWithoutABabHasNoActiveWord() {
        let unrecorded = testRoot("قول", .ajwafWaw, forms: [.i: true], bab: nil)
        for slot in PronounSlot.allCases {
            #expect(service.conjugate(ConjugationSpec(root: unrecorded, form: .i, shape: .madiMalum), slot: slot) == nil, "\(slot)")
            #expect(service.conjugate(ConjugationSpec(root: unrecorded, form: .i, shape: .mudariMalumRaf), slot: slot) == nil, "\(slot)")
        }
        #expect(service.conjugate(ConjugationSpec(root: unrecorded, form: .i, shape: shape(.amr, .malum, nil)), slot: .p2ms) == nil)
        let wrong = passiveProblems(unrecorded)
        #expect(wrong.isEmpty, "\(wrong)")
    }

    /// A bāb the tables have no stems for gives no active word: it is not read as
    /// one of the three they have. The passive is the same as for any bāb.
    @Test func aBabWithNoStemsHasNoActiveWord() {
        for bab in [Bab.ia, .uu, .ii] {
            let sample = testRoot("قول", .ajwafWaw, forms: [.i: true], bab: bab)
            #expect(service.conjugate(ConjugationSpec(root: sample, form: .i, shape: .madiMalum), slot: .p3ms) == nil, "\(bab)")
            #expect(service.conjugate(ConjugationSpec(root: sample, form: .i, shape: .mudariMalumRaf), slot: .p3ms) == nil, "\(bab)")
            let wrong = passiveProblems(sample)
            #expect(wrong.isEmpty, "\(bab): \(wrong)")
        }
    }

    /// One line for each majhūl word of a قول root in Form I, past or present, that
    /// the engine doesn't build as typed. Typed for this port; the corpus agrees.
    ///
    /// Used by: formIWithoutABabHasNoActiveWord, aBabWithNoStemsHasNoActiveWord.
    private func passiveProblems(_ root: Root) -> [String] {
        let typed: [(ChartShape, PronounSlot, String)] = [
            (shape(.madi, .majhul, nil), .p3ms, "قِيلَ"),
            (shape(.madi, .majhul, nil), .p1s, "قِلْتُ"),
            (shape(.mudari, .majhul, .raf), .p3ms, "يُقَالُ"),
            (shape(.mudari, .majhul, .jazm), .p3ms, "يُقَلْ"),
        ]
        return typed.compactMap { shape, slot, expected in
            let got = service.conjugate(ConjugationSpec(root: root, form: .i, shape: shape), slot: slot)
            return scalars(got) == scalars(Templates.norm(expected)) ? nil : "\(shape) \(slot): \(got ?? "nil") ≠ \(expected)"
        }
    }

    /// The three abwāb, past and present. Typed for this port; the corpus agrees.
    @Test func threeAbwabThreeWords() throws {
        let expected: [(String, madi: String, mudari: String)] = [
            ("قول", "قَالَ", "يَقُولُ"),
            ("سير", "سَارَ", "يَسِيرُ"),
            ("خوف", "خَافَ", "يَخَافُ"),
        ]
        for (letters, madi, mudari) in expected {
            #expect(scalars(try word(letters, .i, .madiMalum, .p3ms)) == scalars(Templates.norm(madi)), "\(letters)")
            #expect(scalars(try word(letters, .i, .mudariMalumRaf, .p3ms)) == scalars(Templates.norm(mudari)), "\(letters)")
        }
    }

    /// Form I's command needs no hamza once the ʿayn drops; VII, VIII and X open on
    /// a sukūn and take one, and IV keeps its own. Typed for this port; the corpus
    /// agrees.
    @Test func theCommandsOpening() throws {
        let amr = shape(.amr, .malum, nil)
        let commands: [Case] = [
            Case(root: "سير", form: .i, shape: amr, slot: .p2ms, word: "سِرْ"),
            Case(root: "قوم", form: .iv, shape: amr, slot: .p2ms, word: "أَقِمْ"),
            Case(root: "قود", form: .vii, shape: amr, slot: .p2ms, word: "اِنْقَدْ"),
            Case(root: "بيع", form: .viii, shape: amr, slot: .p2ms, word: "اِبْتَعْ"),
            Case(root: "قوم", form: .x, shape: amr, slot: .p2ms, word: "اِسْتَقِمْ"),
        ]
        let wrong = try problems(commands)
        #expect(wrong.isEmpty, "\(wrong)")
    }

    /// II, III, V and VI never contract: every word is the sālim engine's for the
    /// same letters.
    @Test func theSoundFormsAreTheSalimWords() throws {
        let salim = SalimConjugator()
        var compared = 0
        for root in lexicon.roots where root.verbType.group == .ajwaf {
            for form in root.recordedForms where [VerbForm.ii, .iii, .v, .vi].contains(form) {
                for shape in ChartShape.all {
                    let spec = ConjugationSpec(root: root, form: form, shape: shape)
                    guard service.chartExists(spec) else { continue }
                    for slot in shape.tense.slots {
                        #expect(service.conjugate(spec, slot: slot) == salim.conjugate(spec, slot: slot), "\(root.key) \(form) \(shape) \(slot)")
                        compared += 1
                    }
                }
            }
        }
        #expect(compared > 0)
    }
}
