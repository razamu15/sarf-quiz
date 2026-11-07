// The weakest category: the lowest accuracy among the categories with enough answers, compared exactly.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("The weakest category")
struct WeakestCategoryTests {
    private let answeredAt = HistoryContainer.answeredAt

    /// The weakest category with Home's floor of 20.
    ///
    /// Used by: the tests below.
    private func weakest(_ history: HandBuiltHistory) throws -> CategoryAccuracy? {
        try history.stats(try LocalClock.calendar(LocalClock.utc)).weakestCategory(minimumAnswers: 20)
    }

    @Test func noAnswersIsNoWeakest() throws {
        #expect(try weakest(try HandBuiltHistory()) == nil)
    }

    /// One parse card is one answer in each of five categories: none reaches 20.
    @Test func oneParseCardHasNoWeakest() throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.preset(.salim), startedAt: answeredAt,
                                answers: [.parseCard(at: answeredAt, wrong: [.doer])])
        #expect(try weakest(history) == nil)
    }

    /// Mood at 10 of 20 is weaker than doer at 15 of 20; tense at 0 of 19 is under the floor.
    @Test func theLowestAccuracyAtTheFloor() throws {
        let history = try HandBuiltHistory()
        try history.saveTally(.mood, correct: 10, wrong: 10, at: answeredAt)
        try history.saveTally(.doer, correct: 15, wrong: 5, at: answeredAt)
        try history.saveTally(.tense, correct: 0, wrong: 19, at: answeredAt)
        #expect(try weakest(history) == CategoryAccuracy(judgementCategory: .mood,
                                                         accuracy: Accuracy(correct: 10, answered: 20)))
    }

    /// The floor is the caller's: with 19, tense at 0 of 19 is the weakest.
    @Test func theFloorIsTheCallers() throws {
        let history = try HandBuiltHistory()
        try history.saveTally(.mood, correct: 10, wrong: 10, at: answeredAt)
        try history.saveTally(.tense, correct: 0, wrong: 19, at: answeredAt)
        let stats = history.stats(try LocalClock.calendar(LocalClock.utc))
        #expect(try stats.weakestCategory(minimumAnswers: 19)?.judgementCategory == .tense)
        #expect(try stats.weakestCategory(minimumAnswers: 21) == nil)
    }

    /// Mood at 143 of 250 (57.2%) is weaker than doer at 287 of 500 (57.4%), though
    /// both round to 57%.
    @Test func accuracyIsComparedExactly() throws {
        let history = try HandBuiltHistory()
        try history.saveTally(.doer, correct: 287, wrong: 213, at: answeredAt)
        try history.saveTally(.mood, correct: 143, wrong: 107, at: answeredAt)
        #expect(try weakest(history) == CategoryAccuracy(judgementCategory: .mood,
                                                         accuracy: Accuracy(correct: 143, answered: 250)))
    }

    /// Doer at 20 of 40 and mood at 10 of 20 tie: the larger sample is the weakest.
    @Test func aTieGoesToTheLargerSample() throws {
        let history = try HandBuiltHistory()
        try history.saveTally(.mood, correct: 10, wrong: 10, at: answeredAt)
        try history.saveTally(.doer, correct: 20, wrong: 20, at: answeredAt)
        #expect(try weakest(history)?.judgementCategory == .doer)
    }

    /// Doer and tense both at 12 of 20: tense comes first in the categories' order.
    @Test func aTieOfSamplesGoesToTheCategoryFirstInOrder() throws {
        let history = try HandBuiltHistory()
        try history.saveTally(.doer, correct: 12, wrong: 8, at: answeredAt)
        try history.saveTally(.tense, correct: 12, wrong: 8, at: answeredAt)
        try history.saveTally(.produce, correct: 12, wrong: 8, at: answeredAt)
        #expect(try weakest(history)?.judgementCategory == .tense)
    }

    /// A category id this version doesn't know has no label, so it is never the weakest.
    @Test func aCategoryThisVersionDoesntKnowIsLeftOut() throws {
        let history = try HandBuiltHistory()
        try history.saveTally(.voice, correct: 0, wrong: 30, at: answeredAt)
        try history.saveTally(.form, correct: 15, wrong: 15, at: answeredAt)
        for row in try history.context.fetch(FetchDescriptor<SavedVerdict>()) where row.judgementCategory == "voice" {
            row.judgementCategory = "bab"
        }
        try history.context.save()
        #expect(try weakest(history) == CategoryAccuracy(judgementCategory: .form,
                                                         accuracy: Accuracy(correct: 15, answered: 30)))
    }
}
