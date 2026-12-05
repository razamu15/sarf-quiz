// The match-the-meaning question is the JS's (Fixtures/from-meaning-questions.json), handed the JS's random numbers.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

// CHOICE: private to this file, so no other builder's tests depend on it.
/// The JS's random numbers, handed out in the order it used them. Each is a
/// whole number below 2^32 that the JS read as a fraction of 2^32; moved to the
/// top of a UInt64, it makes `randomElement` pick the index the JS picked.
///
/// Used by: FromMeaningQuestionParityTests.
private struct JSRandomNumbers: RandomSource {
    let numbers: [UInt32]
    /// How many numbers have been handed out, so a test can see they all were.
    private(set) var used = 0
    /// Set when the Swift asks for more numbers than the JS used.
    private(set) var ranOut = false

    init(_ numbers: [UInt32]) {
        self.numbers = numbers
    }

    mutating func next() -> UInt64 {
        guard used < numbers.count else {
            ranOut = true
            return 1
        }
        defer { used += 1 }
        return UInt64(numbers[used]) << 32
    }
}

@Suite("Match-the-meaning questions match the JS")
struct FromMeaningQuestionParityTests {
    /// from-meaning-questions.json as `web-prototype/tools/dump-from-meaning-questions.mjs`
    /// writes it.
    ///
    /// Used by: init, and every test below.
    private struct Dump: Decodable {
        let rootsHash: String
        let plans: [PlanDraws]
    }

    /// One plan and the words drawn from it. Used by: Dump.
    private struct PlanDraws: Decodable {
        let name: String
        let plan: DumpedPlan
        let draws: [Draw]
    }

    /// One draw: the numbers the draw used, the word it drew, the numbers the
    /// builder used, and the question it made, null when it made none.
    /// Used by: PlanDraws.
    private struct Draw: Decodable {
        let draw: [UInt32]
        let drawn: Drawn
        let build: [UInt32]
        let question: JSQuestion?
    }

    /// The drawn word, under the JS's names. Used by: Draw.
    private struct Drawn: Decodable {
        let rootKey: String
        let formId: VerbForm
        let tense: Tense
        let voice: Voice
        let mood: Mood?
        let slot: PronounSlot
        let word: String
    }

    /// The JS question: its identity, prompt, response and feedback. Used by: Draw.
    private struct JSQuestion: Decodable {
        let identity: Identity
        let prompt: JSPrompt
        let response: JSResponse
        let feedback: JSFeedback
    }

    /// `wordSpecOf()` as the JS writes it. Used by: JSQuestion.
    private struct Identity: Decodable {
        let rootKey: String
        let formId: VerbForm
        let verbType: VerbType
        let bab: Bab?
        let tense: Tense
        let voice: Voice
        let mood: Mood?
        let slot: PronounSlot
    }

    /// `meaningPrompt()`: the ask, the reading and the root's letters. Used by: JSQuestion.
    private struct JSPrompt: Decodable {
        let kind: String
        let ask: String
        let meaning: String
        let radicals: [String]
    }

    /// `singleCorrect()`: the options in the JS's shuffled order, and the right
    /// one's value key. Used by: JSQuestion.
    private struct JSResponse: Decodable {
        let mode: String
        let options: [JSOption]
        let correct: [String]
    }

    /// An option as the JS shows it: `ar` is the word behind its particle,
    /// `valueKey` the bare word. Used by: JSResponse.
    private struct JSOption: Decodable, Hashable {
        let ar: String
        let en: String
        let valueKey: String
    }

    /// `feedbackOf()`. Used by: JSQuestion.
    private struct JSFeedback: Decodable {
        let meaning: String
        let explanation: String
    }

    /// The one field read from golden-corpus.json. Used by: theDumpIsOfTheBundledLexicon.
    private struct CorpusHash: Decodable {
        let rootsHash: String
    }

    private let dump: Dump
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        dump = try JSONDecoder().decode(Dump.self, from: try Fixture.data(named: "from-meaning-questions.json"))
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The dump was made from the lexicon this package reads. Checked first, so
    /// an edited lexicon fails here and not as a hundred wrong questions.
    @Test func theDumpIsOfTheBundledLexicon() throws {
        // ACCEPTED TRADE-OFF: SarfCore makes no hash public, so this reads its
        // bundle from beside this one, where SwiftPM writes every package's
        // resources. A move of SwiftPM's build folder fails here, loudly.
        let sarfCoreBundle = try #require(Bundle(url: Bundle.module.bundleURL
            .deletingLastPathComponent().appending(path: "SarfCore_SarfCore.bundle")),
            "SarfCore's resources are not beside this test bundle")
        let corpusURL = try #require(sarfCoreBundle.url(forResource: "golden-corpus", withExtension: "json"))
        let corpus = try JSONDecoder().decode(CorpusHash.self, from: try Data(contentsOf: corpusURL))
        #expect(dump.rootsHash == corpus.rootsHash,
                "stale: regenerate with node web-prototype/tools/dump-from-meaning-questions.mjs")
    }

    /// The first-open plan and the widest standard plan, as the meaning quiz:
    /// sound verbs in forms I, II and X. Every draw made a question.
    @Test func theDumpHoldsTheFirstOpenAndTheWidestPlan() {
        let plans = dump.plans.map(\.plan.quizPlan)
        #expect(plans == [
            QuizPlan(quizType: .fromMeaning, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                     forms: [.i, .ii, .x], verbTypes: [.salim], length: .fixed(10)),
            QuizPlan(quizType: .fromMeaning, tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul],
                     moods: [.raf, .nasb, .jazm], forms: [.i, .ii, .x], verbTypes: [.salim], length: .fixed(10)),
        ])
        #expect(dump.plans.map(\.draws.count) == [60, 60])
        #expect(dump.plans.allSatisfy { $0.draws.allSatisfy { $0.question != nil } })
    }

    /// Each drawn word, handed to the maker with the numbers the JS builder
    /// used, gives the JS's question: its reading, its right word and every
    /// option with its particle. The options are compared as a set, because
    /// the two shuffles differ.
    @Test func eachDrawnWordGivesTheJSQuestion() throws {
        for planDraws in dump.plans {
            let pool = WordPool(plan: planDraws.plan.quizPlan, lexicon: lexicon, conjugation: conjugation)
            for (index, draw) in planDraws.draws.enumerated() {
                let label = Comment(rawValue: "\(planDraws.name) #\(index): \(draw.drawn.word)")
                let drawn = try drawnWord(draw.drawn)
                #expect(drawn.word == draw.drawn.word, label)
                var random = JSRandomNumbers(draw.build)
                let question = fromMeaningQuestion(about: drawn, in: pool, using: &random)
                #expect(!random.ranOut, "\(label.rawValue): the maker asked for more random numbers than the JS used")
                #expect(random.used == draw.build.count,
                        "\(label.rawValue): the maker asked for fewer random numbers than the JS used")
                try expect(question, isTheJS: draw.question, label)
            }
        }
    }

    // CHOICE: the entry is replayed as well as the maker, so a break between
    // the draw and the maker, such as a fresh source, fails here.
    /// The entry, handed every number the JS used for the draw and the
    /// question, draws the JS's word and asks the JS's question about it.
    @Test func theEntryDrawsTheJSWordAndAsksTheJSQuestion() throws {
        for planDraws in dump.plans {
            let pool = WordPool(plan: planDraws.plan.quizPlan, lexicon: lexicon, conjugation: conjugation)
            for (index, draw) in planDraws.draws.enumerated() {
                let label = Comment(rawValue: "\(planDraws.name) #\(index): \(draw.drawn.word)")
                var random = JSRandomNumbers(draw.draw + draw.build)
                let question = fromMeaningQuestion(from: pool, using: &random)
                #expect(!random.ranOut, "\(label.rawValue): the entry asked for more random numbers than the JS used")
                #expect(random.used == draw.draw.count + draw.build.count,
                        "\(label.rawValue): the entry asked for fewer random numbers than the JS used")
                #expect(question?.wordSpec == (try drawnWord(draw.drawn)).wordSpec, label)
                try expect(question, isTheJS: draw.question, label)
            }
        }
    }

    /// The dumped word as a `DrawnWord`, its root from the bundled lexicon and
    /// its word from the service.
    ///
    /// Used by: the tests above.
    private func drawnWord(_ drawn: Drawn) throws -> DrawnWord {
        let root = try #require(lexicon.root(forKey: drawn.rootKey), "no root \(drawn.rootKey)")
        let shape = try #require(ChartShape(tense: drawn.tense, voice: drawn.voice, mood: drawn.mood))
        let spec = ConjugationSpec(root: root, form: drawn.formId, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: drawn.slot), "\(drawn.rootKey): no word")
        return DrawnWord(conjugationSpec: spec, slot: drawn.slot, word: word)
    }

    /// The Swift question against the JS one, field by field, under the JS's
    /// names. Nil only where the JS made none.
    ///
    /// Used by: the tests above.
    private func expect(_ question: Question?, isTheJS js: JSQuestion?, _ label: Comment) throws {
        guard let js else {
            #expect(question == nil, label)
            return
        }
        let question = try #require(question, label)
        #expect(question.category == .fromMeaning, label)

        let identity = js.identity
        #expect(question.wordSpec.rootKey == identity.rootKey, label)
        #expect(question.wordSpec.form == identity.formId, label)
        #expect(question.wordSpec.verbType == identity.verbType, label)
        #expect(question.wordSpec.bab == identity.bab, label)
        #expect(question.wordSpec.shape == ChartShape(tense: identity.tense, voice: identity.voice,
                                                      mood: identity.mood), label)
        #expect(question.wordSpec.slot == identity.slot, label)

        #expect(js.prompt.kind == "meaning", label)
        #expect(question.prompt == .meaning(reading: js.prompt.meaning), label)
        #expect(question.ask == js.prompt.ask, label)

        #expect(js.response.mode == "choice", label)
        guard case .choice(let selectionRule, let options) = question.response else {
            Issue.record("\(label.rawValue): not a choice response")
            return
        }
        #expect(selectionRule == .one, label)
        // The JS shows a governed option as its particle, a space and the word.
        let shown = Set(options.map { option -> JSOption in
            guard case .word(let word) = option.key else { return JSOption(ar: "", en: "", valueKey: "") }
            return JSOption(ar: option.governingParticle.map { "\($0) \(word)" } ?? word, en: "", valueKey: word)
        })
        #expect(shown == Set(js.response.options), label)
        #expect(options.count == js.response.options.count, label)
        #expect(options.filter(\.isCorrect).map(\.key) == js.response.correct.map { OptionKey.word($0) }, label)

        #expect(question.feedback.readings == [js.feedback.meaning], label)
        // The JS writes maʿlūm as مَعْلُوم; the glossary writes مَعْرُوف, as every chip does.
        #expect(question.feedback.sentence(for: question.category)
                    == js.feedback.explanation.replacingOccurrences(of: "مَعْلُوم", with: "مَعْرُوف"), label)
    }
}
