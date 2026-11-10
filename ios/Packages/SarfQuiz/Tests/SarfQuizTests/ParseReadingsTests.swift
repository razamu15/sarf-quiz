// The readings a parse card's sheet lists, for chosen words: every reading the card grades right, the drawn cell's first.
//
// The drawn cell's reading is what web-prototype/js/quiz/builders/parse.js gives; the others are the English of the
// cells its right chips name, from MeaningService.

import SarfCore
import Testing
@testable import SarfQuiz

/// A parse plan with these chips and verbs.
///
/// Used by: the plans below.
private func parsePlan(tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>, forms: Set<VerbForm>,
                       verbTypes: Set<VerbType>) -> QuizPlan {
    QuizPlan(quizType: .identify, tenses: tenses, voices: voices, moods: moods, forms: forms,
             verbTypes: verbTypes, length: .fixed(10))
}

/// Practice's first-open plan. Used by: the tests below.
private let firstOpen = parsePlan(tenses: [.madi, .mudari], voices: [.malum], moods: [.raf], forms: [.i, .ii, .x],
                                  verbTypes: [.salim])
/// Every chart there is, on sound verbs. Used by: the tests below.
private let everyChart = parsePlan(tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul],
                                   moods: [.raf, .nasb, .jazm], forms: [.i, .ii, .x], verbTypes: [.salim])
/// Doubled verbs, both voices. Used by: the tests below.
private let doubledBothVoices = parsePlan(tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf],
                                          forms: [.i, .iii], verbTypes: [.mudaaf])
/// Doubled verbs, maʿrūf alone, so the Voice row is retired. Used by: the tests below.
private let doubledActiveOnly = parsePlan(tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                                          forms: [.i, .iii], verbTypes: [.mudaaf])

@Suite("The readings on a parse card's sheet")
struct ParseReadingsTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The word the service writes for this cell, as a drawn word. Used by: the tests below.
    private func drawn(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                       _ slot: PronounSlot) throws -> DrawnWord {
        let root = try #require(lexicon.root(forKey: key), "\(key) is not in the lexicon")
        let shape = try #require(ChartShape(tense: tense, voice: voice, mood: mood))
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: slot), "\(key) \(form.rawValue) has no such word")
        return DrawnWord(conjugationSpec: spec, slot: slot, word: word)
    }

    /// The readings of the card the plan's live rows make for this word.
    /// Used by: the tests below.
    private func readings(of drawn: DrawnWord, in plan: QuizPlan) throws -> [String] {
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        guard case .parseCard(let live, _) = Relevance(of: pool, droppedForSession: []) else {
            Issue.record("a parse plan's relevance is a parse card's")
            return []
        }
        var random = SeededRandomSource(seed: 0)
        let rows = live.map { $0.row(for: drawn, in: pool, using: &random) }
        return parseReadings(of: drawn, rows: rows, in: pool)
    }

    /// تَنْصُرُ is she and you (m): two readings, by the doer.
    @Test func tansuruReadsAsBothDoers() throws {
        let tansuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        #expect(try readings(of: tansuru, in: firstOpen) == ["she helps / will help", "you (m) help / will help"])
    }

    /// The drawn cell's reading leads, then the others in chart order: drawn as
    /// you (m), تَنْصُرُ reads you first.
    @Test func theDrawnCellsReadingComesFirst() throws {
        let tansuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p2ms)
        #expect(try readings(of: tansuru, in: firstOpen) == ["you (m) help / will help", "she helps / will help"])
    }

    /// يَكْتُبَا is manṣūb and majzūm: two readings, by the iʿrāb.
    @Test func yaktubaReadsAsBothMoods() throws {
        let yaktuba = try drawn("كتب", .i, .mudari, .malum, .nasb, .p3md)
        #expect(try readings(of: yaktuba, in: everyChart)
            == ["they two (m) will not write", "they two (m) did not write"])
    }

    /// يُرَادُّ is both voices: two readings, by the voice.
    @Test func yuradduReadsAsBothVoices() throws {
        let yuraddu = try drawn("ردد", .iii, .mudari, .malum, .raf, .p3ms)
        #expect(try readings(of: yuraddu, in: doubledBothVoices)
            == ["he gives back / will give back", "he is being given back / will be given back"])
    }

    /// A row the card doesn't ask keeps the drawn word's value: with one voice
    /// in the pool, يُرَادُّ reads in its own voice alone.
    @Test func aRowTheCardDoesNotAskAddsNoReading() throws {
        let yuraddu = try drawn("ردد", .iii, .mudari, .malum, .raf, .p3ms)
        #expect(try readings(of: yuraddu, in: doubledActiveOnly) == ["he gives back / will give back"])
    }

    /// A card with no rows reads the drawn cell alone.
    @Test func noRowsReadTheDrawnCellAlone() throws {
        let tansuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        let pool = WordPool(plan: firstOpen, lexicon: lexicon, conjugation: conjugation)
        #expect(parseReadings(of: tansuru, rows: [], in: pool) == ["she helps / will help"])
    }

    /// تَنْصُرَا, manṣūb, collapses the doer three ways and the iʿrāb two: six
    /// readings, each once, the drawn one first.
    @Test func tansuraReadsEveryCellItsChipsName() throws {
        let tansura = try drawn("نصر", .i, .mudari, .malum, .nasb, .p2md)
        #expect(try readings(of: tansura, in: everyChart) == [
            "you two (m) will not help",
            "they two (f) will not help", "you two (f) will not help",
            "they two (f) did not help", "you two (m) did not help", "you two (f) did not help",
        ])
    }

    /// A past dual collapses too: فُتِحْتُمَا is you two (m) and you two (f).
    @Test func aPastDualReadsAsBothDoers() throws {
        let futihtuma = try drawn("فتح", .i, .madi, .majhul, nil, .p2md)
        #expect(try readings(of: futihtuma, in: everyChart) == ["you two (m) were opened", "you two (f) were opened"])
    }

    /// FUTURE FIX, mabnī reading: يَنْصُرْنَ drawn from the manṣūb chart reads
    /// "will not help" alone, with no لَنْ on the card, as the JS reads it. This
    /// pins it until the fix.
    @Test func aMabniPresentReadsThroughItsDrawnChartsParticle() throws {
        let yansurna = try drawn("نصر", .i, .mudari, .malum, .nasb, .p3fp)
        #expect(try readings(of: yansurna, in: everyChart) == ["they (f, 3+) will not help"])
    }
}
