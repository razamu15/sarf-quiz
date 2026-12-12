// A pool's question count: words for a parse session, words × live kinds otherwise, and zero when nothing is live.
//
// The walked plans' counts are the spec's (03-practice.md) and relevance.js's possibleQuestions.

import SarfCore
import Testing
@testable import SarfQuiz

/// Sound verbs in forms I, II and X, past and present, marfūʿ, in `voices`.
///
/// Used by: the tests below.
private func soundVerbsPlan(_ quizType: QuizType, voices: Set<Voice> = [.malum], forms: Set<VerbForm> = [.i, .ii, .x])
    -> QuizPlan {
    QuizPlan(quizType: quizType, tenses: [.madi, .mudari], voices: voices, moods: [.raf], forms: forms,
             verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
}

/// The pool the walk makes for `plan`. Used by: the tests below.
private func walkedPool(_ plan: QuizPlan) throws -> WordPool {
    WordPool(plan: plan, lexicon: try LexiconService.load(), conjugation: try ConjugationService.load())
}

/// A pool made by hand: a plan of `quizType` holding `contents`. Used by: the tests below.
private func handMadePool(_ quizType: QuizType, holding contents: PoolContents) throws -> WordPool {
    WordPool(plan: soundVerbsPlan(quizType), candidates: [], contents: contents,
             conjugation: try ConjugationService.load())
}

@Suite("Question counts of a pool")
struct QuestionCountPoolTests {
    /// A parse session counts its words, one card each: the first-open plan's
    /// 1,400, with three rows live.
    @Test func aParseSessionCountsWords() throws {
        #expect(QuestionCount(of: try walkedPool(soundVerbsPlan(.identify))) == .words(1400))
    }

    /// More rows live is still one card per word: with majhūl, four rows and
    /// 2,548 words, not 2,548 × 4.
    @Test func aParseCountIsNeverMultipliedByItsRows() throws {
        let withMajhul = try walkedPool(soundVerbsPlan(.identify, voices: [.malum, .majhul]))
        #expect(Relevance(of: withMajhul, droppedForSession: []).liveCategories.count == 4)
        #expect(QuestionCount(of: withMajhul) == .words(2548))
    }

    /// Any other session counts each word once per live kind.
    @Test func otherSessionsCountWordsTimesLiveKinds() throws {
        #expect(QuestionCount(of: try walkedPool(soundVerbsPlan(.derived))) == .questions(141 * 3))
        #expect(QuestionCount(of: try walkedPool(soundVerbsPlan(.produce))) == .questions(1400))
        #expect(QuestionCount(of: try walkedPool(soundVerbsPlan(.fromMeaning))) == .questions(1400))

        // One form: which form it is from retires, and two kinds are left.
        let oneForm = try walkedPool(soundVerbsPlan(.derived, forms: [.i]))
        #expect(QuestionCount(of: oneForm) == .questions(oneForm.wordCount * 2))
        #expect(oneForm.wordCount > 0)
    }

    /// Nothing live asks nothing, however many words the pool holds.
    @Test func nothingLiveCountsZero() throws {
        let cellsAllAlike = PoolContents.chartCells(ChartCellSummary(
            count: 5, forms: [.i], tenses: [.mudari], moods: [.raf], voices: [.malum], pronounSlots: [.p3ms]))
        #expect(QuestionCount(of: try handMadePool(.identify, holding: cellsAllAlike)) == .words(0))
    }

    /// Nouns of one kind in one form are still asked one way: picking the ism fāʿil
    /// out of other words.
    @Test func nounsOfOneKindAndFormCountOnce() throws {
        let nounsAllAlike = PoolContents.derivedNouns(DerivedNounSummary(
            count: 3, derivedNounTypes: [.ismFail], forms: [.i]))
        #expect(QuestionCount(of: try handMadePool(.derived, holding: nounsAllAlike)) == .questions(3))
    }

    /// A plan with no words counts zero, in its own unit. Form IX conjugates
    /// nothing.
    @Test func aPoolWithNoWordsCountsZeroInItsUnit() throws {
        let formIX = { (quizType: QuizType) in
            QuizPlan(quizType: quizType, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf], forms: [.ix],
                     verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        }
        #expect(QuestionCount(of: try walkedPool(formIX(.identify))) == .words(0))
        #expect(QuestionCount(of: try walkedPool(formIX(.produce))) == .questions(0))
        #expect(QuestionCount(of: try walkedPool(formIX(.derived))) == .questions(0))
        #expect(QuestionCount(of: try walkedPool(formIX(.fromMeaning))) == .questions(0))
    }
}
