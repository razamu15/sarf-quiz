// More's Your data: how many answers this device stores, and deleting them all.

import Observation

/// How many answers this device stores, and the one way to be rid of them: the
/// row is tapped, the count is confirmed, then every session and answer goes.
///
///     model.storedHistory     →   .stored(answerCount: 2341)
///     model.askToDelete()     // deleteConfirmation asks about 2,341 answers
///     model.confirmDelete()   // storedHistory is .nothingStored
///
/// Settings are not touched.
///
/// Used by: AppModel (keeps the one the More tab shows), the Your data section.
@MainActor @Observable
final class MoreHistoryModel {
    /// What is stored, as last counted.
    private(set) var storedHistory: StoredHistory
    /// The question on screen before a delete; nil when none is.
    private(set) var deleteConfirmation: DeleteConfirmation?

    // CHOICE: the count and the delete are handed in as functions, as the app's
    // stats and history services give them, so a test can make either fail.
    private let countStoredAnswers: @MainActor () throws -> Int
    private let deleteAllHistory: @MainActor () throws -> Void

    /// Counts what is stored at once, so the row always has something true to say.
    init(countStoredAnswers: @escaping @MainActor () throws -> Int,
         deleteAllHistory: @escaping @MainActor () throws -> Void) {
        self.countStoredAnswers = countStoredAnswers
        self.deleteAllHistory = deleteAllHistory
        storedHistory = Self.count(by: countStoredAnswers)
    }

    /// Counts again, so answers saved since the last count show.
    ///
    /// Used by: the Your data section, each time it appears; askToDelete.
    func refresh() {
        // FUTURE FIX, a failed delete: the history service leaves a failed delete's
        // records marked deleted in its context, so a count after one reads 0 while
        // every answer is still stored. Until it undoes them, the failure is kept.
        if case .deleteFailed = storedHistory { return }
        storedHistory = Self.count(by: countStoredAnswers)
    }

    /// The row's tap: counts again and asks with that count. With nothing
    /// stored, or no count, it asks nothing.
    ///
    /// Used by: the Delete my history row.
    func askToDelete() {
        refresh()
        guard case .stored(let answerCount) = storedHistory else { return }
        deleteConfirmation = DeleteConfirmation(answerCount: answerCount)
    }

    /// Cancel, or the question going away unanswered.
    ///
    /// Used by: the confirmation alert.
    func cancelDelete() {
        deleteConfirmation = nil
    }

    /// Delete: every session and answer is removed, then counted again. A delete
    /// that fails says so on the row.
    ///
    /// Used by: the confirmation alert's Delete button.
    func confirmDelete() {
        deleteConfirmation = nil
        do {
            try deleteAllHistory()
        } catch {
            storedHistory = .deleteFailed(reason: error.localizedDescription)
            return
        }
        storedHistory = Self.count(by: countStoredAnswers)
    }

    /// What the count says, or why there is none.
    ///
    /// Used by: init, refresh, confirmDelete.
    private static func count(by countStoredAnswers: () throws -> Int) -> StoredHistory {
        let answerCount: Int
        do {
            answerCount = try countStoredAnswers()
        } catch {
            return .countFailed(reason: error.localizedDescription)
        }
        return answerCount == 0 ? .nothingStored : .stored(answerCount: answerCount)
    }
}
