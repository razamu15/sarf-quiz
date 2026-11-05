// The mahmūz engine, through the service. The hand-typed words are the mahmūz
// ones from the JS smoke test (test/smoke.mjs, "Mahmūz parity suite"), typed
// there from the paper tables, and ported unchanged, plus one command of a root
// the lexicon doesn't have. Every stem is sālim's, so every word here is really
// a test of where the hamza sat.
//
// Words are compared scalar by scalar, with the expected word in NFC as the JS
// compares it: Swift's `String ==` treats two orders of a letter's marks as equal.

import Foundation
import Testing
@testable import SarfCore

private func scalars(_ text: String?) -> [UInt32]? {
    text.map { $0.unicodeScalars.map(\.value) }
}

private func shape(_ tense: Tense, _ voice: Voice, _ mood: Mood?) -> ChartShape {
    ChartShape(tense: tense, voice: voice, mood: mood)!
}

/// One chart the JS test typed by hand, a word for every slot.
///
/// Used by: charts.
private struct ChartCase {
    let root: String
    let form: VerbForm
    let shape: ChartShape
    let words: [PronounSlot: String]
}

/// One word the JS test typed by hand.
///
/// Used by: mazidWords.
private struct WordCase {
    let root: String
    let form: VerbForm
    let shape: ChartShape
    let slot: PronounSlot
    let word: String
}

/// One root for each place the hamza can be: أخذ (fāʾ), سأل (ʿayn), قرأ (lām).
/// The seating rules are rules about position.
///
/// Used by: MahmuzEngineTests.everyHandTypedChartIsWhatTheEngineBuilds.
private let charts: [ChartCase] = [
    // أخذ: the hamza opens the past, is sākin inside the present, and in the 1s
    // meets the prefix's own hamza, which makes a madd (أَ + ءْ → آ).
    ChartCase(root: "ءخذ", form: .i, shape: shape(.madi, .malum, nil), words: [
        .p3ms: "أَخَذَ", .p3md: "أَخَذَا", .p3mp: "أَخَذُوا",
        .p3fs: "أَخَذَتْ", .p3fd: "أَخَذَتَا", .p3fp: "أَخَذْنَ",
        .p2ms: "أَخَذْتَ", .p2md: "أَخَذْتُمَا", .p2mp: "أَخَذْتُم",
        .p2fs: "أَخَذْتِ", .p2fd: "أَخَذْتُمَا", .p2fp: "أَخَذْتُنَّ",
        .p1s: "أَخَذْتُ", .p1p: "أَخَذْنَا",
    ]),
    ChartCase(root: "ءخذ", form: .i, shape: shape(.mudari, .malum, .raf), words: [
        .p3ms: "يَأْخُذُ", .p3md: "يَأْخُذَانِ", .p3mp: "يَأْخُذُونَ",
        .p3fs: "تَأْخُذُ", .p3fd: "تَأْخُذَانِ", .p3fp: "يَأْخُذْنَ",
        .p2ms: "تَأْخُذُ", .p2md: "تَأْخُذَانِ", .p2mp: "تَأْخُذُونَ",
        .p2fs: "تَأْخُذِينَ", .p2fd: "تَأْخُذَانِ", .p2fp: "تَأْخُذْنَ",
        .p1s: "آخُذُ", .p1p: "نَأْخُذُ",
    ]),
    // A first hamza takes an alif for a ḍamma too.
    ChartCase(root: "ءخذ", form: .i, shape: shape(.madi, .majhul, nil), words: [
        .p3ms: "أُخِذَ", .p3md: "أُخِذَا", .p3mp: "أُخِذُوا",
        .p3fs: "أُخِذَتْ", .p3fd: "أُخِذَتَا", .p3fp: "أُخِذْنَ",
        .p2ms: "أُخِذْتَ", .p2md: "أُخِذْتُمَا", .p2mp: "أُخِذْتُم",
        .p2fs: "أُخِذْتِ", .p2fd: "أُخِذْتُمَا", .p2fp: "أُخِذْتُنَّ",
        .p1s: "أُخِذْتُ", .p1p: "أُخِذْنَا",
    ]),
    // سأل: the sīn is sākin, and a sukūn in front never wins, so the hamza's own
    // fatḥa seats it.
    ChartCase(root: "سءل", form: .i, shape: shape(.mudari, .malum, .raf), words: [
        .p3ms: "يَسْأَلُ", .p3md: "يَسْأَلَانِ", .p3mp: "يَسْأَلُونَ",
        .p3fs: "تَسْأَلُ", .p3fd: "تَسْأَلَانِ", .p3fp: "يَسْأَلْنَ",
        .p2ms: "تَسْأَلُ", .p2md: "تَسْأَلَانِ", .p2mp: "تَسْأَلُونَ",
        .p2fs: "تَسْأَلِينَ", .p2fd: "تَسْأَلَانِ", .p2fp: "تَسْأَلْنَ",
        .p1s: "أَسْأَلُ", .p1p: "نَسْأَلُ",
    ]),
    // Kasra beats the ḍamma in front of it: سُئِلَ, not سُؤِلَ.
    ChartCase(root: "سءل", form: .i, shape: shape(.madi, .majhul, nil), words: [
        .p3ms: "سُئِلَ", .p3md: "سُئِلَا", .p3mp: "سُئِلُوا",
        .p3fs: "سُئِلَتْ", .p3fd: "سُئِلَتَا", .p3fp: "سُئِلْنَ",
        .p2ms: "سُئِلْتَ", .p2md: "سُئِلْتُمَا", .p2mp: "سُئِلْتُم",
        .p2fs: "سُئِلْتِ", .p2fd: "سُئِلْتُمَا", .p2fp: "سُئِلْتُنَّ",
        .p1s: "سُئِلْتُ", .p1p: "سُئِلْنَا",
    ]),
    // قرأ: the ending's own iʿrāb gets no vote, and the dual's alif contracts with
    // the seat. Four seats in one chart: أ، آ، ؤ، ئ.
    ChartCase(root: "قرء", form: .i, shape: shape(.mudari, .malum, .raf), words: [
        .p3ms: "يَقْرَأُ", .p3md: "يَقْرَآنِ", .p3mp: "يَقْرَؤُونَ",
        .p3fs: "تَقْرَأُ", .p3fd: "تَقْرَآنِ", .p3fp: "يَقْرَأْنَ",
        .p2ms: "تَقْرَأُ", .p2md: "تَقْرَآنِ", .p2mp: "تَقْرَؤُونَ",
        .p2fs: "تَقْرَئِينَ", .p2fd: "تَقْرَآنِ", .p2fp: "تَقْرَأْنَ",
        .p1s: "أَقْرَأُ", .p1p: "نَقْرَأُ",
    ]),
    ChartCase(root: "قرء", form: .i, shape: shape(.madi, .majhul, nil), words: [
        .p3ms: "قُرِئَ", .p3md: "قُرِئَا", .p3mp: "قُرِئُوا",
        .p3fs: "قُرِئَتْ", .p3fd: "قُرِئَتَا", .p3fp: "قُرِئْنَ",
        .p2ms: "قُرِئْتَ", .p2md: "قُرِئْتُمَا", .p2mp: "قُرِئْتُم",
        .p2fs: "قُرِئْتِ", .p2fd: "قُرِئْتُمَا", .p2fp: "قُرِئْتُنَّ",
        .p1s: "قُرِئْتُ", .p1p: "قُرِئْنَا",
    ]),
]

/// The mazīd forms, where the form's own hamza meets the root's.
///
/// Used by: MahmuzEngineTests.theMazidForms.
private let mazidWords: [WordCase] = [
    WordCase(root: "ءخذ", form: .iii, shape: shape(.madi, .malum, nil), slot: .p3ms, word: "آخَذَ"),            // ءَ + ا contracts
    WordCase(root: "ءخذ", form: .iii, shape: shape(.mudari, .malum, .raf), slot: .p3ms, word: "يُؤَاخِذُ"),     // the ḍamma in front wins
    WordCase(root: "ءذن", form: .iv, shape: shape(.madi, .malum, nil), slot: .p3ms, word: "آذَنَ"),             // the form's hamza + the root's
    WordCase(root: "ءذن", form: .iv, shape: shape(.madi, .majhul, nil), slot: .p3ms, word: "أُوذِنَ"),
    WordCase(root: "ءذن", form: .ii, shape: shape(.mudari, .malum, .raf), slot: .p3ms, word: "يُؤَذِّنُ"),
    WordCase(root: "ءمن", form: .iv, shape: shape(.mudari, .malum, .raf), slot: .p3ms, word: "يُؤْمِنُ"),
    WordCase(root: "ءمر", form: .vi, shape: shape(.madi, .malum, nil), slot: .p3ms, word: "تَآمَرَ"),
    WordCase(root: "ءمر", form: .x, shape: shape(.madi, .malum, nil), slot: .p3ms, word: "اِسْتَأْمَرَ"),
    WordCase(root: "ءمر", form: .x, shape: shape(.madi, .majhul, nil), slot: .p3ms, word: "اُسْتُؤْمِرَ"),
    WordCase(root: "سءل", form: .vi, shape: shape(.madi, .malum, nil), slot: .p3ms, word: "تَسَاءَلَ"),          // alif, then a hamza seated on alif: bare
    WordCase(root: "قرء", form: .iv, shape: shape(.mudari, .malum, .raf), slot: .p3ms, word: "يُقْرِئُ"),
    WordCase(root: "بدء", form: .viii, shape: shape(.madi, .malum, nil), slot: .p3ms, word: "اِبْتَدَأَ"),
    WordCase(root: "ملء", form: .viii, shape: shape(.mudari, .malum, .raf), slot: .p3ms, word: "يَمْتَلِئُ"),
    WordCase(root: "رءس", form: .v, shape: shape(.madi, .majhul, nil), slot: .p3ms, word: "تُرُئِّسَ"),
]

/// The derived nouns take the same pass.
///
/// Used by: MahmuzEngineTests.derivedNouns.
private let nouns: [(root: String, form: VerbForm, type: DerivedNounType, word: String)] = [
    ("ءخذ", .i, .ismFail, "آخِذ"),        // ءَ + ا again
    ("ءخذ", .i, .ismMaful, "مَأْخُوذ"),
    ("سءل", .i, .ismFail, "سَائِل"),       // kasra beats the long alif in front
    ("سءل", .i, .ismMaful, "مَسْؤُول"),
    ("قرء", .i, .ismFail, "قَارِئ"),
    ("قرء", .i, .ismMaful, "مَقْرُوء"),    // a wāw madd in front: the bare seat
    ("ءذن", .ii, .ismFail, "مُؤَذِّن"),
    ("ءمن", .iv, .ismFail, "مُؤْمِن"),
]

@Suite("Mahmūz engine")
struct MahmuzEngineTests {
    let service: ConjugationService
    let lexicon: LexiconService

    /// CHOICE: the engine is tried through `withEngine`, so these tests run it
    /// whether or not the app has mahmūz switched on.
    init() throws {
        let corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        service = try ConjugationService.withEngine(MahmuzConjugator(), for: .mahmuz, corpus: corpus)
        lexicon = try LexiconService.load()
    }

    private func root(_ letters: String) throws -> Root {
        try #require(lexicon.root(forKey: letters), "\(letters)")
    }

    private func word(_ letters: String, _ form: VerbForm, _ shape: ChartShape, _ slot: PronounSlot) throws -> String? {
        service.conjugate(ConjugationSpec(root: try root(letters), form: form, shape: shape), slot: slot)
    }

    /// Every mahmūz root-form, and every chart of it the service builds.
    ///
    /// Used by: everyWordIsAlreadySeated, noWordCarriesTemplateResidue.
    private func everyChartWord() -> [String] {
        var words: [String] = []
        for root in lexicon.roots where root.verbType.group == .mahmuz {
            for form in root.recordedForms {
                for shape in ChartShape.all {
                    let table = service.fullTable(ConjugationSpec(root: root, form: form, shape: shape)) ?? [:]
                    words.append(contentsOf: table.values)
                }
            }
        }
        return words
    }

    @Test func everyHandTypedChartIsWhatTheEngineBuilds() throws {
        var problems: [String] = []
        for c in charts {
            let table = service.fullTable(ConjugationSpec(root: try root(c.root), form: c.form, shape: c.shape)) ?? [:]
            for slot in c.shape.tense.slots where scalars(table[slot]) != scalars(c.words[slot].map(Templates.norm)) {
                problems.append("\(c.root) \(c.form) \(c.shape) \(slot): \(table[slot] ?? "nil") ≠ \(c.words[slot] ?? "nil")")
            }
        }
        #expect(charts.count == 7)
        #expect(problems.isEmpty, "\(problems)")
    }

    /// The same two-hamza rule as آخُذُ, with a ḍamma lengthening to a wāw.
    @Test func theFirstPersonPresentPassiveIsUkhadhu() throws {
        let got = try word("ءخذ", .i, shape(.mudari, .majhul, .raf), .p1s)
        #expect(scalars(got) == scalars(Templates.norm("أُوخَذُ")))
    }

    /// يَقْرَأُ keeps its alif in every mood because the rāʾ has a fatḥa. If the
    /// ending's own ḥaraka got a vote, the rafʿ would be يَقْرَؤُ.
    @Test func aFinalHamzaReadsOnlyWhatIsBehindIt() throws {
        let moods: [(Mood, String)] = [(.raf, "يَقْرَأُ"), (.nasb, "يَقْرَأَ"), (.jazm, "يَقْرَأْ")]
        for (mood, want) in moods {
            let got = try word("قرء", .i, shape(.mudari, .malum, mood), .p3ms)
            #expect(scalars(got) == scalars(Templates.norm(want)), "\(mood)")
        }
    }

    /// The three verbs whose command drops the hamza, then the control: أذن has
    /// the same pattern and keeps it. Were the drop a rule, أذن would fail.
    @Test func theCommandWhereTheThreePositionsComeApart() throws {
        let commands: [(String, String)] = [
            ("ءخذ", "خُذْ"), ("ءكل", "كُلْ"), ("ءمر", "مُرْ"),
            ("ءذن", "اِئْذَنْ"), ("سءل", "اِسْأَلْ"), ("قرء", "اِقْرَأْ"),
        ]
        for (letters, want) in commands {
            let got = try word(letters, .i, shape(.amr, .malum, nil), .p2ms)
            #expect(scalars(got) == scalars(Templates.norm(want)), "\(letters)")
        }
    }

    /// An au command that keeps its fāʾ hamza opens on a ḍamma, with the hamza on
    /// a wāw after it. Every au root in the lexicon drops its fāʾ, so this is
    /// أَمَلَ يَأْمُلُ, which the lexicon doesn't have; the word is the JS engine's.
    @Test func anAuCommandThatKeepsItsHamzaOpensOnADamma() throws {
        let amala = testRoot("ءمل", .mahmuz, forms: [.i: true], bab: .au)
        let got = service.conjugate(ConjugationSpec(root: amala, form: .i, shape: shape(.amr, .malum, nil)), slot: .p2ms)
        #expect(scalars(got) == scalars(Templates.norm("اُؤْمُلْ")))
    }

    @Test func theMazidForms() throws {
        for c in mazidWords {
            let got = try word(c.root, c.form, c.shape, c.slot)
            #expect(scalars(got) == scalars(Templates.norm(c.word)), "\(c.root) \(c.form) \(c.shape): \(got ?? "nil")")
        }
        #expect(mazidWords.count == 14)
    }

    @Test func derivedNouns() throws {
        for c in nouns {
            let got = service.derivedNoun(try root(c.root), form: c.form, type: c.type)
            #expect(scalars(got) == scalars(Templates.norm(c.word)), "\(c.root) \(c.form) \(c.type): \(got ?? "nil")")
        }
        #expect(nouns.count == 8)
    }

    /// اِتَّخَذَ: the hamza becomes a tāʾ and merges with the form's own. The sālim
    /// stem would give اِئْتَخَذَ, so the chart and its nouns are declined.
    @Test func akhadhaInFormVIIIIsDeclined() throws {
        let akhadha = try root("ءخذ")
        #expect(service.fullTable(ConjugationSpec(root: akhadha, form: .viii, shape: shape(.madi, .malum, nil))) == nil)
        #expect(service.derivedNoun(akhadha, form: .viii, type: .ismFail) == nil)
    }

    /// Seating a seated word changes nothing, so a word the pass would still
    /// change is a word built without it. smoke.mjs asks this of every engine's
    /// words; this is the mahmūz part of it.
    @Test func everyWordIsAlreadySeated() {
        let words = everyChartWord()
        let unseated = words.filter { scalars(Templates.norm(HamzaSeating.seatHamzas($0))) != scalars($0) }
        #expect(words.count == 3_588)
        #expect(unseated.isEmpty, "\(unseated.prefix(5))")
    }

    /// No 1, 2 or 3 left over from a template.
    @Test func noWordCarriesTemplateResidue() {
        let leftover = everyChartWord().filter { $0.unicodeScalars.contains { "123".unicodeScalars.contains($0) } }
        #expect(leftover.isEmpty, "\(leftover.prefix(5))")
    }
}
