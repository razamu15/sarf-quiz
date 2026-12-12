// The write-the-word question the maker asks about each word the JS drew is the JS's (Fixtures/produce-questions.json).

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Write the word matches the JS")
struct ProduceQuestionParityTests {
    /// produce-questions.json as `web-prototype/tools/dump-produce-questions.mjs` writes it.
    /// Used by: init(), which decodes the fixture.
    private struct Dump: Decodable {
        let plans: [DumpedPlanQuestions]
    }

    /// One plan and the questions the JS made from it. Used by: Dump.
    private struct DumpedPlanQuestions: Decodable {
        let name: String
        let plan: DumpedPlan
        let questions: [DumpedQuestion]
    }

    /// One JS question, under the JS's own names. Used by: DumpedPlanQuestions.
    private struct DumpedQuestion: Decodable {
        let quizType: String
        let category: String
        let identity: Identity
        let prompt: SpecPrompt
        let response: InputResponse
        let feedback: DumpedFeedback
    }

    /// The JS word spec: a chart cell's keys, flat. Used by: DumpedQuestion.
    private struct Identity: Decodable {
        let rootKey: String
        let formId: VerbForm
        let verbType: VerbType
        let bab: Bab?
        let tense: Tense
        let voice: Voice
        let mood: Mood?
        let slot: PronounSlot
        let derivedKind: DerivedNounType?
    }

    /// The JS spec prompt, without its chips. Used by: DumpedQuestion.
    private struct SpecPrompt: Decodable {
        let kind: String
        let ask: String
        let radicals: [String]
        let gloss: String
    }

    /// The JS input response: its accepted spellings. Used by: DumpedQuestion.
    private struct InputResponse: Decodable {
        let mode: String
        let accepted: [String]
    }

    /// The JS feedback: one reading, null when there is none, and the sentence.
    /// Used by: DumpedQuestion.
    private struct DumpedFeedback: Decodable {
        let meaning: String?
        let explanation: String
    }

    private let dump: Dump
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        dump = try JSONDecoder().decode(Dump.self, from: try Fixture.data(named: "produce-questions.json"))
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The first-open plan and the widest, as write-the-word quizzes on sound
    /// verbs in forms I, II and X, a hundred questions each, spread over more
    /// than ninety cells, so the twin compares many words and not a few.
    @Test func theDumpHoldsTheTwoPlans() {
        let plans: [String: (tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>)] = [
            "first open": ([.madi, .mudari], [.malum], [.raf]),
            "every tense, both voices, all moods": ([.madi, .mudari, .amr], [.malum, .majhul], [.raf, .nasb, .jazm]),
        ]
        #expect(Set(dump.plans.map(\.name)) == Set(plans.keys))
        for dumped in dump.plans {
            guard let axes = plans[dumped.name] else { continue }
            #expect(dumped.plan.quizPlan == QuizPlan(
                quizType: .produce, tenses: axes.tenses, voices: axes.voices, moods: axes.moods,
                forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.inTheWebPrototype), length: .fixed(10)), "\(dumped.name)")
            #expect(dumped.questions.count == 100, "\(dumped.name)")
            #expect(Set(dumped.questions.map { "\($0.identity)" }).count > 90, "\(dumped.name)")
        }
    }

    /// The maker, handed the word the JS drew, asks the JS's question: the same
    /// cell, the same card, the same one answer, the same sheet.
    @Test func eachQuestionIsTheJSQuestion() throws {
        for dumped in dump.plans {
            let pool = WordPool(plan: dumped.plan.quizPlan, lexicon: lexicon, conjugation: conjugation)
            for js in dumped.questions {
                let cell = js.identity
                let label = Comment(rawValue: "\(dumped.name): \(cell.rootKey) \(cell.formId.rawValue) "
                    + "\(cell.tense) \(cell.voice) \(cell.mood.map(\.rawValue) ?? "-") \(cell.slot.rawValue)")
                let root = try #require(lexicon.root(forKey: cell.rootKey), label)
                let shape = try #require(ChartShape(tense: cell.tense, voice: cell.voice, mood: cell.mood), label)
                let spec = ConjugationSpec(root: root, form: cell.formId, shape: shape)
                let word = try #require(conjugation.conjugate(spec, slot: cell.slot), label)
                let question = produceQuestion(about: DrawnWord(conjugationSpec: spec, slot: cell.slot, word: word),
                                               in: pool)

                #expect(question.quizType.rawValue == js.quizType, label)
                #expect(question.category.rawValue == js.category, label)
                #expect(cell.derivedKind == nil, label)
                #expect(question.wordSpec == WordSpec(root: root, form: cell.formId,
                                                      position: .chartCell(shape: shape, slot: cell.slot)), label)
                #expect(question.wordSpec.verbType == cell.verbType && question.wordSpec.bab == cell.bab, label)

                #expect(js.prompt.kind == "spec", label)
                #expect(question.prompt == .spec(gloss: js.prompt.gloss), label)
                #expect(question.ask == js.prompt.ask, label)
                #expect(question.wordSpec.rootKey == js.prompt.radicals.joined(), label)

                #expect(js.response.mode == "input", label)
                #expect([word] == js.response.accepted, label)
                #expect(question.response == .typed(acceptedWord: word), label)

                #expect(question.feedback.readings == js.feedback.meaning.map { [$0] } ?? [], label)
                #expect(question.feedback.sentence(for: question.category) == js.feedback.explanation, label)
            }
        }
    }
}
