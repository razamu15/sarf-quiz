// The values More's history model hands to the Your data section.

extension MoreHistoryModel {
    /// What this device stores, as the Delete my history row tells it.
    ///
    ///     .stored(answerCount: 2341)   →   2,341 answers stored on this device
    ///
    /// Used by: MoreHistoryModel, the Your data section.
    enum StoredHistory: Equatable {
        /// No answer is stored.
        case nothingStored
        /// One row per verdict, so a parse card is five. Never 0.
        case stored(answerCount: Int)
        /// The count could not be read.
        case countFailed(reason: String)
        /// The last delete failed.
        case deleteFailed(reason: String)

        // CHOICE: with no count, or after a failed delete, the row can't be tapped:
        // there is no true count to confirm.

        /// Whether the row can be tapped to delete. Only when answers are counted.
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
    ///     Delete all 2,341 stored answers?   This cannot be undone.
    ///
    /// Used by: MoreHistoryModel, the Your data section's alert.
    struct DeleteConfirmation: Equatable {
        let answerCount: Int
    }
}
