// The words the Quiz screen, its sections and its model write that the glossary doesn't
// have, kept apart from the views so they can be tested without drawing anything.

import SarfQuiz

extension String {
    // CHOICE: the quiz quotes a meaning itself rather than calling Tables' wording, so
    // no screen reads another screen's file.
    // FUTURE FIX, one quoting rule: Tables' `quotedAsMeaning` and the answer sheet's
    // `QuizCopy.quotedReading` quote a meaning the same way. The three belong in one
    // file the screens share.

    /// A gloss or an English reading as a prompt card shows it, in curly quotation marks.
    ///
    ///     to help   →   “to help”
    ///
    /// Used by: QuizWordPrompt, QuizSpecPrompt, QuizMeaningPrompt,
    /// QuizDerivedRequestPrompt and QuizDerivedWordPrompt, for the line under the word.
    var quotedOnPromptCard: String { "“\(self)”" }
}

extension WordSpec {
    // CHOICE: the tiles are read off the word spec's root key, not off the Root looked
    // up in the lexicon. The key is the root's three letters joined, and a section
    // calls no service.

    /// The root's letters, one per tile, first letter first.
    ///
    ///     نصر   →   ن  ص  ر
    ///
    /// Used by: QuizSpecPrompt and QuizMeaningPrompt, for the root tiles.
    var rootLetters: [String] { rootKey.map(String.init) }
}

// CHOICE: the sentences and button words are one table of text, as TablesCopy is,
// so every word the quiz prints that the glossary lacks can be read in one place.
/// The Quiz screen's own sentences and button words.
///
///     count(now: 2, total: 10)                                  3 of 10
///     rowsMissed(rightCount: 4, missedLabels: ["Who the doer can be"])
///                                                               Four rows right · Who the doer can be missed.
///     divergesAt(3)                                             It diverges at letter 4.
///
/// Used by: QuizModel (the bar, the dropped rows, the answer sheet), QuizCopyTests.
/// Its button words are built for the Quiz screen's bar, Check and sheet.
enum QuizCopy {
    // MARK: The bar

    /// Where a run of a set length stands, `now` counted from 0.
    ///
    ///     count(now: 2, total: 10)   →   3 of 10
    ///
    /// Used by: QuizModel.barProgress.
    static func count(now: Int, total: Int) -> String {
        "\(now + 1) of \(total)"
    }

    /// The small button on an endless run's bar.
    ///
    /// Used by: QuizCopyTests. Built for the Quiz screen's bar.
    static let endQuiz = "End quiz"

    /// What VoiceOver says for the bar's ✕.
    ///
    /// Used by: QuizCopyTests. Built for the Quiz screen's bar.
    static let quit = "Quit"

    /// Why a parse row the session dropped is not asked, after the row's name:
    /// `Voice — no word fits every row`.
    ///
    /// Used by: QuizModel.DroppedRow.
    static let droppedRowReason = "no word fits every row"

    // MARK: Answering

    /// The button that grades a parse card, a typed word or a many-pick choice.
    ///
    /// Used by: QuizCopyTests. Built for the Quiz screen's Check.
    static let check = "Check"

    // MARK: The answer sheet

    /// The verdict word beside ✓.
    ///
    /// Used by: QuizModel.AnswerSheetContent.verdictWord.
    static let correct = "Correct"

    /// The verdict word beside ✕.
    ///
    /// Used by: QuizModel.AnswerSheetContent.verdictWord.
    static let notQuite = "Not quite"

    // CHOICE: the rows missed are named, and the line ends "missed". The design's
    // sample, "… Who the doer can be missed one.", counts the one right chip left
    // unpicked; a row can also be missed by a wrong pick, which "one" would misname.
    /// The line under ✕ on a parse card: how many rows were right, in words, and
    /// the labels of the rows missed, in card order.
    ///
    ///     4, [Who the doer can be]          Four rows right · Who the doer can be missed.
    ///     3, [Tense, Who the doer can be]   Three rows right · Tense and Who the doer can be missed.
    ///     0, [Form, Tense, Voice]           No rows right · Form, Tense and Voice missed.
    ///
    /// Used by: QuizModel.answerSheet.
    static func rowsMissed(rightCount: Int, missedLabels: [String]) -> String {
        guard let lastMissed = missedLabels.last else {
            preconditionFailure("a card with no row missed has no line naming the rows missed")
        }
        let rowsRight: String
        // A wrong card has at most four of its five rows right.
        switch rightCount {
        case 0: rowsRight = "No rows right"
        case 1: rowsRight = "One row right"
        case 2: rowsRight = "Two rows right"
        case 3: rowsRight = "Three rows right"
        case 4: rowsRight = "Four rows right"
        default: preconditionFailure("a parse card has five rows at most, so a wrong one has at most four right, not \(rightCount)")
        }
        let missed = missedLabels.count == 1
            ? lastMissed
            : missedLabels.dropLast().joined(separator: ", ") + " and " + lastMissed
        return "\(rowsRight) · \(missed) missed."
    }

    /// The label of the typed word in a typed miss.
    ///
    /// Used by: QuizCopyTests. Built for the Quiz screen's diff.
    static let typedLabel = "You wrote"

    /// The label of the right word in a typed miss.
    ///
    /// Used by: QuizCopyTests. Built for the Quiz screen's diff.
    static let expectedLabel = "Correct"

    // FUTURE FIX, the diff names the marks: when the two letters differ in one ḥaraka
    // alone, the note could say which ("you wrote a fatḥa, it takes a ḍamma"), from a
    // small table of the marks. Today it names only the letter.
    /// The note under a typed miss, naming the letter where the two words first
    /// differ, counted from 1. `divergeAt` is counted from 0.
    ///
    ///     divergesAt(3)   →   It diverges at letter 4.
    ///
    /// Used by: QuizModel.answerSheet.
    static func divergesAt(_ divergeAt: Int) -> String {
        "It diverges at letter \(divergeAt + 1)."
    }

    /// The small button in the sheet's head that opens the chart.
    ///
    /// Used by: QuizCopyTests. Built for the Quiz screen's sheet.
    static let fullTable = "Full table"

    /// The sheet's button while another question follows.
    ///
    /// Used by: QuizModel.AnswerSheetContent.continueLabel.
    static let continueToNextQuestion = "Continue"

    /// The sheet's button on the last question.
    ///
    /// Used by: QuizModel.AnswerSheetContent.continueLabel.
    static let seeResults = "See results"

    /// One reading of the word, as the sheet shows it, in curly quotation marks.
    ///
    ///     she helps / will help   →   “she helps / will help”
    ///
    /// Used by: QuizModel.answerSheet, for each reading.
    static func quotedReading(_ reading: String) -> String {
        "“\(reading)”"
    }

    /// One tip as the sheet prints it: the rule, then its Arabic example after a
    /// space when it has one.
    ///
    ///     mudari-prefix-letters   Every muḍāriʿ opens with one of أ ن ي ت, … whatever else it looks like. أَنَيْتُ
    ///
    /// Used by: QuizModel.answerSheet, for each tip.
    static func tipLine(_ tip: Tip) -> String {
        guard let arabicExample = tip.arabicExample else { return tip.english }
        return "\(tip.english) \(arabicExample)"
    }
}
