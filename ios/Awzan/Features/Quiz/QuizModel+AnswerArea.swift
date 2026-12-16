// The answers under the ask: each option's and chip's label and look, worked out from the picks and the answer.

import SarfCore
import SarfQuiz

extension QuizModel {
    /// The answers to the question on screen, in its own mode, each with its look
    /// worked out now: from the picks before Check, from the picks and the right
    /// answers after it.
    ///
    ///     a one-pick choice, before    choice(one, [4 options, untouched])
    ///     the parse card, checked      parse([Form ✓, Tense ✓, Iʿrāb ✓, Voice ✓, Pronoun ✕])
    ///     typed, before                typed("يَنْصُ", isCorrect: nil)
    ///
    /// Used by: the Quiz screen, under the ask.
    var answerArea: AnswerArea {
        switch (run.currentQuestion.response, run.submission) {
        case (.choice(let selectionRule, let options), .choice(let picked)):
            return .choice(picking: Self.picking(selectionRule), options: options.map { option in
                let (english, arabic) = Self.optionLabel(option.key)
                return ShownOption(key: option.key, english: english, arabic: arabic,
                                   governingParticle: option.governingParticle, state: state(of: option, picked: picked))
            })
        case (.typed, .typed(let text)):
            return .typed(text: text, isCorrect: run.currentAnswer?.isCorrect)
        case (.parse(let rows), .parse(let picked)):
            let axes = rows.map(\.axis)
            return .parse(rows: rows.map { row in
                // A row with no entry was left blank.
                let rowPicked = picked[row.axis] ?? []
                return ShownParseRow(
                    axis: row.axis, label: row.axis.label(doerRowName: doerRowName), note: row.selectionRule.instruction,
                    level: Self.level(of: row.axis, onCardAsking: axes), picking: Self.picking(row.selectionRule),
                    chips: row.options.map { ShownChip(key: $0.key, label: Self.chipLabel($0.key),
                                                       state: state(of: $0, picked: rowPicked)) },
                    isCorrect: isCorrect(row.axis))
            })
        case (.choice, _), (.typed, _), (.parse, _):
            preconditionFailure("the submission is not in the \(run.currentQuestion.category) question's mode")
        }
    }

    // CHOICE: the model names the row to scroll to, so the screen doesn't work it
    // out from the rows.
    /// The first row of the checked parse card that was missed: the card opens
    /// scrolled to it. Nil before Check, when every row was right, and on any
    /// other kind of question.
    ///
    /// Used by: the Quiz screen, to scroll the graded card.
    var firstMissedAxis: ParseAxis? {
        guard let answer = run.currentAnswer, case .parse(let judgements) = answer.given else { return nil }
        return judgements.first { !$0.isCorrect }?.axis
    }

    /// The first right option of the checked choice question: the answers scroll
    /// to it, so the right answer shows above the sheet whichever was picked. Nil
    /// before Check, and on a parse card or a typed question.
    ///
    ///     they two (m) hear, the first option picked   يَسْمَعَانِ, the fourth
    ///
    /// Used by: the Quiz screen, to scroll the graded options.
    var firstRightOption: OptionKey? {
        guard isChecked, case .choice(_, let options) = run.currentQuestion.response else { return nil }
        return options.first(where: \.isCorrect)?.key
    }

    /// An option's or chip's look: picked or not before Check; after it, from
    /// whether it was picked and whether it is right.
    ///
    ///     تَنْصُرُ, she picked, checked   she correct · you (m) missed · he rest
    ///
    /// Used by: answerArea, for every option and chip.
    private func state(of option: AnswerOption, picked: Set<OptionKey>) -> AnswerState {
        let isPicked = picked.contains(option.key)
        return isChecked ? .graded(isPicked: isPicked, isRight: option.isCorrect) : .ungraded(isPicked: isPicked)
    }

    /// Whether a row of the checked parse card was right, as grade() judged it.
    /// Nil before Check.
    ///
    /// Used by: answerArea, for each parse row.
    private func isCorrect(_ axis: ParseAxis) -> Bool? {
        guard let answer = run.currentAnswer else { return nil }
        guard case .parse(let judgements) = answer.given, let judgement = judgements.first(where: { $0.axis == axis })
        else { preconditionFailure("a checked parse card has a verdict for its \(axis) row") }
        return judgement.isCorrect
    }

    /// The design system's one-or-many for a question's or row's rule.
    ///
    /// Used by: answerArea, for a choice question and each parse row; History's
    /// question screen, which draws a saved answer as the quiz drew it.
    static func picking(_ selectionRule: SelectionRule) -> AnswerPicking {
        switch selectionRule {
        case .one:  return .one
        case .many: return .many
        }
    }

    // CHOICE: Iʿrāb sits under Tense only on a card that asks Tense. A card of the
    // present alone asks Iʿrāb with no Tense row above it, so it stands on its own.
    /// Where a row sits: Iʿrāb belongs to the muḍāriʿ, so it sits under Tense.
    ///
    ///     Form · Tense · ┃ Iʿrāb · Voice · Pronoun
    ///     Form · Tense · ┃ Iʿrāb · Voice · Gender · Person · Number
    ///
    /// Used by: answerArea, for each parse row; History's question screen.
    static func level(of axis: ParseAxis, onCardAsking axes: [ParseAxis]) -> AxisLevel {
        switch axis {
        case .form, .tense, .voice, .doer, .gender, .person, .number: return .top
        case .mood: return axes.contains(.tense) ? .under : .top
        }
    }

    /// A parse chip's label, as the glossary names its key.
    ///
    ///     form(.i)              I مُجَرَّد
    ///     tense(.mudari)        present مُضَارِع
    ///     irabState(.mabni)     mabnī مَبْنِيّ, note: no iʿrāb
    ///     voice(.malum)         maʿrūf مَعْرُوف
    ///     pronounSlot(.p3fs)    she هِيَ
    ///     grammaticalPerson(.first)   1st مُتَكَلِّم
    ///
    /// Used by: answerArea, for each chip; History's question screen.
    static func chipLabel(_ key: OptionKey) -> ChipLabel {
        switch key {
        case .form(let form):          return ChipLabel(numeral: form.term.english, arabic: form.term.arabic)
        case .tense(let tense):        return ChipLabel(english: tense.translation, arabic: tense.term.arabic)
        case .irabState(let state):
            return ChipLabel(english: state.term.english, arabic: state.term.arabic, note: state.term.note)
        case .voice(let voice):        return ChipLabel(english: voice.term.english, arabic: voice.term.arabic)
        case .pronounSlot(let slot):   return ChipLabel(english: slot.term.english, arabic: slot.term.arabic)
        case .grammaticalGender(let gender): return ChipLabel(english: gender.term.english, arabic: gender.term.arabic)
        case .grammaticalPerson(let person): return ChipLabel(english: person.term.english, arabic: person.term.arabic)
        case .grammaticalNumber(let number): return ChipLabel(english: number.term.english, arabic: number.term.arabic)
        case .derivedNounType, .word:
            preconditionFailure("a parse row's chip is a form, tense, iʿrāb state, voice or doer, not \(key)")
        }
    }

    // CHOICE: a which-derivative option is the glossary's term, `ism fāʿil` over
    // اسْم فَاعِل, as the term's own doc and the question's spec name it.
    /// A choice option's two halves, as the glossary names its key. A word is its
    /// own label, Arabic alone.
    ///
    ///     word("تُنْصَرَ")              nil · تُنْصَرَ
    ///     derivedNounType(.ismFail)     ism fāʿil · اسْم فَاعِل
    ///     form(.ii)                     Form II · بَابُ التَّفْعِيل
    ///
    /// Used by: answerArea, for each option; History's question screen.
    static func optionLabel(_ key: OptionKey) -> (english: String?, arabic: String) {
        switch key {
        case .word(let word):            return (nil, word)
        case .derivedNounType(let type): return (type.term.english, type.term.arabic)
        case .form(let form):            return (form.name, form.fullName.arabic)
        case .tense, .irabState, .voice, .pronounSlot, .grammaticalGender, .grammaticalPerson, .grammaticalNumber:
            preconditionFailure("a choice option is a word, a derived noun type or a form, not \(key)")
        }
    }
}
