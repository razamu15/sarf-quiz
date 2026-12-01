// The values More's history model hands to the Your data section.

extension MoreHistoryModel {
    /// What this device stores, as the Delete my history row tells it.
    ///
    ///     .stored(questionCount: 2341)   →   2,341 questions stored on this device
    ///
    /// Used by: MoreHistoryModel, the Your data section.
    enum StoredHistory: Equatable {
        /// No question is stored.
        case nothingStored
        /// One per saved answer, so a parse card is one question. Never 0.
        case stored(questionCount: Int)
        /// The count could not be read.
        case countFailed(reason: String)
        /// The last delete failed.
        case deleteFailed(reason: String)

        // CHOICE: with no count, or after a failed delete, the row can't be tapped:
        // there is no true count to confirm.

        /// Whether the row can be tapped to delete. Only when questions are counted.
        ///
        /// Used by: the Your data section's Delete row; MoreHistoryModelTests.
        var canBeDeleted: Bool {
            switch self {
            case .stored: true
            case .nothingStored, .countFailed, .deleteFailed: false
            }
        }
    }

    /// The question before a delete, with the count read as the row was tapped.
    ///
    ///     Delete all 2,341 stored questions?   This cannot be undone.
    ///
    /// Used by: MoreHistoryModel, the Your data section's alert.
    struct DeleteConfirmation: Equatable {
        let questionCount: Int
    }
}
