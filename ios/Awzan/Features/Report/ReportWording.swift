// The report form's words, and the text a report is sent as.

import Foundation

/// Every word the report form shows, and how a report reads in the sheet it lands in.
///
/// Used by: ReportForm, MoreAboutSection (the row), ChartTableSection (the line), ReportDestination
/// (the sent text); ReportTests.
enum ReportWording {
    static let title = "Report a problem"
    static let cancel = "Cancel"
    static let moreRow = "Report a problem"
    static let moreRowSubtitle = "A wrong answer, word, tip or typo"
    static let detailsHeading = "Sent with your report"
    static let categoryHeading = "What is wrong?"
    static let notePlaceholder = "Tell us more (optional)"
    static let privacyLine = "Nothing else is sent: no name, no device id."
    static let send = "Send"
    static let sending = "Sending…"
    static let sent = "Thank you. Your report is on its way."
    static let failed = "It didn't send. Check your connection and try again."
    static let notSetUp = "Reports can't be sent from this build yet."
    static let close = "Close"
    static let chartLine = "Something wrong in this chart?"
    static let chartLink = "Report it"

    /// The chip's words for a category.
    static func label(of category: ReportCategory) -> String {
        switch category {
        case .wrongAnswerMarked: "Wrong answer marked"
        case .wrongWord: "Wrong word"
        case .wrongTip: "Tip is wrong"
        case .typo: "Typo"
        case .other: "Other"
        }
    }

    // A fixed name per category, apart from the chip's words, so the sheet's column
    // stays sortable if a chip is reworded.
    /// The category as the sheet records it.
    static func sentName(of category: ReportCategory) -> String {
        switch category {
        case .wrongAnswerMarked: "wrong-answer-marked"
        case .wrongWord: "wrong-word"
        case .wrongTip: "wrong-tip"
        case .typo: "typo"
        case .other: "other"
        }
    }

    /// The lines of the "Sent with your report" box, which are also what is sent.
    ///
    ///     .app        →  ["From More"]
    ///     .chart      →  ["Verb نَصَرَ يَنْصُرُ · root نصر", "Chart Form I · māḍī · maʿrūf"]
    ///     .question   →  ["Word تُسَمِّجِينَ", "Break down the word · Pronoun",
    ///                     "You picked: they two (m) هُمَا", "The app said: you (f) أَنْتِ"]
    static func details(of subject: ReportSubject) -> [String] {
        switch subject {
        case .app:
            return ["From More"]
        case .chart(let chart):
            return [[chart.citation.map { "Verb \($0)" }, "root \(chart.rootLetters)"].compactMap { $0 }.joined(separator: " · "),
                    "Chart \(chart.chartTitle)"]
        case .question(let question):
            return ["Word \(question.word)",
                    [question.quizName, question.rowName].compactMap { $0 }.joined(separator: " · "),
                    "You picked: \(question.picked.joined(separator: ", "))",
                    "The app said: \(question.appSaid.joined(separator: ", "))"]
        }
    }
}
