// A māḍī's voice missed: its first vowel by form, and the hollow, doubled and defective words that read otherwise.
//
// Expected tips are web-prototype/js/tips/tips.js's on the same cards (smoke.mjs).

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

/// The past and present of Forms I and VIII, both voices, rafʿ. Used by: the tests below.
private let formsIAndVIII = QuizPlan(
    quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf], forms: [.i, .viii],
    verbTypes: [.salim], length: .fixed(10))

/// Form I's past, both voices, in the sound, hollow, doubled and defective verbs. Used by: the tests below.
private let formIPasts = QuizPlan(
    quizType: .identify, tenses: [.madi], voices: [.malum, .majhul], moods: [.raf], forms: [.i],
    verbTypes: [.salim, .ajwafWaw, .ajwafYa, .mudaaf, .naqisYa], length: .fixed(10))

@Suite("The past's first vowel's tip, by form")
struct TipPastOpeningVowelTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// اِنْتَظَرَ (Form VIII) answered majhūl gets the Forms VII–X tip, in the
    /// owner's words, and not the fatḥa one. كتب has no Form VIII passive here, so
    /// the word is نظر's.
    @Test func aFormVIIIPastAnsweredMajhulGetsTheFormsVIIToXTip() throws {
        let intazara = try card("نظر", .viii, .malum, .p3ms, in: formsIAndVIII)
        #expect(intazara.prompt == .word(text: "اِنْتَظَرَ", gloss: try gloss("نظر", .viii)))
        #expect(try voiceTips(intazara, picked: .majhul) == ["forms-vii-to-x-past-opens-on-a-kasra"])
        let row = try #require(TriggeredTip.all.first { $0.tip.id == "forms-vii-to-x-past-opens-on-a-kasra" })
        #expect(row.category == .voice)
        #expect(row.tip.english
            == "In Forms VII–X the first vowel decides: a maʿlūm māḍī opens on a kasra, its majhūl on a ḍamma.")
        #expect(row.tip.arabicExample == "اِكْتَتَبَ · اُكْتُتِبَ")
    }

    /// كَتَبَ (Form I) answered majhūl still gets the fatḥa tip.
    @Test func formIStillGetsTheFathaTip() throws {
        let kataba = try card("كتب", .i, .malum, .p3ms, in: formsIAndVIII)
        #expect(kataba.prompt == .word(text: "كَتَبَ", gloss: try gloss("كتب", .i)))
        #expect(try voiceTips(kataba, picked: .majhul) == ["malum-madi-opens-on-a-fatha"])
    }

    /// اُنْتُظِرَ answered maʿrūf gets the majhūl māḍī's tip, which is true in Form
    /// VIII: a ḍamma first and a kasra before the last.
    @Test func aFormVIIIPassiveAnsweredMalumGetsTheMajhulPastsTip() throws {
        let untuzira = try card("نظر", .viii, .majhul, .p3ms, in: formsIAndVIII)
        #expect(untuzira.prompt == .word(text: "اُنْتُظِرَ", gloss: try gloss("نظر", .viii)))
        #expect(try voiceTips(untuzira, picked: .malum) == ["majhul-madi-first-and-last"])
    }

    /// زُرْتِ · زِرْتِ, answered the wrong way round, get the hollow tip, in the owner's
    /// words; بِعْتَ, spelled alike in both voices, gets the collapse tip instead.
    @Test func aHollowPastSpelledApartGetsTheHollowTip() throws {
        let zurti = try card("زور", .i, .malum, .p2fs, in: formIPasts)
        let zirti = try card("زور", .i, .majhul, .p2fs, in: formIPasts)
        #expect(zurti.prompt == .word(text: "زُرْتِ", gloss: try gloss("زور", .i)))
        #expect(zirti.prompt == .word(text: "زِرْتِ", gloss: try gloss("زور", .i)))
        #expect(try voiceTips(zurti, picked: .majhul) == ["hollow-past-first-vowel-decides"])
        #expect(try voiceTips(zirti, picked: .malum) == ["hollow-past-first-vowel-decides"])
        #expect(try voiceTips(try card("بيع", .i, .malum, .p2ms, in: formIPasts), picked: .majhul)
            == ["voice-collapses-in-writing"])
        let row = try #require(TriggeredTip.all.first { $0.tip.id == "hollow-past-first-vowel-decides" })
        #expect(row.category == .voice)
        #expect(row.tip.english == "In a hollow verb the first vowel decides: the majhūl opens on a kasra, the maʿlūm "
            + "on a fatḥa or a ḍamma.")
        #expect(row.tip.arabicExample == "قَالَ · قِيلَ")
    }

    /// حَبَّ · حُبَّ, answered the wrong way round, get the doubled tip, in the owner's
    /// words; حُبِبْتُ, unfolded, keeps the majhūl past's tip.
    @Test func aMergedDoubledPastGetsTheDoubledTip() throws {
        let habba = try card("حبب", .i, .malum, .p3ms, in: formIPasts)
        let hubba = try card("حبب", .i, .majhul, .p3ms, in: formIPasts)
        let hubibtu = try card("حبب", .i, .majhul, .p1s, in: formIPasts)
        #expect(habba.prompt == .word(text: "حَبَّ", gloss: try gloss("حبب", .i)))
        #expect(hubba.prompt == .word(text: "حُبَّ", gloss: try gloss("حبب", .i)))
        #expect(hubibtu.prompt == .word(text: "حُبِبْتُ", gloss: try gloss("حبب", .i)))
        #expect(try voiceTips(habba, picked: .majhul) == ["doubled-past-damma-is-the-one-sign"])
        #expect(try voiceTips(hubba, picked: .malum) == ["doubled-past-damma-is-the-one-sign"])
        #expect(try voiceTips(hubibtu, picked: .malum) == ["majhul-madi-first-and-last"])
        let row = try #require(TriggeredTip.all.first { $0.tip.id == "doubled-past-damma-is-the-one-sign" })
        #expect(row.category == .voice)
        #expect(row.tip.english == "In a doubled verb the kasra hides in the shadda, so the ḍamma on the first letter "
            + "is the majhūl's one sign.")
        #expect(row.tip.arabicExample == "مَدَّ · مُدَّ")
    }

    /// كُتِبَ answered maʿrūf still gets the majhūl past's tip; رُمُوا · رَمَوْا, a
    /// defective plural, get no voice tip either way round.
    @Test func aSoundPastKeepsItsTipAndADefectivePluralGetsNone() throws {
        let kutiba = try card("كتب", .i, .majhul, .p3ms, in: formIPasts)
        #expect(kutiba.prompt == .word(text: "كُتِبَ", gloss: try gloss("كتب", .i)))
        #expect(try voiceTips(kutiba, picked: .malum) == ["majhul-madi-first-and-last"])
        let rumu = try card("رمي", .i, .majhul, .p3mp, in: formIPasts)
        #expect(rumu.prompt == .word(text: "رُمُوا", gloss: try gloss("رمي", .i)))
        #expect(try voiceTips(rumu, picked: .malum).isEmpty)
        #expect(try voiceTips(try card("رمي", .i, .malum, .p3mp, in: formIPasts), picked: .majhul).isEmpty)
    }

    // MARK: Building the cards

    /// The root's gloss in this form. Used by: the tests above.
    private func gloss(_ key: String, _ form: VerbForm) throws -> String {
        try #require(lexicon.root(forKey: key)?.forms[form]?.gloss)
    }

    /// The card the maker builds for the root's past in this form, voice and slot,
    /// asking the plan's live rows, from a seeded source.
    ///
    /// Used by: the tests above.
    private func card(_ key: String, _ form: VerbForm, _ voice: Voice, _ slot: PronounSlot,
                      in plan: QuizPlan) throws -> Question {
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        let live: [ParseAxisRule]? = switch Relevance(of: pool, droppedForSession: []) {
        case .parseCard(let live, _): live
        case .questionKinds:          nil
        }
        let root = try #require(lexicon.root(forKey: key))
        let shape = try #require(ChartShape(tense: .madi, voice: voice, mood: nil))
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: slot), "\(key) \(form.rawValue) has no such word")
        var random = SeededRandomSource(seed: 0)
        return parseQuestion(asking: try #require(live, "a parse plan asks a parse card"),
                             about: DrawnWord(conjugationSpec: spec, slot: slot, word: word), in: pool, using: &random)
    }

    /// Every tip the Voice row gets, picked as given and the other rows right.
    ///
    /// Used by: the tests above.
    private func voiceTips(_ card: Question, picked voice: Voice) throws -> [String] {
        guard case .parse(let rows) = card.response else {
            Issue.record("a parse card's response is its rows")
            return []
        }
        var picks = rightPicks(for: rows)
        picks[.voice] = [.voice(voice)]
        let answer = grade(card, .parse(picked: picks), answeredAt: Date(timeIntervalSince1970: 0))
        let confusion = try #require(Confusion.all(in: answer).first { $0.category == .voice })
        return Tip.fitting(confusion, in: card).map(\.id)
    }
}
