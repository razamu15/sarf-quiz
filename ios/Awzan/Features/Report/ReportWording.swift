// The report form's words, and the text a report is sent as.

import Foundation

/// Every word the report form shows, and how a report reads in the sheet it lands in.
///
/// Used by: ReportForm, MoreAboutSection (the row), ChartTableSection (the line), QuizBarSection and
/// QuizAnswerSheetSection (the buttons), ReportDestination (the sent text); ReportTests.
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
    /// The question's icon button in the quiz bar, spoken.
    static let questionButton = "Report a problem"
    /// The button at the end of the open answer sheet.
    static let answerSheetButton = "Report an error"
    static let questionIcon = "exclamationmark.bubble"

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
    ///     .question   →  ["Word تَنْصُرُ", "Break down the word", "Not answered yet"]
    ///                    ["Word تَنْصُرُ", "Break down the word", "Marked wrong",
    ///                     "Form — you said Form I.", "Pronoun — you said she; it is you (m)."]
    static func details(of subject: ReportSubject) -> [String] {
        switch subject {
        case .app:
            return ["From More"]
        case .chart(let chart):
            return [[chart.citation.map { "Verb \($0)" }, "root \(chart.rootLetters)"].compactMap { $0 }.joined(separator: " · "),
                    "Chart \(chart.chartTitle)"]
        case .question(let question):
            return [line(of: question.card), question.quizName] + lines(of: question.answer)
        }
    }

    /// The card's line: the word, or what the card described.
    private static func line(of card: ReportedCard) -> String {
        switch card {
        case .word(let word): "Word \(word)"
        case .described(let description): "Card \(description)"
        }
    }

    /// The answer's lines: the verdict, then what was given beside what is right, as
    /// Results' miss cards say it.
    ///
    ///     nil                                  Not answered yet
    ///     choice, wrong                        Marked wrong · You said ism fāʿil — it is ism mafʿūl.
    ///     typed, right                         Marked right · You wrote يَنْصُرُ.
    ///     parse, the Pronoun row wrong         Marked wrong · Form — you said Form I. · Pronoun — you said she; it is you (m).
    private static func lines(of answer: ReportedAnswer?) -> [String] {
        switch answer {
        case nil:
            return [notAnsweredYet]
        case .choice(let isCorrect, let picked, let right):
            return [verdict(isCorrect), sentence("You said \(listed(picked))", isCorrect: isCorrect, right: right, joiner: " — it is ")]
        case .typed(let isCorrect, let text, let accepted):
            return [verdict(isCorrect), sentence("You wrote \(text)", isCorrect: isCorrect, right: [accepted], joiner: " — it is ")]
        case .parse(let isCorrect, let rows):
            return [verdict(isCorrect)] + rows.map { row in
                sentence("\(row.name) — you said \(listed(row.picked))", isCorrect: row.isCorrect, right: row.right, joiner: "; it is ")
            }
        }
    }

    static let notAnsweredYet = "Not answered yet"

    private static func verdict(_ isCorrect: Bool) -> String {
        isCorrect ? "Marked right" : "Marked wrong"
    }

    /// What was given, with what is right after it only when the grader marked it wrong.
    private static func sentence(_ given: String, isCorrect: Bool, right: [String], joiner: String) -> String {
        isCorrect ? "\(given)." : "\(given)\(joiner)\(listed(right))."
    }

    /// Names joined as a sentence lists them: "she", "she and you (m)", "he, she and you (m)".
    private static func listed(_ names: [String]) -> String {
        guard let last = names.last else { return "" }
        let rest = names.dropLast()
        return rest.isEmpty ? last : "\(rest.joined(separator: ", ")) and \(last)"
    }
}
