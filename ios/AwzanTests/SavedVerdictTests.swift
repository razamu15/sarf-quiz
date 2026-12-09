// A verdict's index row: each fact of the word, the quiz type and the category, saved as its raw value.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@Suite("Saved verdicts")
struct SavedVerdictTests {
    /// تَنْصُرُ's doer row, wrong: every fact of a chart cell is kept, as its raw value.
    @Test func aChartCellsRowKeepsEveryFactOfTheWord() throws {
        let verdict = SavedVerdict(wordSpec: try HistoryContainer.presentActiveShe(), quizType: .identify,
                                   judgementCategory: .doer, isCorrect: false,
                                   answeredAt: HistoryContainer.answeredAt)
        #expect(verdict.rootKey == "نصر")
        #expect(verdict.form == "I")
        #expect(verdict.verbType == "salim")
        #expect(verdict.bab == "au")
        #expect(verdict.tense == "mudari")
        #expect(verdict.voice == "malum")
        #expect(verdict.mood == "raf")
        #expect(verdict.slot == "3fs")
        #expect(verdict.derivedNounType == nil)
        #expect(verdict.quizType == "identify")
        #expect(verdict.judgementCategory == "doer")
        #expect(verdict.isCorrect == false)
        #expect(verdict.answeredAt == HistoryContainer.answeredAt)
        #expect(verdict.savedAnswer == nil)
    }

    /// مُسْتَخْرَج, which noun it is, right: a derived noun has no chart, no slot and,
    /// in Form X, no bāb.
    @Test func aDerivedNounsRowLeavesOutWhatDoesNotApply() throws {
        let verdict = SavedVerdict(wordSpec: try HistoryContainer.passiveParticipleX(), quizType: .derived,
                                   judgementCategory: .derivedKind, isCorrect: true,
                                   answeredAt: HistoryContainer.answeredAt)
        #expect(verdict.rootKey == "خرج")
        #expect(verdict.form == "X")
        #expect(verdict.verbType == "salim")
        #expect(verdict.bab == nil)
        #expect(verdict.tense == nil)
        #expect(verdict.voice == nil)
        #expect(verdict.mood == nil)
        #expect(verdict.slot == nil)
        #expect(verdict.derivedNounType == "ismMaful")
        #expect(verdict.quizType == "derived")
        #expect(verdict.judgementCategory == "derivedKind")
        #expect(verdict.isCorrect == true)
    }

    /// قالَ, past passive: the type saved is the engine's, never the group a student picks.
    @Test func theVerbTypeSavedIsTheGranularOne() throws {
        let spec = try LexiconWordSpecs.wordSpec(
            "قول", .i, .chartCell(shape: try #require(ChartShape(tense: .madi, voice: .majhul, mood: nil)), slot: .p3ms))
        let verdict = SavedVerdict(wordSpec: spec, quizType: .identify, judgementCategory: .voice,
                                   isCorrect: true, answeredAt: HistoryContainer.answeredAt)
        #expect(verdict.verbType == "ajwaf_waw")
        #expect(verdict.tense == "madi")
        #expect(verdict.voice == "majhul")
        #expect(verdict.mood == nil)
        #expect(verdict.judgementCategory == "voice")
    }

    /// Each quiz type and each category is saved under its own id.
    @Test func everyQuizTypeAndCategoryIsSavedAsItsId() throws {
        let spec = try HistoryContainer.presentActiveShe()
        for quizType in QuizType.allCases {
            for category in JudgementCategory.allCases {
                let verdict = SavedVerdict(wordSpec: spec, quizType: quizType, judgementCategory: category,
                                           isCorrect: true, answeredAt: HistoryContainer.answeredAt)
                #expect(verdict.quizType == quizType.rawValue)
                #expect(verdict.judgementCategory == category.rawValue)
            }
        }
    }
}
