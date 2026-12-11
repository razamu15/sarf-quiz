// The answer sheet's readings as they are drawn on one line.

import SwiftUI

extension AnswerSheet {
    /// The readings on one line, joined by ` · `; nil when there are none.
    ///
    ///     ["“she helps / will help”", "“you (m) help / will help”"]
    ///         →  “she helps / will help” · “you (m) help / will help”
    ///
    /// Used by: HistorySessionModel, for a right answer's row in a session's list; and
    /// AnswerSheetTests.
    nonisolated static func readingLine(_ readings: [String]) -> String? {
        readings.isEmpty ? nil : readings.joined(separator: " · ")
    }
}
