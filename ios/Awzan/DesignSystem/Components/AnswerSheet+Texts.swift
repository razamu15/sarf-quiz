// The answer sheet's texts as they are drawn: the readings on one line, and the note with its axis names set apart.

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

    /// The line naming the wrong rows as one paragraph: its words plain, each axis name
    /// in semibold. The caller sets its type style and ink.
    ///
    ///     [.axisName("Form"), .plain(" and "), .axisName("Tense"), .plain(" incorrect.")]
    ///         →  **Form** and **Tense** incorrect.
    ///
    /// Used by: AnswerSheetDetails, History's verdict, and AnswerSheetTests.
    static func noteText(_ parts: [AnswerSheetNotePart]) -> Text {
        parts.reduce(Text(verbatim: "")) { note, part in
            switch part {
            case .plain(let words): Text("\(note)\(Text(verbatim: words))")
            case .axisName(let name): Text("\(note)\(Text(verbatim: name).fontWeight(.semibold))")
            }
        }
    }
}
