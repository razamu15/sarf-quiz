// A problem the student reports: what it is about, what kind it is, and their note.

import Foundation

/// One report, as the form sends it. Only what the form shows goes out: no name,
/// no device id.
///
///     subject  .app                      category .typo   note "Licences says Newsreadr"
///     subject  .question(تُسَمِّجِينَ …)   category .wrongAnswerMarked
///
/// Used by: ReportModel (builds it on Send), ReportDestination (turns it into form fields);
/// ReportTests.
struct ProblemReport: Equatable {
    let subject: ReportSubject
    let category: ReportCategory
    /// What the student typed; empty when they typed nothing.
    let note: String
    /// Nil when the bundle doesn't record a version; the report says so rather than guess.
    let appVersion: MoreModel.AppVersion?
}

/// What a report is about. From More it is the app as a whole; from a question or a
/// Tables chart it carries what the student saw.
///
/// Used by: ProblemReport, ReportModel, ReportForm (the "Sent with your report" box).
enum ReportSubject: Equatable {
    /// Opened from More: nothing is known but the version.
    case app
    /// Opened from a question, with what was on screen.
    case question(ReportedQuestion)
    /// Opened under a Tables chart.
    case chart(ReportedChart)
}

/// A Tables chart as the student saw it.
///
///     root نصر · citation "نَصَرَ يَنْصُرُ" · chart "Form I · māḍī · maʿrūf"
///
/// Used by: ReportSubject.chart; ChartTableSection builds it.
struct ReportedChart: Equatable {
    /// The root's three letters, which name the verb even when the engine has no citation.
    let rootLetters: String
    /// Nil when the engine can't write one for this form.
    let citation: String?
    /// The chart's own line: "Form I · māḍī · maʿrūf".
    let chartTitle: String
}

/// A question as the student saw it, written out as the text the form shows and sends.
///
///     word تُسَمِّجِينَ · quiz "Break down the word" · row "Pronoun"
///     picked ["they two (m) هُمَا"] · app said ["you (f) أَنْتِ"]
///
/// Used by: ReportSubject.question.
struct ReportedQuestion: Equatable {
    let word: String
    let quizName: String
    /// The row the student was looking at; nil for a question with no rows.
    let rowName: String?
    let picked: [String]
    let appSaid: [String]
}

/// What kind of problem it is. The order is the form's.
///
/// Used by: ReportForm (one chip each), ProblemReport; ReportTests.
enum ReportCategory: CaseIterable, Equatable {
    case wrongAnswerMarked
    case wrongWord
    case wrongTip
    case typo
    case other
}
