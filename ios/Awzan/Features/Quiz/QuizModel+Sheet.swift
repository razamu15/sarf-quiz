// The answer sheet once a question is checked: the verdict, the rows that were wrong, a typed miss, each missed row's tip, the chart, and what Continue does.

import SarfCore
import SarfQuiz
import SarfTips

extension QuizModel {
    /// The sheet that docks at the bottom once the question on screen is
    /// checked. Nil before Check.
    ///
    ///     تَنْصُرُ, the doer row missed    ✕ Not quite · 1 mistake
    ///                                    short: ⌃ See why on its pull bar
    ///                                    open: a ✕ Pronoun pill under the facts
    ///                                    Full table · the doer row's tip · Continue
    ///
    /// Used by: the Quiz screen's bottom inset.
    var answerSheet: AnswerSheetContent? {
        guard let answer = run.currentAnswer else { return nil }
        let question = answer.question
        return AnswerSheetContent(
            isCorrect: answer.isCorrect,
            verdictNote: Self.mistakeCount(in: answer),
            incorrectRows: Self.incorrectRows(in: answer, doerRowName: doerRowName),
            seeMore: answer.isCorrect ? QuizCopy.seeTheWord : QuizCopy.seeWhy,
            fullTable: Self.fullTableChart(of: question),
            typedMiss: Self.typedMiss(in: answer),
            facts: Self.answerSheetFacts(of: question.feedback, doerRowName: doerRowName),
            tips: Self.answerSheetTips(for: answer, doerRowName: doerRowName),
            continueStep: run.hasNext ? .nextQuestion : .seeResults)
    }

    /// The line under ✕ on a parse card with a wrong row: how many rows were wrong.
    /// Nil on a right card and on any other kind of question, which has one verdict.
    ///
    ///     the voice and doer rows wrong   2 mistakes
    ///
    /// Used by: answerSheet; History's question screen, under a saved answer's verdict.
    static func mistakeCount(in answer: Answer) -> String? {
        guard !answer.isCorrect, case .parse(let judgements) = answer.given else { return nil }
        return QuizCopy.mistakeCount(judgements.count { !$0.isCorrect })
    }

    /// The names of the rows that were wrong on a parse card, in card order, as the
    /// card labels them. Nil on a right card and on any other kind of question, which
    /// has no rows.
    ///
    ///     the voice and doer rows wrong   [Voice, Pronoun]
    ///
    /// Used by: answerSheet, for the open sheet's crossed pills; History's question
    /// screen, for a saved answer's.
    static func incorrectRows(in answer: Answer, doerRowName: DoerRowName) -> [String]? {
        guard !answer.isCorrect, case .parse(let judgements) = answer.given else { return nil }
        return judgements.filter { !$0.isCorrect }.map { $0.axis.label(doerRowName: doerRowName) }
    }

    /// Each missed row's tip, in card order: under the row's name on a parse card,
    /// with no name on any other kind of question. A missed row whose cell says none
    /// gets no tip. None for a right answer.
    ///
    ///     يَكْتُبُوا, marfūʿ, majhūl and هُمَا picked   Iʿrāb · …, Voice · …, Pronoun · …
    ///     يَنْصُرُ typed for يَنْصُرَ                    (no name) · …
    ///
    /// Used by: answerSheet; History's question screen, so a saved answer shows the
    /// tips its sheet showed.
    static func answerSheetTips(for answer: Answer, doerRowName: DoerRowName) -> [AnswerSheetTip] {
        Tip.forEachMissedRow(of: answer).map { missedRow in
            AnswerSheetTip(rowName: tipRowName(of: missedRow.category, doerRowName: doerRowName),
                           line: QuizCopy.tipLine(missedRow.tip))
        }
    }

    /// The name a tip is shown under: a parse row's label, the one the card and
    /// incorrectRows(in:) give it. Nil for a question with one verdict, which has no rows.
    ///
    ///     doer          Pronoun
    ///     produce       nil
    ///
    /// Used by: answerSheetTips(for:).
    private static func tipRowName(of category: JudgementCategory, doerRowName: DoerRowName) -> String? {
        switch category {
        case .form:        return ParseAxis.form.label(doerRowName: doerRowName)
        case .tense:       return ParseAxis.tense.label(doerRowName: doerRowName)
        case .mood:        return ParseAxis.mood.label(doerRowName: doerRowName)
        case .voice:       return ParseAxis.voice.label(doerRowName: doerRowName)
        case .doer:        return ParseAxis.doer.label(doerRowName: doerRowName)
        case .gender:      return ParseAxis.gender.label(doerRowName: doerRowName)
        case .person:      return ParseAxis.person.label(doerRowName: doerRowName)
        case .number:      return ParseAxis.number.label(doerRowName: doerRowName)
        case .derivedPick, .derivedKind, .derivedForm, .produce, .fromMeaning: return nil
        }
    }

    // CHOICE: the typed word is shown as graded, normalised and trimmed, because the
    // marks count letters of that text and must sit on the right ones.
    /// What was typed over the right word, on a typed answer that missed. Nil on a
    /// right one and on any other kind of question.
    ///
    ///     يَنْصُرُ typed for يَنْصُرَ     →   letter 3 · It diverges at letter 4.
    ///     يَنْصِرُوا typed for يَنْصُرَ   →   letters 2, 3 and 4 · 3 letters differ.
    ///
    /// Used by: answerSheet; History's question screen, for a saved typed miss.
    static func typedMiss(in answer: Answer) -> TypedMiss? {
        switch (answer.question.response, answer.given) {
        case (.typed(let acceptedWord), .typed(let text, let divergeAt)):
            if answer.isCorrect { return nil }
            // grade() gives no letter only when the two words are the same.
            guard let divergeAt, let difference = SpellingDifference.between(text, acceptedWord) else {
                preconditionFailure("a typed miss differs from the right word at some letter")
            }
            let differingClusters = difference.clustersKnownToDiffer
            // One marked letter is named; more are counted.
            let note = differingClusters.count == 1
                ? QuizCopy.divergesAt(divergeAt)
                : QuizCopy.lettersDiffer(differingClusters.count)
            return TypedMiss(typed: text, expected: acceptedWord, differingClusters: differingClusters, note: note)
        case (.choice, .choice), (.parse, .parse):
            return nil
        case (.choice, _), (.typed, _), (.parse, _):
            preconditionFailure("an answer is given in its question's mode, and this \(answer.question.category) one was not")
        }
    }

    /// The chart the Full table opens, with the cells to outline: on a parse card
    /// every slot its rows mark right together, otherwise the word's own slot. Nil
    /// for a derived noun, which sits in no chart.
    ///
    ///     تَنْصُرُ on a parse card    muḍāriʿ maʿrūf marfūʿ · she, you (m)
    ///     the same, by gender, person and number   · he, she, you (m), you (f): the peek outlines she and you (m)
    ///     write يَنْصُرَ               muḍāriʿ maʿrūf manṣūb · he
    ///     write يَنْصُرْنَ, manṣūb     muḍāriʿ maʿrūf marfūʿ · they (f, 3+)
    ///     نَاصِر, which derivative?   nil
    ///
    /// Used by: answerSheet; rowExplanations(of:doerRowName:lexicon:conjugation:); ResultsModel.Miss, for its pop-up's table, and
    /// HistoryFullTables, so every peek shows the same chart and outlines the same cells.
    nonisolated static func fullTableChart(of question: Question) -> FullTableChart? {
        switch question.wordSpec.position {
        case .derivedNoun:
            return nil
        case .chartCell(let drawnShape, let slot):
            let shape = shapeShown(for: slot, drawnFrom: drawnShape)
            return FullTableChart(wordSpec: question.wordSpec, shape: shape,
                                  outlinedSlots: outlinedSlots(of: question, drawnSlot: slot),
                                  otherMoods: otherMoods(of: question, besides: shape.mood))
        }
    }

    /// Which chart shows a word: its own, but marfūʿ for a هُنَّ or أَنْتُنَّ present, the
    /// same word in all three moods, so the chart it was drawn from is chance.
    ///
    ///     أَنْتُنَّ تُحَلَّيْنَ, from majhūl majzūm   →   majhūl marfūʿ
    ///     هُوَ يَنْصُرَ, from maʿrūf manṣūb         →   the same
    ///
    /// Used by: fullTableChart(of:).
    private nonisolated static func shapeShown(for slot: PronounSlot, drawnFrom drawnShape: ChartShape) -> ChartShape {
        switch (drawnShape.tense, slot.mudariEndingClass) {
        case (.madi, _), (.amr, _), (.mudari, .murab):
            return drawnShape
        case (.mudari, .mabni):
            guard let marfu = ChartShape(tense: .mudari, voice: drawnShape.voice, mood: .raf) else {
                preconditionFailure("the present has a marfūʿ chart in each voice")
            }
            return marfu
        }
    }

    /// The moods besides the one shown whose charts may hold another right reading of a
    /// present on a parse card: the ones its Iʿrāb row marks right. None for any other
    /// question, or where the chart shown has no mood.
    ///
    ///     تُسَامِي, Iʿrāb marfūʿ ✓ manṣūb ✓ majzūm ✓, marfūʿ shown   →   manṣūb, majzūm
    ///     تَنْصُرُ, Iʿrāb marfūʿ ✓                                    →   none
    ///
    /// Used by: fullTableChart(of:).
    private nonisolated static func otherMoods(of question: Question, besides shownMood: Mood?) -> Set<Mood> {
        guard let shownMood, case .parse(let rows) = question.response else { return [] }
        let named: Set<Mood>
        if let moodRow = rows.first(where: { $0.axis == .mood }) {
            named = Set(moodRow.correctKeys.compactMap { key in
                guard case .irabState(let state) = key else { preconditionFailure("the mood row has a \(key) chip") }
                switch state {
                case .raf:   return .raf
                case .nasb:  return .nasb
                case .jazm:  return .jazm
                // A mabnī word is in every chart, the one shown too.
                case .mabni: return nil
                }
            })
        } else if rows.contains(where: { $0.axis == .doer }) {
            // CHOICE: with no Iʿrāb row every mood counts: a right pronoun chip the chart
            // shown doesn't spell so is a reading from another.
            named = Set(Mood.allCases)
        } else {
            // CHOICE: by Gender, Person and Number only marfūʿ counts. From its chart, تُسَامِي's
            // هِيَ and أَنْتَ already mark every chip أَنْتِ has, so nothing says she was a reading.
            named = [.raf]
        }
        return named.subtracting([shownMood])
    }

    /// The cells the Full table outlines for a word in a chart.
    ///
    /// Used by: fullTableChart(of:).
    private nonisolated static func outlinedSlots(of question: Question, drawnSlot: PronounSlot) -> Set<PronounSlot> {
        switch question.response {
        case .choice, .typed:
            return [drawnSlot]
        case .parse(let rows):
            // CHOICE: a card whose doer row was dropped outlines the drawn cell alone,
            // as a question with no doer row says nothing of the others.
            // The peek outlines only the slots that also spell the word, so Gender,
            // Person and Number outline the same cells the doer row would.
            return doerSlotsMarkedRight(by: rows, drawnSlot: drawnSlot)
        }
    }
}
