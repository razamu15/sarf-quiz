// The weak spots: the category by form cells with the lowest accuracy, over the caller's floor, since the caller's date.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Weak spots")
struct WeakSpotsTests {
    private let answeredAt = HistoryContainer.answeredAt

    /// The weak spots of `history`, counting the whole history.
    ///
    /// Used by: the tests below.
    private func weakSpots(_ history: HandBuiltHistory, upTo count: Int,
                           minimumAnswers: Int) throws -> GroupedAccuracy<WeakSpotAccuracy> {
        try history.stats(try LocalClock.calendar(LocalClock.utc))
            .weakSpots(upTo: count, minimumAnswers: minimumAnswers, answeredSince: nil)
    }

    /// Rows of one parse category on one form of كتب, `correct` of `count` right.
    ///
    /// Used by: the tests below.
    private func cell(_ category: JudgementCategory, _ form: VerbForm, correct: Int, of count: Int,
                      at time: Date) throws -> [HandBuiltRow] {
        HandBuiltRow.tally(try SampleWords.wrote(form), .identify, category, correct: correct, of: count, at: time)
    }

    /// One weak spot with its accuracy.
    ///
    /// Used by: the tests below.
    private func spot(_ category: JudgementCategory, _ form: VerbForm, _ accuracy: Accuracy) -> WeakSpotAccuracy {
        WeakSpotAccuracy(judgementCategoryInForm: JudgementCategoryInForm(judgementCategory: category, form: form),
                         accuracy: accuracy)
    }

    @Test func noHistoryIsNoWeakSpots() throws {
        #expect(try weakSpots(try HandBuiltHistory(), upTo: 3, minimumAnswers: 10)
                == GroupedAccuracy(rows: [], answersWithUnknownValue: 0))
    }

    /// Voice on Form II at 3 of 10 is the weakest, then mood on Form I at 5 of 10;
    /// tense on Form X at 0 of 9 is under the floor, form on Form I at 9 of 10 beyond the two asked for.
    @Test func theWeakestCellsOverTheFloorWeakestFirst() throws {
        let history = try HandBuiltHistory()
        try history.saveRows(try cell(.form, .i, correct: 9, of: 10, at: answeredAt) + cell(.mood, .i, correct: 5, of: 10, at: answeredAt)
                             + cell(.voice, .ii, correct: 3, of: 10, at: answeredAt) + cell(.tense, .x, correct: 0, of: 9, at: answeredAt),
                             startedAt: answeredAt)
        #expect(try weakSpots(history, upTo: 2, minimumAnswers: 10).rows == [
            spot(.voice, .ii, Accuracy(correct: 3, answered: 10)),
            spot(.mood, .i, Accuracy(correct: 5, answered: 10)),
        ])
    }

    /// One category on two forms is two cells.
    @Test func aCategoryOnTwoFormsIsTwoCells() throws {
        let history = try HandBuiltHistory()
        try history.saveRows(try cell(.doer, .i, correct: 2, of: 4, at: answeredAt) + cell(.doer, .iii, correct: 1, of: 4, at: answeredAt),
                             startedAt: answeredAt)
        #expect(try weakSpots(history, upTo: 5, minimumAnswers: 4).rows == [
            spot(.doer, .iii, Accuracy(correct: 1, answered: 4)),
            spot(.doer, .i, Accuracy(correct: 2, answered: 4)),
        ])
    }

    /// Fewer qualify than asked for: the list is shorter, never padded.
    @Test func fewerThanAskedForIsNeverPadded() throws {
        let history = try HandBuiltHistory()
        try history.saveRows(try cell(.mood, .i, correct: 0, of: 10, at: answeredAt) + cell(.voice, .i, correct: 0, of: 3, at: answeredAt),
                             startedAt: answeredAt)
        #expect(try weakSpots(history, upTo: 5, minimumAnswers: 10).rows.map(\.judgementCategoryInForm.judgementCategory) == [.mood])
        #expect(try weakSpots(history, upTo: 5, minimumAnswers: 3).rows.map(\.judgementCategoryInForm.judgementCategory) == [.mood, .voice])
    }

    /// Ties: the larger sample first, then the category first in case order, then the form.
    @Test func tiesGoToTheLargerSampleThenTheCategoryThenTheForm() throws {
        let history = try HandBuiltHistory()
        try history.saveRows(try cell(.voice, .i, correct: 2, of: 4, at: answeredAt) + cell(.tense, .ii, correct: 2, of: 4, at: answeredAt)
                             + cell(.tense, .i, correct: 2, of: 4, at: answeredAt) + cell(.mood, .x, correct: 4, of: 8, at: answeredAt),
                             startedAt: answeredAt)
        #expect(try weakSpots(history, upTo: 4, minimumAnswers: 4).rows.map { [$0.judgementCategoryInForm.judgementCategory.rawValue, $0.judgementCategoryInForm.form.rawValue] }
                == [["mood", "X"], ["tense", "I"], ["tense", "II"], ["voice", "I"]])
    }

    /// A row saved under a category or a form this version doesn't know is left out and counted.
    @Test func anUnknownCategoryOrFormIsLeftOutAndCounted() throws {
        let history = try HandBuiltHistory()
        try history.saveRows(try cell(.voice, .i, correct: 0, of: 4, at: answeredAt) + cell(.mood, .i, correct: 1, of: 4, at: answeredAt),
                             startedAt: answeredAt)
        let rows = try history.context.fetch(FetchDescriptor<SavedVerdict>())
        rows.filter { $0.judgementCategory == "voice" }.forEach { $0.judgementCategory = "bab" }
        try #require(rows.first { $0.judgementCategory == "mood" && !$0.isCorrect }).form = "XI"
        try history.context.save()
        #expect(try weakSpots(history, upTo: 3, minimumAnswers: 3) == GroupedAccuracy(rows: [
            spot(.mood, .i, Accuracy(correct: 1, answered: 3)),
        ], answersWithUnknownValue: 5))
    }

    /// Every judgement category is asked in one quiz type only, so a cell never
    /// mixes reading a word with writing one and the query needs no quiz type.
    @Test func eachCategoryBelongsToOneQuizType() {
        var quizTypes: [JudgementCategory: Set<QuizType>] = [:]
        for axis in ParseAxis.allCases {
            quizTypes[JudgementCategory(axis), default: []].insert(QuestionCategory.parse.quizType)
        }
        for questionCategory in QuestionCategory.allCases {
            if let category = JudgementCategory(questionCategory) {
                quizTypes[category, default: []].insert(questionCategory.quizType)
            }
        }
        #expect(Set(quizTypes.keys) == Set(JudgementCategory.allCases))
        #expect(quizTypes.values.allSatisfy { $0.count == 1 })
    }

    // MARK: Since a reset

    /// Rows before the date are left out; a row at the date itself counts.
    @Test func rowsBeforeTheDateAreIgnored() throws {
        let history = try HandBuiltHistory()
        let reset = answeredAt + 3_600
        try history.saveRows(try cell(.voice, .i, correct: 0, of: 5, at: answeredAt)
                             + cell(.voice, .i, correct: 2, of: 2, at: reset)
                             + cell(.voice, .i, correct: 1, of: 2, at: reset + 60),
                             startedAt: answeredAt)
        let stats = history.stats(try LocalClock.calendar(LocalClock.utc))
        #expect(try stats.weakSpots(upTo: 3, minimumAnswers: 1, answeredSince: reset).rows
                == [spot(.voice, .i, Accuracy(correct: 3, answered: 4))])
    }

    /// Twelve answers before the date and four after: under a floor of ten since the
    /// date, over it across the whole history.
    @Test func aCellWithTooFewAnswersSinceTheDateFallsUnderTheFloor() throws {
        let history = try HandBuiltHistory()
        let reset = answeredAt + 86_400
        try history.saveRows(try cell(.mood, .ii, correct: 2, of: 12, at: answeredAt)
                             + cell(.mood, .ii, correct: 0, of: 4, at: reset + 60),
                             startedAt: answeredAt)
        let stats = history.stats(try LocalClock.calendar(LocalClock.utc))
        #expect(try stats.weakSpots(upTo: 3, minimumAnswers: 10, answeredSince: reset).rows.isEmpty)
        #expect(try stats.weakSpots(upTo: 3, minimumAnswers: 10, answeredSince: nil).rows
                == [spot(.mood, .ii, Accuracy(correct: 2, answered: 16))])
    }

    /// Nil counts every row, however old.
    @Test func noDateCountsTheWholeHistory() throws {
        let history = try HandBuiltHistory()
        let longAgo = try LocalClock.time(LocalClock.utc, 1, 2, 9, 0)
        try history.saveRows(try cell(.tense, .i, correct: 1, of: 3, at: longAgo) + cell(.tense, .i, correct: 0, of: 1, at: answeredAt),
                             startedAt: longAgo)
        #expect(try weakSpots(history, upTo: 1, minimumAnswers: 4).rows
                == [spot(.tense, .i, Accuracy(correct: 1, answered: 4))])
    }
}
