// More's Your data: how many questions this device stores, and deleting them all.

import Observation

/// How many questions this device stores, and the one way to be rid of them: the
/// row is tapped, the count is confirmed, then every session and question goes.
///
///     model.storedHistory     →   .stored(questionCount: 2341)
///     model.askToDelete()     // deleteConfirmation asks about 2,341 questions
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
    private let countStoredQuestions: @MainActor () throws -> Int
    private let deleteAllHistory: @MainActor () throws -> Void

    /// Counts what is stored at once, so the row always has something true to say.
    init(countStoredQuestions: @escaping @MainActor () throws -> Int,
         deleteAllHistory: @escaping @MainActor () throws -> Void) {
        self.countStoredQuestions = countStoredQuestions
        self.deleteAllHistory = deleteAllHistory
        storedHistory = Self.count(by: countStoredQuestions)
    }

    /// Counts again, so questions saved since the last count show.
    ///
    /// Used by: the Your data section, each time it appears; askToDelete.
    func refresh() {
        storedHistory = Self.count(by: countStoredQuestions)
    }

    /// The row's tap: counts again and asks with that count. With nothing
    /// stored, or no count, it asks nothing.
    ///
    /// Used by: the Delete my history row.
    func askToDelete() {
        refresh()
        guard case .stored(let questionCount) = storedHistory else { return }
        deleteConfirmation = DeleteConfirmation(questionCount: questionCount)
    }

    /// Cancel, or the question going away unanswered.
    ///
    /// Used by: the confirmation alert.
    func cancelDelete() {
        deleteConfirmation = nil
    }

    /// Delete: every session and question is removed, then counted again. A delete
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
        storedHistory = Self.count(by: countStoredQuestions)
    }

    /// What the count says, or why there is none.
    ///
    /// Used by: init, refresh, confirmDelete.
    private static func count(by countStoredQuestions: () throws -> Int) -> StoredHistory {
        let questionCount: Int
        do {
            questionCount = try countStoredQuestions()
        } catch {
            return .countFailed(reason: error.localizedDescription)
        }
        return questionCount == 0 ? .nothingStored : .stored(questionCount: questionCount)
    }
}
