// The Form row's tips on real words: one test for each kind of mistake, read through the public lookup.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz
@testable import SarfTips

@Suite("Form tips")
struct FormTipsTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    // MARK: Before the grids

    /// يُكْتَبُ is Form I's majhūl muḍāriʿ and Form IV's; picking II gets the
    /// tip that says the two are written alike.
    @Test func aWordTwoFormsSpellGetsTheFormIOrIVTip() throws {
        let card = try card("كتب", .i, .mudari, .majhul, .raf, .p3ms)
        #expect(word(of: card) == "يُكْتَبُ")
        #expect(try formTip(card, picked: .ii) == .named("form-i-or-iv-in-mudari"))
    }

    // MARK: The usual signs

    /// عَلَّمَ picked IV and تَعَلَّمَ picked II get the shadda tip; يُعَلِّمُ gets
    /// the muḍāriʿ's, which looks after the prefix for the ت.
    @Test func formsIIAndVGetTheShaddaTip() throws {
        let allama = try card("علم", .ii, .madi, .malum, nil, .p3ms)
        #expect(word(of: allama) == "عَلَّمَ")
        #expect(try formTip(allama, picked: .iv) == .named("form-ii-or-v"))
        let taallama = try card("علم", .v, .madi, .malum, nil, .p3ms)
        #expect(try formTip(taallama, picked: .ii) == .named("form-ii-or-v"))
        let tuallimu = try card("علم", .ii, .mudari, .malum, .raf, .p2ms)
        #expect(word(of: tuallimu) == "تُعَلِّمُ")
        #expect(try formTip(tuallimu, picked: .v) == .named("form-ii-or-v-in-mudari"))
    }

    /// كَاتَبَ and كُوتِبَ picked I get the alif tip, which names the majhūl's wāw.
    @Test func formIIIGetsTheAlifTip() throws {
        let kutiba = try card("كتب", .iii, .madi, .majhul, nil, .p3ms)
        #expect(word(of: kutiba) == "كُوتِبَ")
        #expect(try formTip(kutiba, picked: .i) == .named("form-iii-or-vi"))
        #expect(try formTip(try card("كتب", .vi, .mudari, .malum, .raf, .p3ms), picked: .iii) == .named("form-iii-or-vi-in-mudari"))
    }

    /// يَكْتُبُ picked IV and يُكْتِبُ picked I get the prefix-vowel tip; أَكْتَبَ
    /// picked I gets the hamza tip.
    @Test func formsIAndIVGetThePrefixOrHamzaTip() throws {
        #expect(try formTip(try card("كتب", .i, .mudari, .malum, .raf, .p3ms), picked: .iv) == .named("form-i-or-iv-in-mudari"))
        #expect(try formTip(try card("كتب", .iv, .mudari, .malum, .raf, .p3ms), picked: .i) == .named("form-i-or-iv-in-mudari"))
        let aktaba = try card("كتب", .iv, .madi, .malum, nil, .p3ms)
        #expect(word(of: aktaba) == "أَكْتَبَ")
        #expect(try formTip(aktaba, picked: .i) == .named("form-iv-hamza-in-front"))
    }

    /// يَنْكَسِرُ picked VIII gets the muḍāriʿ's ن tip; اِنْتَصَرَ picked VII and
    /// اِسْتَمَعَ picked X get the Form VIII tip, since their ن and س are root letters.
    @Test func formsVIIVIIIAndXGetTheirAddedLetters() throws {
        let yankasiru = try card("كسر", .vii, .mudari, .malum, .raf, .p3ms)
        #expect(word(of: yankasiru) == "يَنْكَسِرُ")
        #expect(try formTip(yankasiru, picked: .viii) == .named("form-vii-in-mudari"))
        let intasara = try card("نصر", .viii, .madi, .malum, nil, .p3ms)
        #expect(word(of: intasara) == "اِنْتَصَرَ")
        #expect(try formTip(intasara, picked: .vii) == .named("form-viii"))
        let istamaa = try card("سمع", .viii, .madi, .malum, nil, .p3ms)
        #expect(word(of: istamaa) == "اِسْتَمَعَ")
        #expect(try formTip(istamaa, picked: .x) == .named("form-viii"))
        #expect(try formTip(try card("كتب", .x, .amr, .malum, nil, .p2ms), picked: .viii) == .named("form-x"))
    }

    /// اُكْتُبْ picked IV gets the amr's Form I tip, which says the hamzat al-waṣl is
    /// no added letter.
    @Test func formIInTheAmrGetsTheHamzatAlWaslTip() throws {
        let uktub = try card("كتب", .i, .amr, .malum, nil, .p2ms)
        #expect(word(of: uktub) == "اُكْتُبْ")
        #expect(try formTip(uktub, picked: .iv) == .named("form-i-in-amr"))
    }

    // MARK: Where a verb type hides or changes the sign

    /// قَالَ picked III gets the hollow Form I tip; قَاوَلَ picked I and يُقَاوِلُ
    /// picked IV get the hollow Form III tips.
    @Test func aHollowVerbGetsItsOwnTips() throws {
        let qala = try card("قول", .i, .madi, .malum, nil, .p3ms)
        #expect(word(of: qala) == "قَالَ")
        #expect(try formTip(qala, picked: .iii) == .named("form-i-hollow"))
        let qawala = try card("قول", .iii, .madi, .malum, nil, .p3ms)
        #expect(word(of: qawala) == "قَاوَلَ")
        #expect(try formTip(qawala, picked: .i) == .named("form-iii-or-vi-hollow"))
        #expect(try formTip(try card("قول", .iii, .mudari, .malum, .raf, .p3ms), picked: .iv)
            == .named("form-iii-or-vi-hollow-in-mudari"))
    }

    /// مَدَّ picked II, مَدَّدَ picked I and مُدَّ (the amr) picked II get the doubled
    /// tip; تَمَدَّدَ keeps the usual Form V tip.
    @Test func aDoubledVerbGetsTheShaddaJoinsTip() throws {
        let madda = try card("مدد", .i, .madi, .malum, nil, .p3ms)
        #expect(word(of: madda) == "مَدَّ")
        #expect(try formTip(madda, picked: .ii) == .named("form-doubled-shadda"))
        #expect(try formTip(try card("مدد", .ii, .madi, .malum, nil, .p3ms), picked: .i) == .named("form-doubled-shadda"))
        let mudda = try card("مدد", .i, .amr, .malum, nil, .p2ms)
        #expect(word(of: mudda) == "مُدَّ")
        #expect(try formTip(mudda, picked: .ii) == .named("form-doubled-shadda"))
        #expect(try formTip(try card("مدد", .v, .madi, .malum, nil, .p3ms), picked: .ii) == .named("form-ii-or-v"))
    }

    /// آخَذَ picked IV gets the tip that Forms III and IV are written alike; آمَنَ
    /// picked III keeps the hamza tip, which its cell shares with أَقْرَأَ.
    @Test func aRootOpeningOnAHamzaGetsTheWrittenAlikeTip() throws {
        let akhadha = try card("ءخذ", .iii, .madi, .malum, nil, .p3ms)
        #expect(word(of: akhadha) == "آخَذَ")
        #expect(try formTip(akhadha, picked: .iv) == .named("form-iii-or-iv-hamza-first"))
        let amana = try card("ءمن", .iv, .madi, .malum, nil, .p3ms)
        #expect(word(of: amana) == "آمَنَ")
        #expect(try formTip(amana, picked: .iii) == .named("form-iv-hamza-in-front"))
    }

    /// اِتَّصَلَ picked VII and يَتَّصِلُ picked V get the assimilated Form VIII tip.
    @Test func anAssimilatedFormVIIIGetsItsOwnTip() throws {
        let ittasala = try card("وصل", .viii, .madi, .malum, nil, .p3ms)
        #expect(word(of: ittasala) == "اِتَّصَلَ")
        #expect(try formTip(ittasala, picked: .vii) == .named("form-viii-assimilated"))
        let yattasilu = try card("وصل", .viii, .mudari, .malum, .raf, .p3ms)
        #expect(word(of: yattasilu) == "يَتَّصِلُ")
        #expect(try formTip(yattasilu, picked: .v) == .named("form-viii-assimilated"))
    }

    /// أُكْتِبَ is also a muḍāriʿ, but its form is IV in both readings, so the
    /// row reads the drawn past's cell.
    @Test func aWordTwoTensesSpellReadsItsOwnTensesCell() throws {
        let ukhtiba = try card("كتب", .iv, .madi, .majhul, nil, .p3ms)
        #expect(word(of: ukhtiba) == "أُكْتِبَ")
        #expect(try formTip(ukhtiba, picked: .i) == .named("form-iv-hamza-in-front"))
    }

    // MARK: Cards

    /// The card for this root's word in this cell, in a quiz of every tense,
    /// voice, mood, form and verb type, from a seeded source.
    private func card(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                      _ slot: PronounSlot) throws -> Question {
        let plan = QuizPlan(
            quizType: .identify, tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul],
            moods: [.raf, .nasb, .jazm], forms: Set(VerbForm.allCases),
            verbTypes: [.salim, .mahmuz, .mudaaf, .mithalWaw, .mithalYa, .ajwafWaw, .ajwafYa, .naqisWaw, .naqisYa],
            derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        let live: [ParseAxisRule]? = switch Relevance(of: pool, droppedForSession: [], doerQuestionStyle: .pronoun) {
        case .parseCard(let live, _): live
        case .questionKinds:          nil
        }
        let root = try #require(lexicon.root(forKey: key))
        let shape = try #require(ChartShape(tense: tense, voice: voice, mood: mood))
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: slot), "\(key) \(form.rawValue) has no such word")
        var random = SeededRandomSource(seed: 0)
        return parseQuestion(asking: try #require(live, "a parse plan asks a parse card"),
                             about: DrawnWord(conjugationSpec: spec, slot: slot, word: word), in: pool, using: &random)
    }

    /// The card's word.
    private func word(of card: Question) -> String? {
        guard case .word(let text, _) = card.prompt else { return nil }
        return text
    }

    /// The Form row's tip, the form picked as given and every other row right,
    /// through both public calls, which must agree.
    private func formTip(_ card: Question, picked form: VerbForm) throws -> Tip? {
        let rows = try #require(parseRows(of: card), "a parse card's response is its rows")
        let picks = rightPicks(for: rows).merging([.form: [.form(form)]]) { _, new in new }
        let answer = grade(card, .parse(picked: picks), answeredAt: Date(timeIntervalSince1970: 0))
        let confusion = try #require(Confusion.all(in: answer).first { $0.category == .form }, "the Form row was missed")
        let tip = Tip.answering(confusion, in: card)
        #expect(Tip.forEachMissedRow(of: answer).map(\.tip) == (tip.map { [$0] } ?? []))
        return tip
    }
}
