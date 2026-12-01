// The words the stats segment writes that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.

import Foundation
import SarfCore
import SarfQuiz

/// The stats segment's own sentences and labels, and how it writes a count, a
/// percentage or a day. The names of what a question asks (Voice, Form VII, Parse
/// the word) are the glossary's.
///
/// Used by: the StatsWording extensions on the model's figures, the stats
/// segment and its sections; StatsWordingTests.
// FUTURE FIX, one count and percent rule: the stats write a count and a percentage
// with HomeWording's count(_:) and percent(_:). Both belong in a file the screens share.
enum StatsWording {
    // MARK: The whole segment

    static let loading = "Reading your history…"
    static let noHistoryTitle = "No quizzes yet"
    static let noHistoryExplanation =
        "Your accuracy, your streak, your weak spots and your most common mistakes show up here after your first quiz."
    static let readFailed = "Your history couldn't be read. Try again in a moment."

    // MARK: The overview

    static let accuracyCaption = "accuracy"
    static let streakCaption = "streak"
    // CHOICE: a figure with no value is a dash in faint ink, never a 0, as Home's strip has it.
    /// What stands in the accuracy tile when there is no answer to count.
    static let noAccuracy = "—"

    /// The quizzes tile's caption: `quiz`, or `quizzes`.
    ///
    /// Used by: Figures.overviewTiles.
    static func quizzesCaption(_ count: Int) -> String { count == 1 ? "quiz" : "quizzes" }

    /// The questions tile's caption: `question`, or `questions`.
    ///
    /// Used by: Figures.overviewTiles.
    static func questionsCaption(_ count: Int) -> String { count == 1 ? "question" : "questions" }

    /// The streak tile's figure: `1 day`, `6 days`, `0 days`.
    ///
    /// Used by: Figures.overviewTiles.
    static func days(_ count: Int) -> String { "\(HomeWording.count(count)) \(count == 1 ? "day" : "days")" }

    /// The streak tile's second line: `best 14`.
    ///
    /// Used by: Figures.overviewTiles.
    static func bestStreak(_ days: Int) -> String { "best \(HomeWording.count(days))" }

    // MARK: The trend

    /// The trend's heading: `Last 30 days`.
    static let trendHeading = "Last \(StatsModel.trendDayCount) days"
    static let trendGapNote = "A day with no answers leaves a gap, never 0%."
    static let noAnswersInTrend = "No answers in the last \(StatsModel.trendDayCount) days."
    static let weeksHeading = "Quizzes per week"
    static let noQuizzesInWeeks = "No quizzes in the last \(StatsModel.trendWeekCount) weeks."

    /// What a screen reader says for the trend line.
    ///
    ///     Accuracy on 12 of the last 30 days, from 52% to 91%.
    ///
    /// Used by: Figures.trendPanel.
    static func trendSummary(daysWithAnswers: Int, lowest: Accuracy, highest: Accuracy) -> String {
        "Accuracy on \(daysWithAnswers) of the last \(StatsModel.trendDayCount) days, "
            + "from \(HomeWording.percent(lowest)) to \(HomeWording.percent(highest))."
    }

    /// What a screen reader says for the week bars.
    ///
    ///     Quizzes per week over the last 8 weeks, oldest first: 3, 0, 5, 4, 2, 6, 1, 3.
    ///
    /// Used by: Figures.weekPanel.
    static func weeksSummary(_ counts: [Int]) -> String {
        "Quizzes per week over the last \(StatsModel.trendWeekCount) weeks, oldest first: "
            + counts.map(String.init).joined(separator: ", ") + "."
    }

    // CHOICE: dates are written day first, `3 Nov`, as the design writes them,
    // whatever the phone's region, as Home writes its counts the one way too.
    /// The locale every date on the segment is written in, the trend's axis included.
    ///
    /// Used by: weekLabel, countingSince; the trend section, for its chart.
    static let dateLocale = Locale(identifier: "en_GB")

    // CHOICE: eight labels of day and month don't fit under eight bars, so the month
    // is named only where it changes.
    /// A week's label under its bar: the day it starts in the stats' calendar, with
    /// its month when `namesMonth`.
    ///
    ///     11 Oct · 18 · 25 · 1 Nov · 8 · 15 · 22 · 29
    ///
    /// Used by: Figures.weekPanel.
    static func weekLabel(_ weekStart: Date, namesMonth: Bool, calendar: Calendar) -> String {
        let day = Date.FormatStyle(locale: dateLocale, calendar: calendar, timeZone: calendar.timeZone).day()
        return weekStart.formatted(namesMonth ? day.month(.abbreviated) : day)
    }

    // MARK: Weak spots

    static let weakSpotsHeading = "Weak spots"
    static let drillTheseNow = "Drill these now"
    static let resetWeakSpots = "Reset weak spots"
    static let resetQuestion = "Reset weak spots?"
    static let resetExplanation = "No questions are deleted and no other number changes. "
        + "Weak spots will count only the answers you give from now on."
    static let resetConfirm = "Reset"
    static let resetCancel = "Cancel"

    // CHOICE: the row's short name, as a bar's label has little room: "Who the doer
    // can be · Form VII" is cut short beside its bar, "Doer · Form VII" is not.
    /// A weak spot's bar label: the glossary's short name of the row, then its form.
    ///
    ///     voice · VII   Voice · Form VII
    ///     doer · VII    Doer · Form VII
    ///
    /// Used by: Figures.weakSpotBars, drillsTheWeakest(_:).
    static func weakSpotLabel(_ spot: JudgementCategoryInForm) -> String {
        "\(spot.judgementCategory.shortLabel) · \(spot.form.name)"
    }

    /// A weak spot's line under its label: `12 of 31 right`.
    ///
    /// Used by: Figures.weakSpotBars.
    static func rightOutOf(_ accuracy: Accuracy) -> String {
        "\(HomeWording.count(accuracy.correct)) of \(HomeWording.count(accuracy.answered)) right"
    }

    /// How weak spots appear, while there are none.
    ///
    /// Used by: Figures.weakSpotsEmptyLine.
    static let noWeakSpots = "A weak spot shows here once one kind of question has "
        + "\(StatsModel.weakSpotMinimumAnswers) answers in one form."

    /// The line saying weak spots count from a reset: `Counting answers since 3 Nov at 21:40.`
    ///
    /// Used by: Figures.weakSpotsCountingLine.
    static func countingSince(_ date: Date, calendar: Calendar) -> String {
        let style = Date.FormatStyle(locale: dateLocale, calendar: calendar, timeZone: calendar.timeZone)
            .day().month(.abbreviated).hour().minute()
        return "Counting answers since \(date.formatted(style))."
    }

    /// Under Drill these now: which spot it drills.
    ///
    ///     Drills Voice · Form VII, the weakest.
    ///
    /// Used by: the weak spots section, through StatsModel.drillLine.
    static func drillsTheWeakest(_ spot: JudgementCategoryInForm) -> String {
        "Drills \(weakSpotLabel(spot)), the weakest."
    }

    // MARK: The breakdown

    static let neverMerged = "Reading and writing are never merged into one number."

    /// What a quiz type's bars say when it has no answer.
    ///
    ///     No answers in Match the meaning yet.
    ///
    /// Used by: Figures.breakdownEmptyLine(in:).
    static func noAnswers(in quizType: QuizType) -> String {
        "No answers in \(quizType.term.english) yet."
    }

    /// The line under a group some answers were left out of.
    ///
    ///     1   1 answer from an older version isn't shown.
    ///     3   3 answers from an older version aren't shown.
    ///
    /// Used by: Figures.barGroups(in:), Figures.weakSpotsUnknownLine.
    static func unknownValueLine(_ count: Int) -> String {
        count == 1 ? "1 answer from an older version isn't shown."
            : "\(HomeWording.count(count)) answers from an older version aren't shown."
    }

    /// The verbs' line while no verb has enough answers to be weighed.
    ///
    /// Used by: Figures.barGroups(in:).
    static let noVerbWeighedYet =
        "A verb shows here once it has \(StatsModel.verbMinimumAnswers) answers in this quiz type."

    /// The verbs' heading: the weakest few.
    ///
    /// Used by: Figures.barGroups(in:).
    static let weakestVerbsHeading = "Weakest verbs"

    /// A bar label for a verb whose root is no longer in the app's verbs.
    ///
    /// Used by: Figures.barGroups(in:).
    static let verbNoLongerInTheApp = "a verb no longer in the app"

    // MARK: The most common mistakes

    static let mistakesHeading = "Most common mistakes"
    static let noMistakes = "No mistakes on record yet."

    /// How often a mistake was made: `9×`.
    ///
    /// Used by: Figures.mistakeLines.
    static func timesMade(_ count: Int) -> String { "\(HomeWording.count(count))×" }

    /// The line under the mistakes when some questions couldn't be read.
    ///
    ///     2 questions from an older version aren't counted here.
    ///
    /// Used by: Figures.mistakesUnreadableLine.
    static func unreadableLine(_ count: Int) -> String {
        count == 1 ? "1 question from an older version isn't counted here."
            : "\(HomeWording.count(count)) questions from an older version aren't counted here."
    }

    /// The line saying the mistakes are counted over the latest questions only.
    ///
    /// Used by: Figures.mistakesWindowLine.
    static let mistakesWindow =
        "Counted over your latest \(HomeWording.count(StatsSnapshot.mistakeQuestionLimit)) questions with a mistake."
}
