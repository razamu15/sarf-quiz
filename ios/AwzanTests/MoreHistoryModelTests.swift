// More's Delete my history over an in-memory store: the count the row shows,
// the true count asked before a delete, every session and answer gone after it,
// and a failed count or delete saying so. Nothing here draws anything.

import Foundation
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Delete my history")
struct MoreHistoryModelTests {
    private let answeredAt = HistoryContainer.answeredAt
    private let history: HandBuiltHistory

    init() throws {
        history = try HandBuiltHistory()
    }

    /// The model as the app makes it: the stats' count and the history service's delete, over this store.
    private func model() throws -> MoreHistoryModel {
        let stats = history.stats(try LocalClock.calendar(LocalClock.utc))
        let writer = HistoryService(context: history.context)
        return MoreHistoryModel(countStoredQuestions: stats.storedQuestionCount, deleteAllHistory: writer.deleteAllHistory)
    }

    /// Two parse cards and a written word: three questions, eleven rows, over two sessions.
    private func saveThreeQuestions() throws {
        try history.saveSession(.preset(.salim), startedAt: answeredAt, answers: [
            .parseCard(at: answeredAt, wrong: [.doer]), .parseCard(at: answeredAt + 30),
        ])
        try history.saveSession(.custom, startedAt: answeredAt + 3600,
                                answers: [.one(.produce, false, at: answeredAt + 3600)])
    }

    private func storedRecords() throws -> (sessions: Int, answers: Int, verdicts: Int) {
        (try history.context.fetchCount(FetchDescriptor<SavedSession>()),
         try history.context.fetchCount(FetchDescriptor<SavedAnswer>()),
         try history.context.fetchCount(FetchDescriptor<SavedVerdict>()))
    }

    private struct StoreFailure: LocalizedError {
        var errorDescription: String? { "The store is not writable." }
    }

    // MARK: The row

    @Test func nothingStoredAndTheRowIsInert() throws {
        let model = try model()
        #expect(model.storedHistory == .nothingStored)
        #expect(!model.storedHistory.canBeDeleted)
    }

    @Test func theRowCountsEveryStoredQuestion() throws {
        try saveThreeQuestions()
        let model = try model()
        #expect(model.storedHistory == .stored(questionCount: 3))
        #expect(model.storedHistory.canBeDeleted)
    }

    /// Questions saved after the tab was first drawn show once it appears again.
    @Test func questionsSavedSinceShowOnRefresh() throws {
        let model = try model()
        try saveThreeQuestions()
        #expect(model.storedHistory == .nothingStored)
        model.refresh()
        #expect(model.storedHistory == .stored(questionCount: 3))
    }

    // MARK: Asking

    @Test func askingShowsTheTrueCount() throws {
        try saveThreeQuestions()
        let model = try model()
        model.askToDelete()
        #expect(model.deleteConfirmation == MoreHistoryModel.DeleteConfirmation(questionCount: 3))
    }

    /// The count is read again at the tap, not taken from the row as last drawn.
    @Test func theCountIsReadAgainWhenAsked() throws {
        try saveThreeQuestions()
        let model = try model()
        try history.saveSession(.custom, startedAt: answeredAt + 7200, answers: [.parseCard(at: answeredAt + 7200)])
        model.askToDelete()
        #expect(model.deleteConfirmation?.questionCount == 4)
        #expect(model.storedHistory == .stored(questionCount: 4))
    }

    @Test func withNothingStoredNothingIsAsked() throws {
        let model = try model()
        model.askToDelete()
        #expect(model.deleteConfirmation == nil)
    }

    @Test func cancelDeletesNothing() throws {
        try saveThreeQuestions()
        let model = try model()
        model.askToDelete()
        model.cancelDelete()
        #expect(model.deleteConfirmation == nil)
        #expect(model.storedHistory == .stored(questionCount: 3))
        #expect(try storedRecords() == (sessions: 2, answers: 3, verdicts: 11))
    }

    // MARK: Deleting

    @Test func deleteRemovesEverySessionAndAnswer() throws {
        try saveThreeQuestions()
        let model = try model()
        model.askToDelete()
        model.confirmDelete()
        #expect(try storedRecords() == (sessions: 0, answers: 0, verdicts: 0))
        #expect(model.storedHistory == .nothingStored)
        #expect(model.deleteConfirmation == nil)
    }

    /// After a delete, the next questions are counted as before.
    @Test func questionsAfterADeleteAreCounted() throws {
        try saveThreeQuestions()
        let model = try model()
        model.askToDelete()
        model.confirmDelete()
        try history.saveSession(.custom, startedAt: answeredAt + 7200, answers: [.parseCard(at: answeredAt + 7200)])
        model.refresh()
        #expect(model.storedHistory == .stored(questionCount: 1))
    }

    // MARK: Failing

    @Test func aFailedCountSaysSoAndAsksNothing() {
        let model = MoreHistoryModel(countStoredQuestions: { throw StoreFailure() }, deleteAllHistory: {})
        #expect(model.storedHistory == .countFailed(reason: "The store is not writable."))
        #expect(!model.storedHistory.canBeDeleted)
        model.askToDelete()
        #expect(model.deleteConfirmation == nil)
    }

    /// A delete that fails says so on the row. A failed delete leaves the history
    /// service's context as it was, as this one does, so the next count reads every
    /// question still stored, never "Nothing stored yet".
    @Test func aFailedDeleteSaysSoThenCountsWhatIsStillStored() throws {
        try saveThreeQuestions()
        let stats = history.stats(try LocalClock.calendar(LocalClock.utc))
        let context = history.context
        let stored = try stats.storedQuestionCount()
        let model = MoreHistoryModel(countStoredQuestions: stats.storedQuestionCount, deleteAllHistory: {
            for verdict in try context.fetch(FetchDescriptor<SavedVerdict>()) {
                context.delete(verdict)
            }
            context.rollback()
            throw StoreFailure()
        })
        model.askToDelete()
        model.confirmDelete()
        #expect(model.storedHistory == .deleteFailed(reason: "The store is not writable."))
        #expect(!model.storedHistory.canBeDeleted)
        model.refresh()
        #expect(model.storedHistory == .stored(questionCount: stored))
    }
}
