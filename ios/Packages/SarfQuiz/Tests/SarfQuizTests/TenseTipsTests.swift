// The Tense row's tips on real words: one test for each kind of mistake, read through the public lookup.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Tense tips")
struct TenseTipsTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    // MARK: Two tenses right

    /// تَعَلَّمُوا is past هُمْ and command أَنْتُمْ; picking present gets the
    /// past-and-command tip of Forms V and VI, which names the form's own ت.
    @Test func aWordThePastAndCommandSpellGetsItsTip() throws {
        let card = try card("علم", .v, .madi, .malum, nil, .p3mp)
        #expect(word(of: card) == "تَعَلَّمُوا")
        #expect(try tenseTip(card, picked: .mudari) == .tenseMadiAndAmrAlikeInFormVOrVI)
    }

    /// قُلْنَ is past هُنَّ and command أَنْتُنَّ; picking present gets the
    /// past-and-command tip of the other forms.
    @Test func aFormIWordThePastAndCommandSpellGetsItsTip() throws {
        let card = try card("قول", .i, .madi, .malum, nil, .p3fp)
        #expect(word(of: card) == "قُلْنَ")
        #expect(try tenseTip(card, picked: .mudari) == .tenseMadiAndAmrAlike)
    }

    /// أُكْتِبَ is past majhūl هُوَ and present manṣūb أَنَا; picking command gets
    /// the past-and-present tip.
    @Test func aWordThePastAndPresentSpellGetsItsTip() throws {
        let card = try card("كتب", .iv, .madi, .majhul, nil, .p3ms)
        #expect(word(of: card) == "أُكْتِبَ")
        #expect(try tenseTip(card, picked: .amr) == .tenseMadiAndMudariAlike)
    }

    // MARK: The past and the present

    /// نَصَرَ picked present and يَنْصُرُ picked past get the prefix tip: the ن of
    /// نَصَرَ is a root letter.
    @Test func formsIToIIIGetThePrefixTip() throws {
        let nasara = try card("نصر", .i, .madi, .malum, nil, .p3ms)
        #expect(word(of: nasara) == "نَصَرَ")
        #expect(try tenseTip(nasara, picked: .mudari) == .tensePrefixInFront)
        #expect(try tenseTip(try card("نصر", .i, .mudari, .malum, .raf, .p3ms), picked: .madi) == .tensePrefixInFront)
        #expect(try tenseTip(try card("كتب", .ii, .madi, .malum, nil, .p3ms), picked: .mudari) == .tensePrefixInFront)
    }

    /// أَكْتَبَ picked present, تَعَلَّمَ picked present and اِنْكَسَرَ picked present
    /// each get the tip for what their form puts in front.
    @Test func formsIVToXGetWhatTheirFormPutsInFront() throws {
        let aktaba = try card("كتب", .iv, .madi, .malum, nil, .p3ms)
        #expect(word(of: aktaba) == "أَكْتَبَ")
        #expect(try tenseTip(aktaba, picked: .mudari) == .tenseFormIVHamza)
        let taallama = try card("علم", .v, .madi, .malum, nil, .p3ms)
        #expect(word(of: taallama) == "تَعَلَّمَ")
        #expect(try tenseTip(taallama, picked: .mudari) == .tenseFormVOrVITa)
        let inkasara = try card("كسر", .vii, .madi, .malum, nil, .p3ms)
        #expect(word(of: inkasara) == "اِنْكَسَرَ")
        #expect(try tenseTip(inkasara, picked: .mudari) == .tenseHamzatAlWasl)
    }

    // MARK: The past and the command

    /// اُكْتُبْ picked past and كَتَبَ picked command get the majzūm-vowels tip;
    /// تَعَلَّمْ picked past gets the Forms V and VI ending tip.
    @Test func thePastAndCommandMixedUpGetTheEndingTips() throws {
        let uktub = try card("كتب", .i, .amr, .malum, nil, .p2ms)
        #expect(word(of: uktub) == "اُكْتُبْ")
        #expect(try tenseTip(uktub, picked: .madi) == .tenseAmrKeepsMajzumVowels)
        #expect(try tenseTip(try card("كتب", .i, .madi, .malum, nil, .p3ms), picked: .amr) == .tenseAmrKeepsMajzumVowels)
        let taallam = try card("علم", .v, .amr, .malum, nil, .p2ms)
        #expect(word(of: taallam) == "تَعَلَّمْ")
        #expect(try tenseTip(taallam, picked: .madi) == .tenseFormVOrVIEnding)
    }

    // MARK: The present and the command

    /// تَكْتُبْ picked command gets the kept-prefix tip; أَكْتِبْ picked present
    /// gets Form IV's; تَعَلَّمْ picked present gets Forms V and VI's.
    @Test func thePresentAndCommandMixedUpGetThePrefixTips() throws {
        let taktub = try card("كتب", .i, .mudari, .malum, .jazm, .p2ms)
        #expect(word(of: taktub) == "تَكْتُبْ")
        #expect(try tenseTip(taktub, picked: .amr) == .tensePrefixKeptInJazm)
        let aktib = try card("كتب", .iv, .amr, .malum, nil, .p2ms)
        #expect(word(of: aktib) == "أَكْتِبْ")
        #expect(try tenseTip(aktib, picked: .mudari) == .tenseFormIVAmr)
        let taallam = try card("علم", .v, .amr, .malum, nil, .p2ms)
        #expect(try tenseTip(taallam, picked: .mudari) == .tenseFormVOrVIAmr)
    }

    // MARK: Cards

    /// The card for this root's word in this cell, in a quiz of every tense,
    /// voice and mood of Forms I, II, IV, V and VII, from a seeded source.
    private func card(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                      _ slot: PronounSlot) throws -> Question {
        let plan = QuizPlan(
            quizType: .identify, tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul],
            moods: [.raf, .nasb, .jazm], forms: [.i, .ii, .iv, .v, .vii],
            verbTypes: [.salim, .mudaaf, .naqisWaw, .naqisYa], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        let live: [ParseAxisRule]? = switch Relevance(of: pool, droppedForSession: []) {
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

    /// The Tense row's tip, the tense picked as given and every other row right,
    /// through both public calls, which must agree.
    private func tenseTip(_ card: Question, picked tense: Tense) throws -> Tip? {
        let rows = try #require(parseRows(of: card), "a parse card's response is its rows")
        let picks = rightPicks(for: rows).merging([.tense: [.tense(tense)]]) { _, new in new }
        let answer = grade(card, .parse(picked: picks), answeredAt: Date(timeIntervalSince1970: 0))
        let confusion = try #require(Confusion.all(in: answer).first { $0.category == .tense }, "the Tense row was missed")
        let tip = Tip.answering(confusion, in: card)
        #expect(Tip.forEachMissedRow(of: answer).map(\.tip) == (tip.map { [$0] } ?? []))
        return tip
    }
}
