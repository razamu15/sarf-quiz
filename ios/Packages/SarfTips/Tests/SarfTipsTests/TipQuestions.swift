// The real questions the one-row cards' tip tests answer wrongly, and the tip a wrong answer gets.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz
@testable import SarfTips

/// Questions from the real builders, on words named here, and the tip one
/// wrong answer to them gets.
///
///     try questions.derived("خرج", .x, .ismFail, asking: derivedKindQuestion(about:in:using:))
///     try TipQuestions.tip(answering: question, with: .choice(picked: [.derivedNounType(.ismMaful)]))
///
/// Used by: DerivedKindTipsTests, DerivedFormTipsTests, DerivedPickTipsTests,
/// ProduceTipsTests, FromMeaningTipsTests.
struct TipQuestions {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// A question about this verb's noun of this type, from the widest
    /// derived pool, the first seed that asks about it.
    func derived(_ rootKey: String, _ form: VerbForm, _ type: DerivedNounType,
                 asking make: (RootInForm, WordPool, inout SeededRandomSource) -> Question?,
                 sourceLocation: SourceLocation = #_sourceLocation) throws -> Question {
        let pool = everyChart(of: .derived, verbTypes: Set(VerbType.allCases), forms: Set(VerbForm.allCases))
        let verb = try #require(pool.candidates.first { $0.root.key == rootKey && $0.form == form },
                                "\(rootKey) in \(form.name) is not in the pool", sourceLocation: sourceLocation)
        let questions = (UInt64(0)..<64).compactMap { seed in
            var random = SeededRandomSource(seed: seed)
            return make(verb, pool, &random)
        }
        return try #require(questions.first { $0.wordSpec.derivedNounType == type },
            "no question about \(rootKey) \(form.name)'s \(type)", sourceLocation: sourceLocation)
    }

    /// The word the engine writes in this cell, as a builder is handed it.
    func drawn(_ rootKey: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
               _ slot: PronounSlot, sourceLocation: SourceLocation = #_sourceLocation) throws -> DrawnWord {
        let root = try #require(lexicon.root(forKey: rootKey), sourceLocation: sourceLocation)
        let shape = try #require(ChartShape(tense: tense, voice: voice, mood: mood), sourceLocation: sourceLocation)
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: slot), sourceLocation: sourceLocation)
        return DrawnWord(conjugationSpec: spec, slot: slot, word: word)
    }

    /// A pool of every chart, on these verb types and forms.
    func everyChart(of quizType: QuizType, verbTypes: Set<VerbType>, forms: Set<VerbForm>) -> WordPool {
        WordPool(plan: QuizPlan(quizType: quizType, tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul],
                                moods: [.raf, .nasb, .jazm], forms: forms, verbTypes: verbTypes, derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
                 lexicon: lexicon, conjugation: conjugation)
    }

    /// The tip a wrong answer gets, through both public calls, which must agree.
    /// The answer must miss the question's one row.
    static func tip(answering question: Question, with submission: Submission,
                    sourceLocation: SourceLocation = #_sourceLocation) throws -> Tip? {
        let answer = grade(question, submission, answeredAt: Date(timeIntervalSince1970: 0))
        let confusions = Confusion.all(in: answer)
        try #require(confusions.count == 1, "the answer was not wrong once", sourceLocation: sourceLocation)
        let tip = Tip.answering(confusions[0], in: question)
        #expect(Tip.forEachMissedRow(of: answer).map(\.tip) == (tip.map { [$0] } ?? []), sourceLocation: sourceLocation)
        return tip
    }

    /// The options of a choice question.
    static func options(of question: Question, sourceLocation: SourceLocation = #_sourceLocation) throws -> [AnswerOption] {
        guard case .choice(_, let options) = question.response else {
            Issue.record("not a choice question", sourceLocation: sourceLocation)
            return []
        }
        return options
    }
}
