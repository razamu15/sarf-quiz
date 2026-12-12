// The mithāl engine, through the service. The first tests are the mithāl ones
// from the JS smoke test (test/smoke.mjs: the three mithāl classify checks, the
// وجل, وصل and وجه present words, the mithāl rows of `weakDerivedCases`, the يءس
// block, and the mithāl part of the checks over every weak noun and every
// generated word), typed there by hand and ported unchanged. The rest pin the
// rules the stems were written for and the recorded decision in
// docs/KNOWN_CONJUGATION_ERRORS.md, with the words the JS engine gives, which
// the corpus holds.
//
// CHOICE: smoke.mjs's "mithāl is playable" check is not repeated here:
// AppModelTests has it.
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

private let amr = shape(.amr, .malum, nil)

/// One word, typed by hand.
///
/// Used by: smokeWords, the yaisa words, the commands, and problems.
private struct Case {
    let root: String
    let form: VerbForm
    let shape: ChartShape
    let slot: PronounSlot
    let word: String
}

/// The mithāl words of smoke.mjs: the wāw kept or dropped in the Form I present.
///
/// Used by: theWawDropsForAKasraOnTheAyn.
private let smokeWords: [Case] = [
    Case(root: "وجل", form: .i, shape: shape(.mudari, .malum, .raf), slot: .p3ms, word: "يَوْجَلُ"),    // bāb ia keeps its wāw
    Case(root: "وجل", form: .i, shape: shape(.mudari, .malum, .jazm), slot: .p2ms, word: "تَوْجَلْ"),   // لَا تَوْجَلْ (15:53)
    Case(root: "وصل", form: .i, shape: shape(.mudari, .malum, .raf), slot: .p3ms, word: "يَصِلُ"),     // bāb ai drops it
    Case(root: "وجه", form: .i, shape: shape(.mudari, .malum, .raf), slot: .p3ms, word: "يَوْجُهُ"),    // bāb uu keeps it
]

/// The mithāl rows of smoke.mjs's `weakDerivedCases`: fatḥa keeps the fāʾ, ḍamma
/// writes it و, kasra writes it ي.
///
/// Used by: derivedNouns.
private let smokeNouns: [(root: String, form: VerbForm, type: DerivedNounType, word: String)] = [
    ("وصل", .i, .ismFail, "وَاصِل"),
    ("وصل", .i, .ismMaful, "مَوْصُول"),       // fatḥa + wāw stays a consonant
    ("وصل", .iv, .ismFail, "مُوصِل"),         // ḍamma + wāw is a long vowel
    ("وصل", .iv, .masdar, "إِيصَال"),         // kasra writes it ي
    ("وصل", .viii, .ismFail, "مُتَّصِل"),     // the fāʾ is gone into the tāʾ
    ("وصل", .viii, .masdar, "اِتِّصَال"),
    ("يقن", .iv, .ismFail, "مُوقِن"),         // a yāʾ fāʾ written as a wāw
    ("يقن", .x, .ismFail, "مُسْتَيْقِن"),     // but after a fatḥa it is a yāʾ
    ("يقن", .x, .masdar, "اِسْتِيقَان"),
    ("يمن", .i, .ismMaful, "مَيْمُون"),
]

/// يءس is a mithāl root and a hamzated one, so its hamza is seated here: smoke.mjs's
/// يءس block.
///
/// Used by: yaisaSeatsItsHamza.
private let yaisaWords: [Case] = [
    Case(root: "يءس", form: .i, shape: shape(.madi, .malum, nil), slot: .p3ms, word: "يَئِسَ"),
    Case(root: "يءس", form: .i, shape: shape(.madi, .malum, nil), slot: .p1s, word: "يَئِسْتُ"),
    // The present's yāʾ is a consonant after the fatḥa, so the hamza reads a sukūn
    // in front of it and takes its own fatḥa's alif.
    Case(root: "يءس", form: .i, shape: shape(.mudari, .malum, .raf), slot: .p3ms, word: "يَيْأَسُ"),
]

/// The Form I commands, one for each way the opening is decided.
///
/// Used by: theCommandDecidesTheOpeningAndTheFaaTogether.
private let commands: [Case] = [
    // The wāw dropped, so the word opens on the ʿayn's vowel.
    Case(root: "وعد", form: .i, shape: amr, slot: .p2ms, word: "عِدْ"),
    Case(root: "ورث", form: .i, shape: amr, slot: .p2ms, word: "رِثْ"),
    Case(root: "وضع", form: .i, shape: amr, slot: .p2ms, word: "ضَعْ"),
    Case(root: "وسع", form: .i, shape: amr, slot: .p2ms, word: "سَعْ"),
    // A ḍamma on the waṣl: the fāʾ is a long ū, whatever the root has.
    Case(root: "وجه", form: .i, shape: amr, slot: .p2ms, word: "اُوجُهْ"),
    Case(root: "يقظ", form: .i, shape: amr, slot: .p2ms, word: "اُوقُظْ"),
    // A kasra on the waṣl: the fāʾ is a long ī, whatever the root has.
    Case(root: "يقن", form: .i, shape: amr, slot: .p2ms, word: "اِيقَنْ"),
    Case(root: "وجل", form: .i, shape: amr, slot: .p2ms, word: "اِيجَلْ"),
    Case(root: "يمن", form: .i, shape: amr, slot: .p2ms, word: "اِيمَنْ"),
]

/// The mazīd commands: Form IV's own hamza, Form VIII's shadda, and the forms
/// that open on their own prefix or a vowel.
///
/// Used by: theMazidCommands.
private let mazidCommands: [Case] = [
    Case(root: "وعد", form: .iv, shape: amr, slot: .p2ms, word: "أَوْعِدْ"),          // a fatḥa in front: the root's letter
    Case(root: "يقن", form: .iv, shape: amr, slot: .p2ms, word: "أَيْقِنْ"),
    Case(root: "وصل", form: .viii, shape: amr, slot: .p2ms, word: "اِتَّصِلْ"),        // a shadda can't open a word
    Case(root: "وضع", form: .viii, shape: amr, slot: .p2ms, word: "اِتَّضِعْ"),
    Case(root: "وعد", form: .viii, shape: amr, slot: .p2ms, word: "اِتَّعِدْ"),
    Case(root: "وجب", form: .x, shape: amr, slot: .p2ms, word: "اِسْتَوْجِبْ"),       // the form's own prefix opens it
    Case(root: "يقن", form: .x, shape: amr, slot: .p2ms, word: "اِسْتَيْقِنْ"),
    Case(root: "وصل", form: .ii, shape: amr, slot: .p2ms, word: "وَصِّلْ"),            // a vowel on the fāʾ: nothing to prop
    Case(root: "وعد", form: .iii, shape: amr, slot: .p2ms, word: "وَاعِدْ"),
    Case(root: "وعد", form: .v, shape: amr, slot: .p2ms, word: "تَوَعَّدْ"),
    Case(root: "وعد", form: .vi, shape: amr, slot: .p2ms, word: "تَوَاعَدْ"),
]

/// A ḍamma in front of the fāʾ, from the template rather than a prefix: the wāw
/// is written for both verb types, and loses its sukūn.
///
/// Used by: aDammaInFrontWritesTheFaaAsWaw.
private let dammaWords: [Case] = [
    Case(root: "وصل", form: .i, shape: shape(.mudari, .majhul, .raf), slot: .p3ms, word: "يُوصَلُ"),
    Case(root: "وعد", form: .iv, shape: shape(.madi, .majhul, nil), slot: .p3ms, word: "أُوعِدَ"),
    Case(root: "يقن", form: .iv, shape: shape(.madi, .majhul, nil), slot: .p3ms, word: "أُوقِنَ"),
    Case(root: "وجب", form: .x, shape: shape(.madi, .majhul, nil), slot: .p3ms, word: "اُسْتُوجِبَ"),
]

@Suite("Mithāl engine")
struct MithalEngineTests {
    let service: ConjugationService
    let lexicon: LexiconService

    /// CHOICE: withEngine, not load(), so these test this engine even if the
    /// switch to it is undone.
    init() throws {
        let corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        service = try ConjugationService.withEngine(MithalConjugator(), for: .mithal, corpus: corpus)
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

    /// Every mithāl root-form, and every chart of it the service builds.
    ///
    /// Used by: everyWordIsAlreadySeated, noWordCarriesTemplateResidue.
    private func everyChartWord() -> [String] {
        var words: [String] = []
        for root in lexicon.roots where root.verbType.group == .mithal {
            for form in root.recordedForms {
                for shape in ChartShape.all {
                    let table = service.fullTable(ConjugationSpec(root: root, form: form, shape: shape)) ?? [:]
                    words.append(contentsOf: table.values)
                }
            }
        }
        return words
    }

    /// A root built here, for a case the lexicon doesn't have.
    ///
    /// Used by: aWawiBabIaRootThatDoesNotSayHasNoPresent, formVIIOpensOnItsOwnPrefix,
    /// formIWithoutABabHasNoActiveWord, theLongVowelsAreUnmarkedAfterNorm.
    private func madeUp(_ letters: String, _ type: VerbType, _ form: VerbForm, bab: Bab?, faaDrops: Bool?) -> Root {
        let scalars = Array(letters.unicodeScalars)
        let usage = RootForm(bab: bab, isTransitive: true, masdar: nil, faaDrops: faaDrops, meanings: [], english: nil)
        return Root(radicals: Radicals(fa: scalars[0], ayn: scalars[1], lam: scalars[2]), verbType: type, forms: [form: usage])
    }

    // MARK: From smoke.mjs

    /// A weak fāʾ makes a root mithāl, even with a hamza beside it. The hamza of
    /// ي ء س is the bare one, as the lexicon stores it.
    @Test func classifyingAMithalRoot() {
        #expect(LexiconService.classify(Radicals(fa: "و", ayn: "ع", lam: "د")) == .mithalWaw)
        #expect(LexiconService.classify(Radicals(fa: "ي", ayn: "ق", lam: "ن")) == .mithalYa)
        #expect(LexiconService.classify(Radicals(fa: "ي", ayn: "\u{0621}", lam: "س")) == .mithalYa)
    }

    @Test func theWawDropsForAKasraOnTheAyn() throws {
        #expect(smokeWords.count == 4)
        let wrong = try problems(smokeWords)
        #expect(wrong.isEmpty, "\(wrong)")
    }

    @Test func derivedNouns() throws {
        #expect(smokeNouns.count == 10)
        for c in smokeNouns {
            let got = service.derivedNoun(try root(c.root), form: c.form, type: c.type)
            #expect(scalars(got) == scalars(Templates.norm(c.word)), "\(c.root) \(c.form) \(c.type): \(got ?? "nil")")
        }
    }

    /// The words, and the noun: يَائِس.
    @Test func yaisaSeatsItsHamza() throws {
        let wrong = try problems(yaisaWords)
        #expect(wrong.isEmpty, "\(wrong)")
        let noun = service.derivedNoun(try root("يءس"), form: .i, type: .ismFail)
        #expect(scalars(noun) == scalars(Templates.norm("يَائِس")))
    }

    /// No 1, 2 or 3 left from a template, nothing outside NFC, and nothing but
    /// Arabic letters and marks (U+0621 to U+0670, and U+0655).
    @Test func everyDerivedNounIsCleanArabic() {
        var checked = 0
        var unclean: [String] = []
        for root in lexicon.roots where root.verbType.group == .mithal {
            for form in root.recordedForms {
                for type in DerivedNounType.inTheWebEngines {
                    guard let noun = service.derivedNoun(root, form: form, type: type) else { continue }
                    checked += 1
                    let arabic = noun.unicodeScalars.allSatisfy { (0x621...0x670).contains($0.value) || $0.value == 0x655 }
                    if scalars(noun) != scalars(Templates.norm(noun)) || !arabic { unclean.append("\(root.key) \(form) \(type): \(noun)") }
                }
            }
        }
        #expect(checked == 269)
        #expect(unclean.isEmpty, "\(unclean.prefix(5))")
    }

    @Test func bothVerbTypesBuildAnIsmFail() {
        for type in VerbTypeGroup.mithal.verbTypes {
            let builds = lexicon.roots.contains { root in
                root.verbType == type && root.recordedForms.contains { service.derivedNoun(root, form: $0, type: .ismFail) != nil }
            }
            #expect(builds, "\(type)")
        }
    }

    /// Seating a seated word changes nothing, so a word the pass would still
    /// change is a word built without it. smoke.mjs asks this of every engine's
    /// words; this is the mithāl part of it.
    @Test func everyWordIsAlreadySeated() {
        let words = everyChartWord()
        let unseated = words.filter { scalars(Templates.norm(HamzaSeating.seatHamzas($0))) != scalars(Templates.norm($0)) }
        #expect(words.count == 9_864)
        #expect(unseated.isEmpty, "\(unseated.prefix(5))")
    }

    // MARK: The rules the stems were written for

    /// Bāb ia's wāw drops or stays as the root says: وَسِعَ يَسَعُ, وَجِلَ يَوْجَلُ.
    @Test func babIaFollowsTheRootsFaaDrops() throws {
        let present = shape(.mudari, .malum, .raf)
        #expect(try root("وسع").forms[.i]?.faaDrops == true)
        #expect(scalars(try word("وسع", .i, present, .p3ms)) == scalars(Templates.norm("يَسَعُ")))
        #expect(try root("وجل").forms[.i]?.faaDrops == false)
        #expect(scalars(try word("وجل", .i, present, .p3ms)) == scalars(Templates.norm("يَوْجَلُ")))
    }

    /// A wāwī bāb ia root that doesn't say whether its wāw drops has no present
    /// and no command. Its past needs no answer: وَجِلَ.
    @Test func aWawiBabIaRootThatDoesNotSayHasNoPresent() {
        let unsaid = madeUp("وجل", .mithalWaw, .i, bab: .ia, faaDrops: nil)
        func word(_ shape: ChartShape) -> String? {
            service.conjugate(ConjugationSpec(root: unsaid, form: .i, shape: shape), slot: shape.tense == .amr ? .p2ms : .p3ms)
        }
        #expect(word(shape(.mudari, .malum, .raf)) == nil)
        #expect(word(amr) == nil)
        #expect(scalars(word(shape(.madi, .malum, nil))) == scalars(Templates.norm("وَجِلَ")))
        #expect(scalars(word(shape(.mudari, .majhul, .raf))) == scalars(Templates.norm("يُوجَلُ")))
    }

    /// Form I maʿlūm is refused without a bāb, never defaulted. The majhūl needs
    /// none: وُعِدَ يُوعَدُ.
    @Test func formIWithoutABabHasNoActiveWord() {
        for type in VerbTypeGroup.mithal.verbTypes {
            let noBab = madeUp(type == .mithalWaw ? "وعد" : "يقن", type, .i, bab: nil, faaDrops: nil)
            func word(_ shape: ChartShape) -> String? {
                service.conjugate(ConjugationSpec(root: noBab, form: .i, shape: shape), slot: shape.tense == .amr ? .p2ms : .p3ms)
            }
            #expect(word(shape(.madi, .malum, nil)) == nil, "\(type)")
            #expect(word(shape(.mudari, .malum, .raf)) == nil, "\(type)")
            #expect(word(amr) == nil, "\(type)")
            #expect(word(shape(.madi, .majhul, nil)) != nil, "\(type)")
            #expect(word(shape(.mudari, .majhul, .raf)) != nil, "\(type)")
        }
    }

    /// A sākin yāʾ after a fatḥa is a consonant and keeps its sukūn; after the
    /// command's kasra it is a long vowel and loses it. One stem gives both.
    @Test func theHarakaInFrontDecidesTheSukun() throws {
        #expect(scalars(try word("يقن", .i, shape(.mudari, .malum, .raf), .p3ms)) == scalars(Templates.norm("يَيْقَنُ")))
        #expect(scalars(try word("يقن", .i, amr, .p2ms)) == scalars(Templates.norm("اِيقَنْ")))
    }

    /// The yāʾī present majhūl writes the fāʾ as a wāw after the prefix's ḍamma;
    /// the past majhūl, with a vowel on the fāʾ, keeps the yāʾ.
    @Test func theYaiPresentPassiveWritesAWaw() throws {
        #expect(scalars(try word("يمن", .i, shape(.mudari, .majhul, .raf), .p3ms)) == scalars(Templates.norm("يُومَنُ")))
        #expect(scalars(try word("يمن", .i, shape(.madi, .majhul, nil), .p3ms)) == scalars(Templates.norm("يُمِنَ")))
    }

    @Test func aDammaInFrontWritesTheFaaAsWaw() throws {
        let wrong = try problems(dammaWords)
        #expect(wrong.isEmpty, "\(wrong)")
    }

    @Test func theCommandDecidesTheOpeningAndTheFaaTogether() throws {
        #expect(commands.count == 9)
        let wrong = try problems(commands)
        #expect(wrong.isEmpty, "\(wrong)")
    }

    @Test func theMazidCommands() throws {
        #expect(mazidCommands.count == 11)
        let wrong = try problems(mazidCommands)
        #expect(wrong.isEmpty, "\(wrong)")
    }

    /// No mithāl root in the lexicon takes Form VII, so this one is built here. The
    /// form opens on its own prefix, and the fāʾ further in is left alone.
    @Test func formVIIOpensOnItsOwnPrefix() {
        let inwaada = madeUp("وعد", .mithalWaw, .vii, bab: nil, faaDrops: nil)
        let words: [(ChartShape, PronounSlot, String)] = [
            (shape(.madi, .malum, nil), .p3ms, "اِنْوَعَدَ"),
            (shape(.mudari, .malum, .raf), .p3ms, "يَنْوَعِدُ"),
            (amr, .p2ms, "اِنْوَعِدْ"),
        ]
        for (shape, slot, want) in words {
            let got = service.conjugate(ConjugationSpec(root: inwaada, form: .vii, shape: shape), slot: slot)
            #expect(scalars(got) == scalars(Templates.norm(want)), "\(shape)")
        }
    }

    /// The long vowels are unmarked after norm, which puts a doubled letter's
    /// shadda after its vowel, so a sākin ي behind it keeps its sukūn: وُعِّيْتُ,
    /// the JS engine's word. No mithāl root has a ي lām, so this one is made up.
    @Test func theLongVowelsAreUnmarkedAfterNorm() {
        let made = madeUp("وعي", .mithalWaw, .ii, bab: nil, faaDrops: nil)
        let got = service.conjugate(ConjugationSpec(root: made, form: .ii, shape: shape(.madi, .majhul, nil)), slot: .p1s)
        #expect(scalars(got) == scalars(Templates.norm("وُعِّيْتُ")))
    }

    /// No 1, 2 or 3 left over from a template.
    @Test func noWordCarriesTemplateResidue() {
        let leftover = everyChartWord().filter { $0.unicodeScalars.contains { "123".unicodeScalars.contains($0) } }
        #expect(leftover.isEmpty, "\(leftover.prefix(5))")
    }

    // MARK: The recorded decision

    /// Form V's māḍī majhūl keeps the wāw: تُوُعِّدَ, تُوُقِّعَ, where libqutrub
    /// deletes it. Every cell the decision covers: the 14 of each mithāl root
    /// whose Form V has a passive. The doc counts 28, for وقع and وعد; وجه's
    /// Form V has a passive too now.
    @Test func formVMajhulKeepsTheWaw() throws {
        let passive = shape(.madi, .majhul, nil)
        #expect(scalars(try word("وعد", .v, passive, .p3ms)) == scalars(Templates.norm("تُوُعِّدَ")))
        #expect(scalars(try word("وقع", .v, passive, .p3ms)) == scalars(Templates.norm("تُوُقِّعَ")))
        var roots: [String] = []
        var cells = 0
        for root in lexicon.roots where root.verbType.group == .mithal && root.forms[.v] != nil {
            let table = service.fullTable(ConjugationSpec(root: root, form: .v, shape: passive)) ?? [:]
            if !table.isEmpty { roots.append(root.key) }
            // Each word keeps the fāʾ: tāʾ, ḍamma, then the root's own letter.
            let kept = table.values.filter { Array($0.unicodeScalars.prefix(3)) == ["ت", Mark.damma, root.radicals.fa] }
            cells += kept.count
        }
        #expect(roots == ["وقع", "وجه", "وعد"])
        #expect(cells == 42)
    }
}
