// A breakdown: accuracy grouped by one fact of the saved rows, inside one quiz type, with unknown values left out and counted.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Breakdowns")
struct BreakdownTests {
    private let answeredAt = HistoryContainer.answeredAt

    /// The breakdown of `history` by `dimension` in `quizType`.
    ///
    /// Used by: the tests below.
    private func breakdown(_ history: HandBuiltHistory, by dimension: BreakdownDimension,
                           in quizType: QuizType) throws -> GroupedAccuracy<BreakdownRow> {
        try history.stats(try LocalClock.calendar(LocalClock.utc)).accuracy(by: dimension, in: quizType)
    }

    @Test func noHistoryIsNoGroups() throws {
        let rows = try breakdown(try HandBuiltHistory(), by: .form, in: .identify)
        #expect(rows == GroupedAccuracy(rows: [], answersWithUnknownValue: 0))
    }

    /// Form II saved first still comes after Form I: groups are in their type's case order.
    @Test func byFormInTheFormsOrder() throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.wrote(.ii), .identify, .form, correct: 1, of: 4, at: answeredAt)
                             + HandBuiltRow.tally(try SampleWords.wrote(.i), .identify, .form, correct: 2, of: 3, at: answeredAt)
                             + HandBuiltRow.tally(try SampleWords.wrote(.x), .identify, .tense, correct: 1, of: 1, at: answeredAt),
                             startedAt: answeredAt)
        #expect(try breakdown(history, by: .form, in: .identify).rows == [
            BreakdownRow(breakdownGroup: .form(.i), accuracy: Accuracy(correct: 2, answered: 3)),
            BreakdownRow(breakdownGroup: .form(.ii), accuracy: Accuracy(correct: 1, answered: 4)),
            BreakdownRow(breakdownGroup: .form(.x), accuracy: Accuracy(correct: 1, answered: 1)),
        ])
    }

    /// Form I read right and written wrong: each quiz type sees only its own rows.
    @Test func eachQuizTypeCountsOnlyItsOwnRows() throws {
        let history = try HandBuiltHistory()
        let word = try SampleWords.wrote(.i)
        try history.saveRows(HandBuiltRow.tally(word, .identify, .form, correct: 3, of: 3, at: answeredAt)
                             + HandBuiltRow.tally(word, .produce, .produce, correct: 0, of: 2, at: answeredAt),
                             startedAt: answeredAt)
        #expect(try breakdown(history, by: .form, in: .identify).rows
                == [BreakdownRow(breakdownGroup: .form(.i), accuracy: Accuracy(correct: 3, answered: 3))])
        #expect(try breakdown(history, by: .form, in: .produce).rows
                == [BreakdownRow(breakdownGroup: .form(.i), accuracy: Accuracy(correct: 0, answered: 2))])
        #expect(try breakdown(history, by: .form, in: .derived).rows.isEmpty)
    }

    /// A derived noun has no slot, tense, voice or mood, and Form X no bāb: those
    /// rows are in no group, and not counted as unknown.
    @Test func aColumnThatDoesNotApplyIsInNoGroup() throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try HistoryContainer.passiveParticipleX(), .derived, .derivedKind,
                                                correct: 1, of: 2, at: answeredAt),
                             startedAt: answeredAt)
        for dimension in [BreakdownDimension.pronounSlot, .tense, .voice, .mood, .bab] {
            #expect(try breakdown(history, by: dimension, in: .derived) == GroupedAccuracy(rows: [], answersWithUnknownValue: 0))
        }
        #expect(try breakdown(history, by: .form, in: .derived).rows
                == [BreakdownRow(breakdownGroup: .form(.x), accuracy: Accuracy(correct: 1, answered: 2))])
    }

    /// A past verb has no mood; a present one has.
    @Test func moodGroupsOnlyThePresent() throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.said(), .identify, .mood, correct: 1, of: 1, at: answeredAt)
                             + HandBuiltRow.tally(try HistoryContainer.presentActiveShe(), .identify, .mood,
                                                  correct: 1, of: 2, at: answeredAt),
                             startedAt: answeredAt)
        #expect(try breakdown(history, by: .mood, in: .identify).rows
                == [BreakdownRow(breakdownGroup: .mood(.raf), accuracy: Accuracy(correct: 1, answered: 2))])
        #expect(try breakdown(history, by: .tense, in: .identify).rows == [
            BreakdownRow(breakdownGroup: .tense(.madi), accuracy: Accuracy(correct: 1, answered: 1)),
            BreakdownRow(breakdownGroup: .tense(.mudari), accuracy: Accuracy(correct: 1, answered: 2)),
        ])
    }

    /// Bāb au (نصر, قول) and ai (سير); Form II has none.
    @Test func byBabAndByVerbTypeAndByRoot() throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.walked(), .identify, .form, correct: 0, of: 1, at: answeredAt)
                             + HandBuiltRow.tally(try SampleWords.said(), .identify, .form, correct: 1, of: 1, at: answeredAt)
                             + HandBuiltRow.tally(try HistoryContainer.presentActiveShe(), .identify, .form,
                                                  correct: 2, of: 2, at: answeredAt)
                             + HandBuiltRow.tally(try SampleWords.wrote(.ii), .identify, .form, correct: 1, of: 1, at: answeredAt),
                             startedAt: answeredAt)
        #expect(try breakdown(history, by: .bab, in: .identify).rows == [
            BreakdownRow(breakdownGroup: .bab(.au), accuracy: Accuracy(correct: 3, answered: 3)),
            BreakdownRow(breakdownGroup: .bab(.ai), accuracy: Accuracy(correct: 0, answered: 1)),
        ])
        #expect(try breakdown(history, by: .verbType, in: .identify).rows == [
            BreakdownRow(breakdownGroup: .verbType(.salim), accuracy: Accuracy(correct: 3, answered: 3)),
            BreakdownRow(breakdownGroup: .verbType(.ajwafWaw), accuracy: Accuracy(correct: 1, answered: 1)),
            BreakdownRow(breakdownGroup: .verbType(.ajwafYa), accuracy: Accuracy(correct: 0, answered: 1)),
        ])
        #expect(try breakdown(history, by: .root, in: .identify).rows == [
            BreakdownRow(breakdownGroup: .root("سير"), accuracy: Accuracy(correct: 0, answered: 1)),
            BreakdownRow(breakdownGroup: .root("قول"), accuracy: Accuracy(correct: 1, answered: 1)),
            BreakdownRow(breakdownGroup: .root("كتب"), accuracy: Accuracy(correct: 1, answered: 1)),
            BreakdownRow(breakdownGroup: .root("نصر"), accuracy: Accuracy(correct: 2, answered: 2)),
        ])
        #expect(try breakdown(history, by: .pronounSlot, in: .identify).rows == [
            BreakdownRow(breakdownGroup: .pronounSlot(.p3ms), accuracy: Accuracy(correct: 2, answered: 3)),
            BreakdownRow(breakdownGroup: .pronounSlot(.p3fs), accuracy: Accuracy(correct: 2, answered: 2)),
        ])
        #expect(try breakdown(history, by: .voice, in: .identify).rows
                == [BreakdownRow(breakdownGroup: .voice(.malum), accuracy: Accuracy(correct: 4, answered: 5))])
    }

    /// A verb type this version doesn't know is left out of its groups and counted,
    /// never folded into another; the other breakdowns still count the row.
    @Test func anUnknownSavedValueIsLeftOutAndCounted() throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.said(), .identify, .form, correct: 1, of: 3, at: answeredAt)
                             + HandBuiltRow.tally(try SampleWords.walked(), .identify, .form, correct: 1, of: 1, at: answeredAt),
                             startedAt: answeredAt)
        for row in try history.context.fetch(FetchDescriptor<SavedVerdict>()) where row.verbType == "ajwaf_waw" {
            row.verbType = "ajwaf_mixed"
        }
        try history.context.save()
        #expect(try breakdown(history, by: .verbType, in: .identify) == GroupedAccuracy(
            rows: [BreakdownRow(breakdownGroup: .verbType(.ajwafYa), accuracy: Accuracy(correct: 1, answered: 1))],
            answersWithUnknownValue: 3))
        #expect(try breakdown(history, by: .form, in: .identify) == GroupedAccuracy(
            rows: [BreakdownRow(breakdownGroup: .form(.i), accuracy: Accuracy(correct: 2, answered: 4))],
            answersWithUnknownValue: 0))
    }

    /// An unknown category, form, slot or bāb is left out of its own dimension too.
    @Test func everyDimensionLeavesOutItsUnknownValues() throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try HistoryContainer.presentActiveShe(), .identify, .doer,
                                                correct: 1, of: 2, at: answeredAt),
                             startedAt: answeredAt)
        let row = try #require(try history.context.fetch(FetchDescriptor<SavedVerdict>()).first)
        row.judgementCategory = "bab"
        row.form = "XI"
        row.tense = "mustaqbal"
        row.voice = "middle"
        row.mood = "jussive"
        row.slot = "4ms"
        row.bab = "ui"
        try history.context.save()
        for dimension in [BreakdownDimension.judgementCategory, .form, .tense, .voice, .mood, .pronounSlot, .bab] {
            #expect(try breakdown(history, by: dimension, in: .identify).answersWithUnknownValue == 1)
            #expect(try breakdown(history, by: dimension, in: .identify).rows.map(\.accuracy.answered) == [1])
        }
        #expect(try breakdown(history, by: .root, in: .identify).answersWithUnknownValue == 0)
    }

    /// The doer asked as gender, person and number: one card is seven rows, each
    /// in its own category, written by the real writer.
    @Test func aSplitDoerCardGroupsItsRowsByCategory() throws {
        let container = try HistoryContainer.inMemory()
        let writer = HistoryService(context: container.mainContext)
        let session = try writer.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
        try writer.record(try SampleAnswers.splitDoerParseAnswer(wrong: [.gender, .person], at: answeredAt), in: session)
        try writer.record(try SampleAnswers.splitDoerParseAnswer(wrong: [.gender], at: answeredAt + 30), in: session)
        let stats = StatsService(context: container.mainContext, calendar: try LocalClock.calendar(LocalClock.utc))

        let byCategory = try stats.accuracy(by: .judgementCategory, in: .identify)
        let right = Accuracy(correct: 2, answered: 2)
        #expect(byCategory == GroupedAccuracy(rows: [
            BreakdownRow(breakdownGroup: .judgementCategory(.form), accuracy: right),
            BreakdownRow(breakdownGroup: .judgementCategory(.tense), accuracy: right),
            BreakdownRow(breakdownGroup: .judgementCategory(.mood), accuracy: right),
            BreakdownRow(breakdownGroup: .judgementCategory(.voice), accuracy: right),
            BreakdownRow(breakdownGroup: .judgementCategory(.gender), accuracy: Accuracy(correct: 0, answered: 2)),
            BreakdownRow(breakdownGroup: .judgementCategory(.person), accuracy: Accuracy(correct: 1, answered: 2)),
            BreakdownRow(breakdownGroup: .judgementCategory(.number), accuracy: right),
        ], answersWithUnknownValue: 0))
        #expect(try stats.storedQuestionCount() == 2)
    }
}
