// The tips on a row whose readings span two tenses: its own tip, and none that gives one tense's reason.
//
// Expected tips are web-prototype/js/tips/tips.js's on the same cards (smoke.mjs).

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

/// Form IV's past and present, both voices, rafʿ and naṣb: أُكْتِبَ is past
/// majhūl هُوَ and present maʿrūf manṣūb أَنَا. Used by: the tests below.
private let formIVWithNasb = QuizPlan(
    quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb], forms: [.iv],
    verbTypes: [.salim], length: .fixed(10))
/// Form V's past and command, both voices: تَعَلَّمُوا is past هُمْ and the
/// command أَنْتُمْ, both maʿrūf. Used by: the tests below.
private let formVPastAndCommand = QuizPlan(
    quizType: .identify, tenses: [.madi, .amr], voices: [.malum, .majhul], moods: [.raf], forms: [.v],
    verbTypes: [.salim], length: .fixed(10))

@Suite("Tips on a row whose readings span two tenses")
struct TipTwoTenseRowTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// Each row's tip is its own, in the owner's words.
    @Test func eachRowNamingEveryReadingHasATwoTenseTip() {
        let rows = TriggeredTip.all.filter { $0.trigger == .readingsSpanTwoTenses }
        #expect(rows.map(\.tip.id) == [
            "two-tense-voice-row-takes-both", "two-tense-doer-row-takes-both", "two-tense-irab-row-takes-both",
        ])
        #expect(rows.map(\.category) == [.voice, .doer, .mood])
        for tip in rows.map(\.tip) {
            #expect(tip.english
                == "These letters spell a word in another tense too, so this row takes what BOTH readings need.")
            #expect(tip.arabicExample == "أُكْتِبَ · لَنْ أُكْتِبَ")
        }
    }

    /// أُكْتِبَ's Voice row gets its two-tense tip, and no tip of a maʿrūf māḍī,
    /// a majhūl muḍāriʿ or an idghām. The majhūl māḍī's tip is true of it, and stays.
    @Test func theVoiceRowOfUktiba() throws {
        let past = try card("كتب", .iv, .madi, .majhul, nil, .p3ms, in: formIVWithNasb)
        let present = try card("كتب", .iv, .mudari, .malum, .nasb, .p1s, in: formIVWithNasb)
        #expect(try tips(past, .voice, [.voice(.majhul)]) == ["two-tense-voice-row-takes-both"])
        #expect(try tips(past, .voice, [.voice(.malum)])
            == ["two-tense-voice-row-takes-both", "majhul-madi-first-and-last"])
        #expect(try tips(present, .voice, [.voice(.malum)]) == ["two-tense-voice-row-takes-both"])
    }

    /// Its Iʿrāb row gets its two-tense tip, and no tip saying it is mabnī alone
    /// or one ending among several.
    @Test func theIrabRowOfUktiba() throws {
        let past = try card("كتب", .iv, .madi, .majhul, nil, .p3ms, in: formIVWithNasb)
        let present = try card("كتب", .iv, .mudari, .malum, .nasb, .p1s, in: formIVWithNasb)
        #expect(try tips(past, .mood, [.irabState(.nasb)]) == ["two-tense-irab-row-takes-both"])
        #expect(try tips(present, .mood, [.irabState(.mabni)]) == ["two-tense-irab-row-takes-both"])
        #expect(try tips(past, .mood, [.irabState(.nasb), .irabState(.mabni), .irabState(.raf)])
            == ["two-tense-irab-row-takes-both", "raf-keeps-the-nun"])
    }

    /// Its doer row gets its two-tense tip first, then the doer tips.
    @Test func theDoerRowOfUktiba() throws {
        let past = try card("كتب", .iv, .madi, .majhul, nil, .p3ms, in: formIVWithNasb)
        #expect(try tips(past, .doer, [.pronounSlot(.p3ms)]) == [
            "two-tense-doer-row-takes-both", "select-every-matching-pronoun", "read-both-ends-of-the-word",
        ])
    }

    /// تَعَلَّمُوا's Voice row takes maʿrūf alone, both readings agreeing, so it
    /// keeps the maʿrūf māḍī's tip. Its doer row takes هُمْ and أَنْتُمْ, picked هُمْ alone here.
    @Test func aOneChipRowOfATwoTenseWordKeepsItsOneTenseTip() throws {
        let taallamu = try card("علم", .v, .madi, .malum, nil, .p3mp, in: formVPastAndCommand)
        #expect(try tips(taallamu, .voice, [.voice(.majhul)]) == ["malum-madi-opens-on-a-fatha"])
        #expect(try tips(taallamu, .doer, [.pronounSlot(.p3mp)]).first == "two-tense-doer-row-takes-both")
    }

    // MARK: Building the cards

    /// The card the maker builds for this cell, asking the pool's live rows,
    /// from a seeded source.
    ///
    /// Used by: the tests above.
    private func card(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                      _ slot: PronounSlot, in plan: QuizPlan) throws -> Question {
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        let live: [ParseAxisRule]? = switch Relevance(of: pool, droppedForSession: []) {
        case .parseCard(let live, _): live
        case .questionKinds:          nil
        }
        let root = try #require(lexicon.root(forKey: key), "\(key) is not in the lexicon")
        let shape = try #require(ChartShape(tense: tense, voice: voice, mood: mood))
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: slot), "\(key) \(form.rawValue) has no such word")
        var random = SeededRandomSource(seed: 0)
        return parseQuestion(asking: try #require(live, "a parse plan asks a parse card"),
                             about: DrawnWord(conjugationSpec: spec, slot: slot, word: word), in: pool, using: &random)
    }

    /// Every tip one row gets, picked as given and the other rows right.
    ///
    /// Used by: the tests above.
    private func tips(_ card: Question, _ axis: ParseAxis, _ picked: Set<OptionKey>) throws -> [String] {
        guard case .parse(let rows) = card.response else {
            Issue.record("a parse card's response is its rows")
            return []
        }
        var picks = rightPicks(for: rows)
        picks[axis] = picked
        let answer = grade(card, .parse(picked: picks), answeredAt: Date(timeIntervalSince1970: 0))
        let confusion = try #require(Confusion.all(in: answer).first { $0.category == JudgementCategory(axis) })
        return Tip.fitting(confusion, in: card).map(\.id)
    }
}
