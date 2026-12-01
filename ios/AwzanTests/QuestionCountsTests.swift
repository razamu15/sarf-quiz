// Every count shown to the student counts questions, while accuracy counts verdict rows: one parse card and one typed answer.

import Foundation
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Counts are questions")
struct QuestionCountsTests {
    private let answeredAt = HistoryContainer.answeredAt

    /// A parse card of five rows with the doer wrong, and one typed answer, right:
    /// 2 questions, over 6 rows with 5 right.
    private func saveOneCardAndOneTypedAnswer(_ history: HandBuiltHistory) throws {
        try history.saveSession(.custom, startedAt: answeredAt, answers: [
            .parseCard(at: answeredAt, wrong: [.doer]),
            .one(.produce, true, at: answeredAt + 30),
        ])
    }

    /// The stats tile says 2 questions, and the accuracy beside it is over 6 rows.
    @Test func theStatsTileCountsQuestionsAndTheAccuracyCountsRows() async throws {
        let history = try HandBuiltHistory()
        try saveOneCardAndOneTypedAnswer(history)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let figures = try rig.figures()
        #expect(figures.questionCount == 2)
        #expect(figures.overallAccuracy == Accuracy(correct: 5, answered: 6))
        #expect(figures.overviewTiles == [
            StatTile("1", caption: "quiz"),
            StatTile("2", caption: "questions"),
            StatTile("83%", caption: "accuracy"),
            StatTile("1 day", caption: "streak", detail: "best 1"),
        ])
    }

    /// Home's this week is 2, its accuracy 5 of 6.
    @Test func homesThisWeekCountsQuestions() throws {
        let rig = try HomeRig()
        try saveOneCardAndOneTypedAnswer(rig.history)
        let model = rig.model(reads: try rig.reads())
        model.refresh()
        #expect(model.historyStats == .numbers(dayStreak: .read(1), questionsThisWeek: .read(2),
                                               accuracy: .read(Accuracy(correct: 5, answered: 6)),
                                               weakest: .read(nil)))
    }

    /// More's row and its alert say 2, and after Delete the count is gone, as before.
    @Test func moresDeleteCountCountsQuestions() throws {
        let history = try HandBuiltHistory()
        try saveOneCardAndOneTypedAnswer(history)
        let stats = history.stats(try LocalClock.calendar(LocalClock.utc))
        let writer = HistoryService(context: history.context)
        let more = MoreHistoryModel(countStoredQuestions: stats.storedQuestionCount,
                                    deleteAllHistory: writer.deleteAllHistory)
        #expect(more.storedHistory.subtitle == "2 questions stored on this device")
        more.askToDelete()
        #expect(more.deleteConfirmation?.title == "Delete all 2 stored questions?")
        more.confirmDelete()
        #expect(more.storedHistory == .nothingStored)
        #expect(try stats.storedQuestionCount() == 0)
        #expect(try stats.questionsThisWeek(asOf: answeredAt) == 0)
    }

    /// After Delete the Stats segment has no history, so no tile of zeros.
    @Test func afterDeleteTheStatsSegmentHasNoHistory() async throws {
        let history = try HandBuiltHistory()
        try saveOneCardAndOneTypedAnswer(history)
        try HistoryService(context: history.context).deleteAllHistory()
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        #expect(rig.model.load == .noHistory)
    }
}
