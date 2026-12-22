// The words the Quiz screen, its sections and its model write that the glossary doesn't have.

import SarfCore
import SarfQuiz
import SarfTips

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
// so every word the quiz prints that the glossary lacks can be read in one place. The
// Explain card's are in QuizCopy+WhyCard.swift.
/// The Quiz screen's own sentences and button words.
///
///     count(now: 2, total: 10)                                  3 of 10
///     mistakeCount(2)                                           2 mistakes
///     divergesAt(3)                                             It diverges at letter 4.
///     lettersDiffer(3)                                          3 letters differ.
///
/// Used by: QuizModel (the bar, the dropped rows, the answer sheet); the Quiz screen and its sections (the bar, the Quit alert, Check, the
/// sheet, the typed field and the Full table peek); QuizCopyTests; Results, where
/// it shows what the quiz showed (a tip's line, the peek's heads).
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
    /// Used by: QuizBarSection, QuizCopyTests.
    static let endQuiz = "End quiz"

    // CHOICE: one word for ✕ and the alert's destructive button, as both say the
    // same thing: leave the quiz.
    /// What VoiceOver says for the bar's ✕, and the Quit alert's button that quits.
    ///
    /// Used by: QuizBarSection, the Quiz screen's Quit alert, QuizCopyTests.
    static let quit = "Quit"

    /// The alert ✕ shows once something is answered.
    ///
    /// Used by: the Quiz screen's Quit alert, QuizCopyTests.
    static let quitAlertTitle = "Quit this quiz?"

    /// The Quit alert's button that stays in the quiz.
    ///
    /// Used by: the Quiz screen's Quit alert, QuizCopyTests.
    static let cancel = "Cancel"

    /// Why a parse row the session dropped is not asked, after the row's name:
    /// `Voice — no word fits every row`.
    ///
    /// Used by: QuizModel.DroppedRow.
    static let droppedRowReason = "no word fits every row"

    // MARK: Answering

    /// The button that grades a parse card, a typed word or a many-pick choice.
    ///
    /// Used by: the Quiz screen's Check, QuizCopyTests.
    static let check = "Check"

    /// How many of a missed row's right answers were found, after its label.
    ///
    ///     found(1, of: 2)   →   1 of 2 found
    ///
    /// Used by: QuizModel.ShownParseRow.foundCount; QuizCopyTests.
    static func found(_ count: Int, of right: Int) -> String {
        "\(count) of \(right) found"
    }

    /// The line under the card once a parse card with a mistake is checked.
    ///
    /// Used by: QuizModel.checkedHint(hasWhyButtons:); QuizCopyTests.
    static let tapAMistake = "Tap a mistake to see why."

    // MARK: The write-the-word card

    /// The line over the facts of the word to write, saying the word is all of them.
    ///
    /// Used by: QuizSpecPrompt, QuizCopyTests.
    static let specFactsLabel = "Write the word that is all of these"

    /// The name of the fact list's last row, the person the word is about: the same
    /// word the parse card's doer row has.
    ///
    ///     .pronoun   Pronoun
    ///     .subject   Subject
    ///
    /// Used by: QuizSpecPrompt.facts, QuizCopyTests.
    static func specDoerLabel(_ doerRowName: DoerRowName) -> String {
        doerRowName.word
    }

    // MARK: The answer sheet

    /// The verdict word beside ✓.
    ///
    /// Used by: QuizModel.AnswerSheetContent.verdictWord.
    static let correct = "Correct"

    /// The verdict word beside ✕.
    ///
    /// Used by: QuizModel.AnswerSheetContent.verdictWord.
    static let notQuite = "Not quite"

    /// The line under ✕ on a parse card: how many rows were wrong.
    ///
    ///     1   1 mistake
    ///     3   3 mistakes
    ///
    /// Used by: QuizModel.mistakeCount(in:); QuizCopyTests.
    static func mistakeCount(_ count: Int) -> String {
        precondition(count > 0, "a card with no row wrong has no mistakes to count")
        return count == 1 ? "1 mistake" : "\(count) mistakes"
    }

    /// The gold button that opens the answer sheet after a wrong answer, any kind of question.
    ///
    ///     3     See 3 mistakes
    ///     1     See mistake
    ///
    /// Used by: QuizAnswerSheetSection; QuizCopyTests.
    static func seeMistakes(_ count: Int) -> String {
        precondition(count > 0, "a wrong answer has at least one mistake, not \(count)")
        return count == 1 ? "See mistake" : "See \(count) mistakes"
    }

    /// The same way back into the sheet once the mistakes have been looked at.
    ///
    ///     3     See mistakes
    ///     1     See mistake
    ///
    /// Used by: QuizAnswerSheetSection; QuizCopyTests.
    static func seeMistakesAgain(_ count: Int) -> String {
        precondition(count > 0, "a wrong answer has at least one mistake, not \(count)")
        return count == 1 ? "See mistake" : "See mistakes"
    }

    /// The outlined button that opens and closes the answer sheet after a right answer.
    ///
    /// Used by: QuizAnswerSheetSection; QuizCopyTests.
    static let showDetails = "Show details"
    static let hideDetails = "Hide details"

    /// The answer sheet's two tabs after a parse card with a mistake.
    ///
    ///     mistakesTab(3)   →   Mistakes (3)
    ///
    /// Used by: QuizAnswerSheetSection; QuizCopyTests.
    static func mistakesTab(_ count: Int) -> String { "Mistakes (\(count))" }
    static let detailsTab = "Details"

    /// The heads over the word every pick makes together and the card's word.
    ///
    /// Used by: QuizAnswerSheetSection; QuizCopyTests.
    static let yourAnswerMakes = "Your answer makes"
    static let theWordIs = "The word is"

    /// What the short sheet's pull bar says after a wrong answer, any kind of question.
    ///
    /// Used by: QuizModel.answerSheet; QuizCopyTests.
    static let seeWhy = "See why"

    /// What the short sheet's pull bar says after a right answer, any kind of question.
    ///
    /// Used by: QuizModel.answerSheet; QuizCopyTests.
    static let seeTheWord = "See the word"

    /// The label of the typed word in a typed miss.
    ///
    /// Used by: QuizAnswerSheetSection, for the diff; QuizCopyTests.
    static let typedLabel = "You wrote"

    /// The label of the right word in a typed miss.
    ///
    /// Used by: QuizAnswerSheetSection, for the diff; QuizCopyTests.
    static let expectedLabel = "Correct"

    // FUTURE FIX, the diff names the marks: when the two letters differ in one ḥaraka
    // alone, the note could say which ("you wrote a fatḥa, it takes a ḍamma"), from a
    // small table of the marks. Today it names only the letter.
    /// The note under a typed miss that marks one letter, naming it, counted from 1.
    /// `divergeAt` is counted from 0.
    ///
    ///     divergesAt(3)   →   It diverges at letter 4.
    ///
    /// Used by: QuizModel.typedMiss (the quiz sheet and History's question screen).
    static func divergesAt(_ divergeAt: Int) -> String {
        "It diverges at letter \(divergeAt + 1)."
    }

    /// The note under a typed miss that marks more than one letter: how many.
    ///
    ///     lettersDiffer(3)   →   3 letters differ.
    ///
    /// Used by: QuizModel.typedMiss (the quiz sheet and History's question screen).
    static func lettersDiffer(_ count: Int) -> String {
        "\(count) letters differ."
    }

    /// What VoiceOver calls the root's tiles beside the sheet's word.
    ///
    /// Used by: QuizModel.answerSheetFacts(of:doerRowName:), QuizCopyTests.
    static let rootLabel = "Root"

    /// What VoiceOver calls the verb beside the sheet's word.
    ///
    /// Used by: QuizModel.answerSheetFacts(of:doerRowName:), QuizCopyTests.
    static let verbLabel = "Verb"

    /// The name over the verb's meaning in the sheet's grid.
    ///
    /// Used by: QuizModel.answerSheetFacts(of:doerRowName:), QuizCopyTests.
    static let meaningLabel = "Meaning"

    /// The small line under the sheet's verb: its form, and a Form I verb's bāb by the
    /// verb that names it. Nil when neither is known.
    ///
    ///     Form II                    →   Form II
    ///     Form I, نَصَرَ يَنْصُرُ       →   Form I · bāb نَصَرَ يَنْصُرُ
    ///
    /// Used by: QuizModel.answerSheetFacts(of:doerRowName:), QuizCopyTests.
    static func verbNote(formName: String?, babVerb: String?) -> String? {
        let parts = [formName, babVerb.map { "bāb \($0)" }].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    /// A pronoun's person said in full.
    ///
    ///     3rd   →   3rd person
    ///
    /// Used by: QuizModel.answerSheetFacts(of:doerRowName:), under the sheet's word;
    /// WhyCardRightAnswer, for a Person answer in the Explain card's list; QuizCopyTests.
    static func person(_ ordinal: String) -> String {
        "\(ordinal) person"
    }

    /// The small button in the sheet's head that opens the chart.
    ///
    /// Used by: QuizAnswerSheetSection, QuizCopyTests.
    static let fullTable = "Full table"

    /// What VoiceOver calls the tall sheet's pull bar, which closes it again.
    ///
    /// Used by: QuizAnswerSheetSection, QuizCopyTests.
    static let hideTheExplanation = "Hide the explanation"

    /// The sheet's button while another question follows.
    ///
    /// Used by: QuizModel.AnswerSheetContent.continueLabel.
    static let continueToNextQuestion = "Continue"

    /// The sheet's button on the last question.
    ///
    /// Used by: QuizModel.AnswerSheetContent.continueLabel.
    static let seeResults = "See results"

    // FUTURE FIX, a tip's example as a list: `Tip.arabicExample` is one string with its
    // entries joined by " · ", so they are split apart here. The tip itself should list them.
    /// One tip as the screens print it: the rule, then its Arabic example as a list of
    /// entries, the first first. A particle and its verb are one entry.
    ///
    ///     voice-before-the-last-letter   In Forms II, III and IV … a fatḥa is majhūl.   ["يُقَطِّعُ", "يُقَطَّعُ"]
    ///     doer-mudari-huma               The prefix يـ with ـَانِ is هُمَا. …   ["يَنْصُرَانِ", "لَنْ يَنْصُرَا"]
    ///
    /// Used by: QuizModel.answerSheetTips(for:), for each tip; ResultsModel.Miss.tipLine, for a
    /// miss card's tip; QuizCopyTests, ResultsSaidTests.
    static func tipLine(_ tip: Tip) -> TipLine {
        TipLine(rule: tip.english, arabicExample: tip.arabicExample?.components(separatedBy: " · "))
    }

    // MARK: The Full table peek

    /// The Full table peek's one button, which closes it.
    ///
    /// Used by: the Quiz screen's Full table peek, QuizCopyTests.
    static let backToTheQuestion = "Back to the question"

    /// The peek grid's three column heads, as the grid reads them, right to left:
    /// one, two, three or more.
    ///
    /// Used by: the Quiz screen's Full table peek, and the Results screen's.
    static let peekColumnHeads = [
        ParadigmGridColumnHead(arabic: "مُفْرَد", english: "one"),
        ParadigmGridColumnHead(arabic: "مُثَنًّى", english: "two"),
        ParadigmGridColumnHead(arabic: "جَمْع", english: "three +"),
    ]

    /// The peek grid's words beside its rows: a label for each person, in Arabic and
    /// English, and `m` and `f` for the genders. The marks stay English in every label
    /// language.
    ///
    /// Used by: the Quiz screen's Full table peek, and the Results and History screens'.
    static let peekRowHeads = ParadigmGridRowHeads(
        third: ParadigmGridPersonLabel(arabic: "غَائِب", english: "3rd"),
        second: ParadigmGridPersonLabel(arabic: "مُخَاطَب", english: "2nd"),
        first: ParadigmGridPersonLabel(arabic: "مُتَكَلِّم", english: "1st"),
        masculine: ParadigmGridGenderLabel(mark: "m", spoken: "masculine"),
        feminine: ParadigmGridGenderLabel(mark: "f", spoken: "feminine")
    )

    // MARK: The typed answer

    /// What VoiceOver calls the field a word is typed into.
    ///
    /// Used by: QuizTypedAnswer.
    static let typedFieldLabel = "Your answer"

    /// The faint text in the empty field.
    ///
    /// Used by: QuizTypedAnswer, QuizCopyTests.
    static let typedFieldPlaceholder = "Type it with its ḥarakāt"

    // MARK: The Arabic keyboard sheet

    /// Used by: QuizArabicKeyboardSheet, as each of these below is.
    static let keyboardSheetTitle = "Add the Arabic keyboard"

    // CHOICE: one line on why, between the title and the path; the spec words only
    // the title, the path and the two buttons.
    /// Why the sheet is up, naming the quiz type by the glossary's name.
    ///
    ///     Write the word is answered in Arabic, and this phone has no Arabic keyboard yet.
    static var keyboardSheetReason: String {
        "\(QuizType.produce.term.english) is answered in Arabic, and this phone has no Arabic keyboard yet."
    }

    /// Where the keyboard is added. An app can't open that page itself.
    static let keyboardSheetPath = "Settings → General → Keyboard → Keyboards → Add New Keyboard → Arabic"
    static let openSettings = "Open Settings"
    static let notNow = "Not now"
}
