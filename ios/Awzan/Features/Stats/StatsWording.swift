// The words the stats segment writes that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.

import Foundation
import SarfCore
import SarfQuiz

/// The stats segment's own sentences and labels, and how it writes a day. A count
/// and a percentage are written by NumberWording. The names of what a question asks
/// (Voice, Form VII, Break down the word) are the glossary's.
///
/// Used by: the StatsWording extensions on the model's figures, the stats
/// segment and its sections; StatsWordingTests.
enum StatsWording {
    // MARK: The whole segment

    static let loading = "Reading your history…"
    static let noHistoryTitle = "No quizzes yet"
    static let noHistoryExplanation =
        "Your most common mistakes, your weak spots and your accuracy show up here after your first quiz."
    static let readFailed = "Your history couldn't be read. Try again in a moment."

    // MARK: The overview

    static let accuracyCaption = "accuracy"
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

    // CHOICE: dates are written day first, `3 Nov`, as the design writes them,
    // whatever the phone's region, as NumberWording writes counts the one way too.
    /// The locale every date on the segment is written in.
    ///
    /// Used by: countingSince.
    static let dateLocale = Locale(identifier: "en_GB")

    // MARK: Weak spots

    static let weakSpotsHeading = "Where you're weak"
    static let mapHeadingDetail = "% right, by form"
    static let drillTheseNow = "Drill these now"
    static let resetMistakesAndWeakSpots = "Reset mistakes and weak spots"
    static let resetQuestion = "Reset mistakes and weak spots?"
    static let resetExplanation = "No questions are deleted, and your totals stay. "
        + "Common mistakes, weak spots and pronouns will count only the answers you give from now on."
    static let resetConfirm = "Reset"
    static let resetCancel = "Cancel"

    // CHOICE: the row's short name, as the line under Drill these now has little
    // room: "Voice · Form VII", not the row's long label.
    /// A weak spot named: the glossary's short name of the row, then its form.
    ///
    ///     voice · VII               Voice · Form VII
    ///     doer · VII, .subject      Subject · Form VII
    ///
    /// Used by: drillsTheWeakest(_:doerRowName:).
    static func weakSpotLabel(_ spot: JudgementCategoryInForm, doerRowName: DoerRowName) -> String {
        "\(spot.judgementCategory.shortLabel(doerRowName: doerRowName)) · \(spot.form.name)"
    }

    /// How many were right of how many: `12 of 31 right`.
    ///
    /// Used by: mapCellSpoken, pronounCellSpoken.
    static func rightOutOf(_ accuracy: Accuracy) -> String {
        "\(NumberWording.count(accuracy.correct)) of \(NumberWording.count(accuracy.answered)) right"
    }

    /// What the map says while no cell has enough answers to be weighed.
    ///
    /// Used by: Figures.weakSpotsEmptyLine.
    static let noWeakSpots = "A square fills in once one kind of question has "
        + "\(StatsModel.weakSpotMinimumAnswers) answers in one form."

    /// The key under the map and the pronoun chart.
    ///
    /// Used by: the weak spots section, the pronoun section.
    @MainActor static var accuracyKey: AccuracyMapKey {
        AccuracyMapKey(weak: "weak", strong: "strong (90%+)",
                       tooFew: "under \(StatsModel.weakSpotMinimumAnswers) answers")
    }

    /// What a screen reader says for one cell of the map.
    ///
    ///     voice · VII, 12 of 31    Voice in Form VII: 39%, 12 of 31 right
    ///     voice · IX, 4 answers    Voice in Form IX: only 4 answers
    ///
    /// Used by: Figures.mapRows.
    static func mapCellSpoken(_ spot: JudgementCategoryInForm, accuracy: Accuracy, doerRowName: DoerRowName) -> String {
        let place = "\(spot.judgementCategory.shortLabel(doerRowName: doerRowName)) in \(spot.form.name)"
        guard accuracy.answered >= StatsModel.weakSpotMinimumAnswers else {
            return "\(place): only \(NumberWording.count(accuracy.answered)) "
                + (accuracy.answered == 1 ? "answer" : "answers")
        }
        return "\(place): \(NumberWording.percent(accuracy)), \(rightOutOf(accuracy))"
    }

    // MARK: The pronoun chart

    /// The pronoun chart's heading.
    ///
    ///     .pronoun   By pronoun
    ///     .subject   By subject
    ///
    /// Used by: StatsPronounSection.
    static func pronounHeading(_ doerRowName: DoerRowName) -> String {
        switch doerRowName {
        case .pronoun: return "By pronoun"
        case .subject: return "By subject"
        }
    }

    static let pronounHeadingDetail = "% right, by pronoun"
    static let singular = "singular"
    static let dual = "dual"
    static let plural = "plural"

    // CHOICE: the rows of a conjugation table, the 1st person's two pronouns in one
    // row with no dual, as the student reads them in Tables.
    /// The pronoun chart's rows: a label, then the singular, dual and plural pronoun.
    ///
    /// Used by: Figures.pronounRows.
    static let pronounChartLayout: [(label: String, slots: [PronounSlot?])] = [
        ("3rd m", [.p3ms, .p3md, .p3mp]),
        ("3rd f", [.p3fs, .p3fd, .p3fp]),
        ("2nd m", [.p2ms, .p2md, .p2mp]),
        ("2nd f", [.p2fs, .p2fd, .p2fp]),
        ("1st", [.p1s, nil, .p1p]),
    ]

    /// What the pronoun chart says while no pronoun has an answer.
    ///
    /// Used by: Figures.pronounChartEmptyLine.
    static let noDoerAnswers = "Break down the word's doer row fills this in."

    /// What a screen reader says for one pronoun.
    ///
    ///     p2md, 9 of 17   you two (m): 53%, 9 of 17 right
    ///     p1s, 3 answers  I: only 3 answers
    ///
    /// Used by: Figures.pronounRows.
    static func pronounCellSpoken(_ slot: PronounSlot, accuracy: Accuracy) -> String {
        guard accuracy.answered >= StatsModel.weakSpotMinimumAnswers else {
            return "\(slot.term.english): only \(NumberWording.count(accuracy.answered)) "
                + (accuracy.answered == 1 ? "answer" : "answers")
        }
        return "\(slot.term.english): \(NumberWording.percent(accuracy)), \(rightOutOf(accuracy))"
    }

    /// The line saying the figures count from a reset: `Counting answers since 3 Nov at 21:40.`
    ///
    /// Used by: Figures.countingLine.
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
    static func drillsTheWeakest(_ spot: JudgementCategoryInForm, doerRowName: DoerRowName) -> String {
        "Drills \(weakSpotLabel(spot, doerRowName: doerRowName)), the weakest."
    }

    /// The line under the map or the pronoun chart when some answers were left out.
    ///
    ///     1   1 answer from an older version isn't shown.
    ///     3   3 answers from an older version aren't shown.
    ///
    /// Used by: Figures.weakSpotsUnknownLine, Figures.pronounChartUnknownLine.
    static func unknownValueLine(_ count: Int) -> String {
        count == 1 ? "1 answer from an older version isn't shown."
            : "\(NumberWording.count(count)) answers from an older version aren't shown."
    }

    // MARK: The most common mistakes

    static let mistakesHeading = "Your common mistakes"
    static let noMistakes = "No mistakes on record yet."
    /// Under the mistakes after a reset, while no answer since has a mistake.
    static let noMistakesSinceReset = "No mistakes since the reset."

    /// How often a mistake was made: `9×`.
    ///
    /// Used by: Figures.mistakeCards.
    static func timesMade(_ count: Int) -> String { "\(NumberWording.count(count))×" }

    /// Beside how often: out of how many mistakes of its kind.
    ///
    ///     14, voice, 38             of 38 voice mistakes
    ///     1, doer, 1, .pronoun      of 1 pronoun mistake
    ///
    /// Used by: Figures.mistakeCards.
    static func ofKind(_ total: Int, _ category: JudgementCategory, doerRowName: DoerRowName) -> String {
        let name = category.shortLabel(doerRowName: doerRowName).lowercased()
        return "of \(NumberWording.count(total)) \(name) \(total == 1 ? "mistake" : "mistakes")"
    }

    /// What a screen reader says for a mistake card's top.
    ///
    ///     Voice: said maʿrūf, was majhūl. 14 times, of 38 voice mistakes.
    ///
    /// Used by: Figures.mistakeCards.
    static func mistakeSpoken(_ category: JudgementCategory, said: MistakeCard.Side, was: MistakeCard.Side,
                              count: Int, total: Int, doerRowName: DoerRowName) -> String {
        "\(category.shortLabel(doerRowName: doerRowName)): said \(said.text), was \(was.text). "
            + "\(NumberWording.count(count)) \(count == 1 ? "time" : "times"), "
            + "\(ofKind(total, category, doerRowName: doerRowName))."
    }

    /// Where the example word sits in the table, under it.
    ///
    ///     Form I · muḍāriʿ · هِيَ
    ///     Form I                     a derived noun, which has no tense
    ///
    /// Used by: Figures.mistakeCards.
    static func whereFrom(_ wordSpec: WordSpec) -> String {
        [wordSpec.form.name, wordSpec.tense?.term.english, wordSpec.slot?.term.arabic]
            .compactMap { $0 }.joined(separator: " · ")
    }

    /// Show all, under the first mistake cards: `Show all 12 mistakes`.
    ///
    /// Used by: the mistakes section.
    static func showAllMistakes(_ count: Int) -> String { "Show all \(NumberWording.count(count)) mistakes" }

    /// The line under the mistakes when some questions couldn't be read.
    ///
    ///     2 questions from an older version aren't counted here.
    ///
    /// Used by: Figures.mistakesUnreadableLine.
    static func unreadableLine(_ count: Int) -> String {
        count == 1 ? "1 question from an older version isn't counted here."
            : "\(NumberWording.count(count)) questions from an older version aren't counted here."
    }

    /// The line saying the mistakes are counted over the latest questions only.
    ///
    /// Used by: Figures.mistakesWindowLine.
    static let mistakesWindow =
        "Counted over your latest \(NumberWording.count(StatsSnapshot.mistakeQuestionLimit)) questions with a mistake."
}
