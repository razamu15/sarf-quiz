// The values the Quiz model hands to its screen: the bar, the ask, the answers, Check and the answer sheet.

import SarfCore
import SarfQuiz

// CHOICE: the model's nested types share this one file, as TablesModel's do; each is
// a few lines of plain values.
// CHOICE: the values come ready to draw: the design system's own types (AnswerState,
// ChipLabel, AxisLevel, AnswerPicking, PromptCardSize, VerdictMark) and finished
// strings, so the screen and its sections map nothing.
// CHOICE: a right answer is `isCorrect` in every value here, as SarfQuiz names it.
// Only the design system's AnswerState.graded(isPicked:isRight:) keeps its own word.
extension QuizModel {
    /// What the bar shows after the ✕.
    ///
    ///     Practice for 10, on its third     fixedLength(now: 2, total: 10, count: "3 of 10")
    ///     endless, 7 right and 3 wrong      endless(right: 7, wrong: 3)
    ///
    /// Used by: QuizModel.barProgress, which the Quiz screen's bar draws, adding
    /// End quiz to an endless one.
    enum BarProgress: Equatable {
        /// A tick per question; `now` is the one on screen, counted from 0.
        case fixedLength(now: Int, total: Int, count: String)
        /// No total, so no ticks: the words right and wrong so far.
        case endless(right: Int, wrong: Int)
    }

    // CHOICE: the row's name and the reason come apart, so the screen can set the
    // name in the heavier weight.
    /// A parse row the session stopped asking, because no word fitted it and every
    /// other row. The bar says so.
    ///
    ///     Voice — no word fits every row
    ///
    /// Used by: QuizModel.droppedRows, which the Quiz screen prints under the bar.
    struct DroppedRow: Equatable, Identifiable {
        let axis: ParseAxis
        /// The word on the doer's row, which names the doer's row when it is the one dropped.
        let doerRowName: DoerRowName

        var id: ParseAxis { axis }

        /// The row's name: `Voice`.
        ///
        /// Used by: QuizBarSection, for the line under the bar; QuizModelBarTests.
        var label: String { JudgementCategory(axis).label(doerRowName: doerRowName) }

        /// Why it is not asked: `no word fits every row`.
        ///
        /// Used by: QuizBarSection, for the line under the bar; QuizModelBarTests.
        var reason: String { QuizCopy.droppedRowReason }
    }

    /// The question in one sentence, and how to answer it.
    ///
    ///     Break down this word · Answer every row, then tap Check.
    ///     Write this verb · Put a ḥaraka on every letter: · دَرَسَ / درس
    ///
    /// Used by: QuizModel.ask, which the Quiz screen draws as a heading above the card and
    /// a hint under it; HistoryQuestionModel.ask.
    struct Ask: Equatable {
        /// The heading above the card.
        let sentence: String
        /// The line under the card; every question type has one.
        let hint: String
        /// The vowelled and bare words after the hint, on a typed question; nil on any other.
        let hintExample: VowellingExample?
    }

    /// The answers under the ask, in the question's own mode.
    ///
    /// Used by: QuizModel.answerArea, which the Quiz screen switches over.
    enum AnswerArea: Equatable {
        /// Full-width options, in the order the question shows them.
        case choice(picking: AnswerPicking, options: [ShownOption])
        /// The answer field: what is typed, and nil until checked, then whether it was right.
        case typed(text: String, isCorrect: Bool?)
        /// The parse card's rows, in card order.
        case parse(rows: [ShownParseRow])
    }

    /// One option of a choice question, as the screen draws it.
    ///
    ///     لَنْ تُنْصَرَ    english nil · arabic تُنْصَرَ · particle لَنْ · correct
    ///     ism fāʿil      english ism fāʿil · arabic اسْم فَاعِل · rest
    ///
    /// Used by: AnswerArea.choice; the Quiz screen draws each as an answer option.
    struct ShownOption: Equatable, Identifiable {
        /// What a tap picks.
        let key: OptionKey
        /// Nil for an option that is Arabic alone, where English would give the answer away.
        let english: String?
        let arabic: String
        /// لَنْ or لَمْ before the word, nil where nothing governs it.
        let governingParticle: String?
        /// Picked or not before Check; right, missed, wrong or at rest after it.
        let state: AnswerState

        var id: OptionKey { key }
    }

    /// One row of the parse card, as the screen draws it.
    ///
    ///     Pronoun · select all that apply · top · many · he she you (m) you (f) · ✕
    ///
    /// Used by: AnswerArea.parse; the Quiz screen draws each as a parse row.
    struct ShownParseRow: Equatable, Identifiable {
        let axis: ParseAxis
        /// `Tense`, `Pronoun`.
        let label: String
        /// `select all that apply` on a many-pick row; nil on a one-pick row. Read by `aside`.
        let note: String?
        /// Iʿrāb sits under Tense; every other row stands on its own.
        let level: AxisLevel
        let picking: AnswerPicking
        /// The chips in the order the card shows them.
        let chips: [ShownChip]
        /// Nil until the card is checked, then whether the row was right.
        let isCorrect: Bool?

        var id: ParseAxis { axis }

        /// What the row's head says after its label: how to answer it, until it is checked;
        /// then how many of its right chips were found, on a missed row with several.
        ///
        ///     تَنْصُرُ's doer before Check      select all that apply
        ///     she alone picked, checked       1 of 2 found
        ///
        /// Used by: QuizParseAnswers, for each row's head; QuizModelAnswerAreaTests.
        var aside: AxisGroupAside? {
            isCorrect == nil ? note.map(AxisGroupAside.howToAnswer) : foundCount.map(AxisGroupAside.found)
        }

        /// How many of the row's right answers were found: `1 of 2 found`. Nil before Check, on
        /// a right row, with none found, and on a row with one right answer.
        ///
        /// Used by: aside; QuizModel.mistakes(lexicon:conjugation:), for the row's line on the answer sheet.
        var foundCount: String? {
            let found = chips.count { $0.state == .correct }
            let right = found + chips.count { $0.state == .missed }
            guard isCorrect == false, found > 0, right > 1 else { return nil }
            return QuizCopy.found(found, of: right)
        }

        /// The ✓ or ✕ at the row's label once checked; nil before.
        ///
        /// Used by: QuizParseAnswers, for each row's label; QuizModelTests,
        /// QuizModelAnswerAreaTests.
        var verdict: VerdictMark? {
            isCorrect.map { $0 ? .tick : .cross }
        }
    }

    /// One chip of a parse row, as the screen draws it.
    ///
    ///     she هِيَ   correct
    ///
    /// Used by: ShownParseRow; the Quiz screen draws each as a chip.
    struct ShownChip: Equatable, Identifiable {
        /// What a tap picks.
        let key: OptionKey
        let label: ChipLabel
        /// Picked or not before Check; right, missed, wrong or at rest after it.
        let state: AnswerState

        var id: OptionKey { key }
    }

    // CHOICE: one three-case value, so "hidden" and "disabled" can never both be
    // said, and the screen reads one fact.
    /// Whether Check is on screen, and whether it takes a tap.
    ///
    /// Used by: QuizModel.checkButton.
    enum CheckButton: Equatable {
        /// No Check: a one-pick question is answered by its tap, an answered one has the sheet.
        case hidden
        /// On screen, but something is still to pick or type.
        case disabled
        case enabled
    }

    /// What the sheet's one button does.
    ///
    /// Used by: AnswerSheetContent.
    enum ContinueStep: Equatable {
        /// Another question follows: the model's advance().
        case nextQuestion
        /// That was the last: the quiz cover ends the run and shows Results.
        case seeResults
    }

    /// The answer sheet: the verdict, a typed miss, the word's facts, the tips, and
    /// the one button.
    ///
    ///     ✕ Not quite · 1 mistake                                      Full table
    ///     تَنْصُرُ · Root ن ص ر · Verb نَصَرَ يَنْصُرُ · Form I  ·  Tense مُضَارِع present · …
    ///     ✕ Pronoun
    ///     Pronoun: In the muḍāriʿ هِيَ and أَنْتَ are always written the same. … تَنْصُرُ
    ///     Continue
    ///
    /// Used by: QuizModel.answerSheet, which the Quiz screen docks at the bottom.
    struct AnswerSheetContent: Equatable {
        /// The verdict on the whole question. A parse card is right only if every row is.
        let isCorrect: Bool
        /// On a wrong parse card, how many rows were wrong; nil otherwise.
        let verdictNote: String?
        /// On a wrong parse card, the names of the rows that were wrong, in card order;
        /// nil otherwise.
        let incorrectRows: [String]?
        /// What the short sheet's pull bar says opening it shows: `See why` after a wrong
        /// answer, `See the word` after a right one.
        let seeMore: String
        /// The chart the Full table button opens; nil when the word sits in no chart.
        let fullTable: FullTableChart?
        /// A typed answer that missed; nil otherwise.
        let typedMiss: TypedMiss?
        /// The word, where it comes from, its facts in a grid, and its notes.
        let facts: AnswerSheetFacts
        /// One for each missed row that has one, in card order, each a rule and its
        /// example under the row's name. None after a right answer.
        let tips: [AnswerSheetTip]
        let continueStep: ContinueStep

        /// ✓ or ✕.
        ///
        /// Used by: QuizAnswerSheetSection, for the verdict; QuizModelTests, QuizModelSheetTests.
        var verdict: VerdictMark { isCorrect ? .tick : .cross }

        /// `Correct` or `Not quite`.
        ///
        /// Used by: QuizAnswerSheetSection, for the verdict; the Quiz screen, which
        /// announces it; QuizModelTests, QuizModelSheetTests.
        var verdictWord: String { isCorrect ? QuizCopy.correct : QuizCopy.notQuite }

        /// `Continue`, or `See results` on the last question.
        ///
        /// Used by: QuizAnswerSheetSection, for Continue; QuizModelTests, QuizModelSheetTests.
        var continueLabel: String {
            switch continueStep {
            case .nextQuestion: return QuizCopy.continueToNextQuestion
            case .seeResults:   return QuizCopy.seeResults
            }
        }
    }

    // CHOICE: the labels are the chips' own, so the card names a pick as the row did.
    /// What one missed parse row's Explain card shows: the row's name, its picks beside the
    /// right chips or every right chip with its word, and the row's tip. A row with nothing
    /// to show has no card.
    ///
    ///     Voice · picked maʿrūf · it is majhūl · يَكْتُبُ beside يُكْتَبُ · the prefix tip
    ///     Iʿrāb · picked mabnī · it is marfūʿ · why mabnī makes no word beside يَكْتُبُ · the mabnī tip
    ///     Pronoun · both are right · she, picked, هِيَ تَنْصُرُ · you (m), missed, أَنْتَ تَنْصُرُ · the tip
    ///
    /// Used by: QuizModel.rowExplanations(of:doerRowName:lexicon:conjugation:), which makes one per row;
    /// QuizWhySection, which draws it.
    struct RowExplanation: Equatable {
        let axis: ParseAxis
        /// `Voice`.
        let rowName: String
        /// The picks beside the right chips, or the list of right answers.
        let contents: WhyCardContents
        /// The row's tip; nil when its cell names none.
        let tip: TipLine?
        /// The table the card's See the full table opens: the answer sheet's chart, marked
        /// with the row's picks. Nil for a row the table doesn't answer, which has no such button.
        let table: WhyCardTable?
    }

    // CHOICE: the chart is named here and its words are not: they need the lexicon
    // and the conjugation service, which QuizPeekModel is handed when Full table is tapped.
    /// The chart behind the sheet's Full table: the word's verb and chart, the cells to
    /// outline, and the other moods the question reads the word in.
    ///
    ///     تَنْصُرُ on a parse card   نصر · Form I · muḍāriʿ maʿrūf marfūʿ · outlined she, you (m)
    ///     هُنَّ يَنْصُرْنَ, manṣūb     نصر · Form I · muḍāriʿ maʿrūf marfūʿ · outlined they (f)
    ///
    /// Used by: AnswerSheetContent.fullTable and WhyCardTable.chart; QuizPeekModel, which the Quiz screen
    /// makes from it when Full table is tapped; ResultsModel.Miss.chart, which the
    /// Results screen opens the peek on from a miss's pop-up; ResultsMissTests.
    struct FullTableChart: Hashable {
        /// The word the question is about: its root and form name the verb.
        let wordSpec: WordSpec
        /// The chart shown: the one the word was drawn from, but marfūʿ for a هُنَّ or
        /// أَنْتُنَّ present, whose word is the same in every mood.
        let shape: ChartShape
        /// Every slot the card grades right for this spelling, or the word's own slot.
        /// The peek outlines those of them whose cell in this chart spells the word.
        let outlinedSlots: Set<PronounSlot>
        /// The moods besides the one shown whose charts may hold another right reading.
        /// Empty for a past, a command, and a question with no parse rows.
        let otherMoods: Set<Mood>

        /// The chart in words, after the citation in the peek's head:
        /// `Form I · muḍāriʿ · maʿrūf · marfūʿ`.
        ///
        /// Used by: QuizPeekModel, for the peek's head; QuizModelSheetTests.
        var label: String {
            // The command has one voice, so it names none.
            ChartWording.label(form: wordSpec.form, tense: shape.tense,
                               voice: shape.tense == .amr ? nil : shape.voice, mood: shape.mood)
        }
    }

    // CHOICE: the letters and the note are plain values, not optionals: a typed miss
    // always differs somewhere, and typedMiss(in:) stops if grade() ever says otherwise.
    /// A typed answer that missed: what was typed over the right word, the letters
    /// they differ at, and where they first differ.
    ///
    ///     يَنْصِرُ over يَنْصُرَ · letters 2 and 3 · 2 letters differ.
    ///
    /// Used by: AnswerSheetContent.typedMiss; the Quiz screen draws it as the diff.
    struct TypedMiss: Equatable {
        /// What was typed, as graded: normalised and trimmed.
        let typed: String
        let expected: String
        /// The letters, with their marks, counted from 0, marked on both words: every
        /// one known to differ (`SpellingDifference.clustersKnownToDiffer`).
        let differingClusters: Set<Int>
        /// The line under the two words: the letter, when one is marked; how many, when more are.
        let note: String
    }
}
