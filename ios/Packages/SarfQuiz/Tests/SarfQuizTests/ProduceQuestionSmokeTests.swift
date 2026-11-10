// The write-the-word assertions from web-prototype/test/smoke.mjs, ported as they are, asked of the questions the builder makes.
//
// Each check keeps its smoke.mjs message. The JS's `wordOf` is the service's
// word at the question's word spec.
//
// CHOICE: smoke.mjs takes its questions from the quiz stream; here they come
// from the builder's entry, which is what the stream will call for this kind.
// FUTURE FIX, the stream's count: once the stream hands out questions, ask it
// for the ten, as smoke.mjs does.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private let answeredAt = Date(timeIntervalSince1970: 1_793_784_600)   // 2026-11-04 09:30 UTC

@Suite("Write the word, as smoke.mjs checks it")
struct ProduceQuestionSmokeTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The pool the JS's `poolOf` makes for this write-the-word plan. Used by: the tests below.
    private func poolOf(tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>, forms: Set<VerbForm>,
                        verbTypes: Set<VerbType>) -> WordPool {
        WordPool(plan: QuizPlan(quizType: .produce, tenses: tenses, voices: voices, moods: moods, forms: forms,
                                verbTypes: verbTypes, length: .fixed(10)),
                 lexicon: lexicon, conjugation: conjugation)
    }

    /// This many questions from the entry, from a seeded source. Used by: the tests below.
    private func buildQuiz(_ pool: WordPool, count: Int) -> [Question] {
        var random = SeededRandomSource(seed: 0)
        return (0..<count).compactMap { _ in produceQuestion(from: pool, using: &random) }
    }

    /// The engine's own word for a question's identity. Used by: the tests below.
    private func wordOf(_ question: Question) throws -> String {
        let root = try #require(lexicon.root(forKey: question.wordSpec.rootKey))
        let shape = try #require(question.wordSpec.shape)
        let slot = try #require(question.wordSpec.slot)
        return try #require(conjugation.conjugate(ConjugationSpec(root: root, form: question.wordSpec.form,
                                                                  shape: shape), slot: slot))
    }

    /// The word a write-the-word question accepts, or nil for any other response.
    /// Used by: the tests below.
    private func accepted(_ question: Question) -> String? {
        guard case .typed(let acceptedWord) = question.response else { return nil }
        return acceptedWord
    }

    // MARK: Type 2: the word is the answer, not the prompt

    /// The present maʿrūf marfūʿ of sound verbs in Form I, ten questions.
    /// Used by: the tests below.
    private var typeTwoQuestions: [Question] {
        buildQuiz(poolOf(tenses: [.mudari], voices: [.malum], moods: [.raf], forms: [.i], verbTypes: [.salim]),
                  count: 10)
    }

    @Test func theTypeTwoQuizCarriesASpecAndTheEnginesWord() throws {
        let qs = typeTwoQuestions
        #expect(qs.count == 10, "produce quiz delivers the requested count")
        #expect(qs.allSatisfy { question in
            guard case .spec = question.prompt, accepted(question) != nil else { return false }
            return question.wordSpec.rootKey.count == 3
        }, "every produce question carries a target spec and one accepted answer")
        #expect(try qs.allSatisfy { try accepted($0) == wordOf($0) }, "the accepted answer is the engine's own string")
    }

    // CHOICE: smoke.mjs grades the first question; these grade all ten.
    @Test func strictGradingIsExactAndReportsWhereItDiverged() throws {
        for question in typeTwoQuestions {
            let answer = try #require(accepted(question))
            #expect(grade(question, .typed(text: answer), answeredAt: answeredAt).isCorrect,
                    "strict grading accepts the exact string")
            let dropped = String(answer.unicodeScalars.dropLast())
            #expect(!grade(question, .typed(text: dropped), answeredAt: answeredAt).isCorrect,
                    "strict grading rejects a dropped final ḥaraka")

            // Divergence is counted in grapheme clusters: cluster 2 corrupted is reported as 2.
            var letters = ArabicText.clusters(answer)
            letters[2] = "X"
            let near = grade(question, .typed(text: String(letters)), answeredAt: answeredAt)
            #expect(!near.isCorrect && near.given == .typed(text: String(letters), divergeAt: 2),
                    "grading reports where the answer first diverged, by grapheme cluster")
            #expect(grade(question, .typed(text: answer), answeredAt: answeredAt).given
                == .typed(text: answer, divergeAt: nil), "a correct answer has no divergence index — null, not -1")
        }
    }

    // MARK: Containment: the particle is the meaning question's alone

    /// Every mood ticked: the plan smoke.mjs's from-meaning block runs, as write
    /// the word.
    @Test func produceStillAsksForTheBareVerb() throws {
        let qs = buildQuiz(poolOf(tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm],
                                  forms: [.i, .ii, .iv], verbTypes: [.salim]), count: 40)
        #expect(qs.count == 40)
        // A spec card shows no Arabic word, so the accepted word is the only one.
        let wordsShown = qs.compactMap(accepted)
        #expect(wordsShown.count == qs.count)
        #expect(qs.contains { $0.wordSpec.mood == .nasb || $0.wordSpec.mood == .jazm })
        #expect(wordsShown.allSatisfy { !$0.hasPrefix("لَنْ ") && !$0.hasPrefix("لَمْ ") },
                "produce still asks for the bare verb, particle-free")
    }
}
