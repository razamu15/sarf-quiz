// The answer sheet's texts as it draws them: the readings on one line, the note with its axis names set apart, and the tips with their one lightbulb.

import SwiftUI

extension AnswerSheet {
    /// The readings on one line, joined by ` · `; nil when there are none.
    ///
    ///     ["“she helps / will help”", "“you (m) help / will help”"]
    ///         →  “she helps / will help” · “you (m) help / will help”
    ///
    /// Used by: the head, and AnswerSheetTests.
    nonisolated static func readingLine(_ readings: [String]) -> String? {
        readings.isEmpty ? nil : readings.joined(separator: " · ")
    }

    /// The note as one paragraph: its words plain, each axis name in semibold. The
    /// head sets its type style and ink.
    ///
    ///     [.plain("Three rows right · "), .axisName("Form"), .plain(" and "), .axisName("Tense"), .plain(" missed.")]
    ///         →  Three rows right · **Form** and **Tense** missed.
    ///
    /// Used by: the head, and AnswerSheetTests.
    static func noteText(_ parts: [AnswerSheetNotePart]) -> Text {
        parts.reduce(Text(verbatim: "")) { note, part in
            switch part {
            case .plain(let words): Text("\(note)\(Text(verbatim: words))")
            case .axisName(let name): Text("\(note)\(Text(verbatim: name).fontWeight(.semibold))")
            }
        }
    }

    /// The tips as drawn: the lightbulb beside the first only, so two tips read as one
    /// note.
    ///
    /// CHOICE: a third tip stops the app rather than being dropped, because choosing the
    /// two is the caller's.
    ///
    /// Used by: the init, and AnswerSheetTests.
    nonisolated static func drawnTips(_ tips: [String]) -> [AnswerSheetTip] {
        precondition(tips.count <= 2, "a sheet shows at most two tips, not \(tips.count)")
        return tips.enumerated().map { index, text in
            AnswerSheetTip(text: text, hasLightbulb: index == 0)
        }
    }
}
