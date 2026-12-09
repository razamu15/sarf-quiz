// The words the Quiz screen, its sections and its model write that the glossary doesn't have.

import SarfCore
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
///     rowsMissed(rightCount: 4, missedLabels: ["Pronoun"])
///                                                               Four rows right · **Pronoun** missed.
///     divergesAt(3)                                             It diverges at letter 4.
///     lettersDiffer(3)                                          3 letters differ.
///
/// Used by: QuizModel (the bar, the dropped rows, the answer sheet, the chart's
/// label); the Quiz screen and its sections (the bar, the Quit alert, Check, the
/// sheet, the typed field and the Full table peek); QuizCopyTests; Results, where
/// it shows what the quiz showed (a reading's marks, a tip's line, the peek's heads).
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

    // MARK: The write-the-word card

    /// The line over the facts of the word to write, saying the word is all of them.
    ///
    /// Used by: QuizSpecPrompt, QuizCopyTests.
    static let specFactsLabel = "Write the word that is all of these"

    // CHOICE: written out here, not read from the glossary's row label, so the card's
    // row can be named apart from the parse card's: here the doer is one person, given, not asked.
    /// The name of the fact list's last row, the person the word is about.
    ///
    ///     .pronoun   Pronoun
    ///     .subject   Subject
    ///
    /// Used by: QuizSpecPrompt.facts, QuizCopyTests.
    static func specDoerLabel(_ doerRowName: DoerRowName) -> String {
        switch doerRowName {
        case .pronoun: return "Pronoun"
        case .subject: return "Subject"
        }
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

    // CHOICE: the line names each row missed and ends "missed". A row is missed by a
    // wrong pick as well as by a right chip left out, and the line reads the same for both.
    /// The line under ✕ on a parse card: how many rows were right, in words, and
    /// the labels of the rows missed, in card order. Each label is its own part, so
    /// the sheet can set it in semibold.
    ///
    ///     4, [Pronoun]          Four rows right · **Pronoun** missed.
    ///     3, [Tense, Pronoun]   Three rows right · **Tense** and **Pronoun** missed.
    ///     0, [Form, Tense, Voice]           No rows right · **Form**, **Tense** and **Voice** missed.
    ///     6, [Number]                       Six rows right · **Number** missed.
    ///
    /// Used by: QuizModel.answerSheet; QuizCopyTests.
    static func rowsMissed(rightCount: Int, missedLabels: [String]) -> [AnswerSheetNotePart] {
        guard let lastMissed = missedLabels.last else {
            preconditionFailure("a card with no row missed has no line naming the rows missed")
        }
        let rowsRight: String
        // A wrong card has at most six of its seven rows right: its doer asked by gender, person and number.
        switch rightCount {
        case 0: rowsRight = "No rows right"
        case 1: rowsRight = "One row right"
        case 2: rowsRight = "Two rows right"
        case 3: rowsRight = "Three rows right"
        case 4: rowsRight = "Four rows right"
        case 5: rowsRight = "Five rows right"
        case 6: rowsRight = "Six rows right"
        default: preconditionFailure("a parse card has seven rows at most, so a wrong one has at most six right, not \(rightCount)")
        }
        // Each label but the last is followed by ", ", and the one before the last by " and ".
        var line: [AnswerSheetNotePart] = [.plain("\(rowsRight) · ")]
        for (index, label) in missedLabels.dropLast().enumerated() {
            line += [.axisName(label), .plain(index == missedLabels.count - 2 ? " and " : ", ")]
        }
        return line + [.axisName(lastMissed), .plain(" missed.")]
    }

    /// The line that stands in for the note on a short sheet after a wrong answer, any
    /// kind of question, and opens the sheet.
    ///
    /// Used by: QuizModel.answerSheet; QuizCopyTests.
    static let dragUpToSeeWhy = "Drag up to see why"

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

    /// Which verb the sheet's word is from, and its form when it has one.
    ///
    ///     نَصَرَ يَنْصُرُ, Form I   →   from نَصَرَ يَنْصُرُ · Form I
    ///
    /// Used by: QuizModel.answerSheetFacts(of:).
    static func sourceLine(citation: String, formName: String?) -> String {
        guard let formName else { return "from \(citation)" }
        return "from \(citation) · \(formName)"
    }

    /// The note naming a Form I verb's bāb, by a verb that has its vowels.
    ///
    ///     نَصَرَ يَنْصُرُ, fatḥa / ḍamma   →   It follows نَصَرَ يَنْصُرُ, fatḥa / ḍamma.
    ///
    /// Used by: QuizModel.answerSheetFacts(of:).
    static func itFollows(babVerb: String, vowels: String) -> String {
        "It follows \(babVerb), \(vowels)."
    }

    /// The small button in the sheet's head that opens the chart.
    ///
    /// Used by: QuizAnswerSheetSection, QuizCopyTests.
    static let fullTable = "Full table"

    /// What VoiceOver calls the short sheet's handle, which opens it to the
    /// explanation and the tips.
    ///
    /// Used by: QuizAnswerSheetSection, QuizCopyTests.
    static let showTheExplanation = "Show the explanation"

    /// What VoiceOver calls the tall sheet's handle, which closes it again.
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

    /// One reading of the word, as the sheet shows it, in curly quotation marks.
    ///
    ///     she helps / will help   →   “she helps / will help”
    ///
    /// Used by: QuizModel.answerSheet, for each reading; ResultsModel.readingLine(of:),
    /// for the readings beside a miss's word and a vocabulary word.
    static func quotedReading(_ reading: String) -> String {
        "“\(reading)”"
    }

    // FUTURE FIX, a tip's example as a list: `Tip.arabicExample` is one string with its
    // entries joined by " · ", so they are split apart here. The tip itself should list them.
    /// One tip as the screens print it: the rule, then its Arabic example as a list of
    /// entries, the first first. A particle and its verb are one entry.
    ///
    ///     voice-before-the-last-letter   In Forms II, III and IV … fatḥa is majhūl.   ["يُكْتِبُ", "يُكْتَبُ"]
    ///     doer-mudari-huma               The prefix يـ with the ending ـَانِ, … is هُمَا.   ["يَكْتُبَانِ", "لَنْ يَكْتُبَا"]
    ///
    /// Used by: QuizModel.answerSheetTips(for:), for each tip; ResultsModel.Miss.tipLine, for a
    /// miss card's tip; QuizCopyTests, ResultsSaidTests.
    static func tipLine(_ tip: Tip) -> TipLine {
        TipLine(rule: tip.english, arabicExample: tip.arabicExample?.components(separatedBy: " · "))
    }

    // MARK: The Why? card

    /// The button on a missed parse row that opens its Why? card.
    ///
    /// Used by: QuizParseAnswers; QuizCopyTests.
    static let why = "Why?"

    /// The head of the Why? card's column of what was picked.
    ///
    /// Used by: QuizWhySection; QuizCopyTests.
    static let whyYouPicked = "You picked"

    /// The head of the Why? card's column of what the row is.
    ///
    /// Used by: QuizWhySection; QuizCopyTests.
    static let whyItIs = "It is"

    /// The Why? card's one button, which closes it.
    ///
    /// Used by: QuizWhySection; QuizCopyTests.
    static let gotIt = "Got it"

    // MARK: The Full table peek

    // FUTURE FIX, one chart label: Tables' `ChartLine.title` names a chart the same
    // way. The two belong in one file the screens share.
    /// The chart the Full table opens, in words. The present adds its mood; the
    /// command has one voice, so it names none.
    ///
    ///     .i, past maʿrūf             Form I · māḍī · maʿrūf
    ///     .i, present majhūl manṣūb   Form I · muḍāriʿ · majhūl · manṣūb
    ///     .ii, command                Form II · amr
    ///
    /// Used by: QuizModel.FullTableChart.label.
    static func chartLabel(form: VerbForm, shape: ChartShape) -> String {
        switch shape.tense {
        case .madi:
            return [form.name, shape.tense.term.english, shape.voice.term.english].joined(separator: " · ")
        case .mudari:
            guard let mood = shape.mood else { preconditionFailure("a muḍāriʿ chart has a mood") }
            return [form.name, shape.tense.term.english, shape.voice.term.english, mood.term.english]
                .joined(separator: " · ")
        case .amr:
            return [form.name, shape.tense.term.english].joined(separator: " · ")
        }
    }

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
