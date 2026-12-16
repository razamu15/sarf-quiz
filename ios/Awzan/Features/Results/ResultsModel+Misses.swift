// How Results reads one wrong answer: the word it was about, what was said beside what was right, and the Explain card each line of its card opens.

import SarfCore
import SarfQuiz
import SarfTips

extension ResultsModel {
    // Off the main actor, since a Miss, which isn't on it, reads it too.
    /// The word a question was about, as Results writes it: Question.writtenWord,
    /// which History writes too.
    ///
    ///     parse         تَنْصُرُ          the word on the card
    ///     fromMeaning   لَمْ يُعَلِّمَا     the right option, behind its particle
    ///
    /// Used by: Miss, for the card's word.
    nonisolated static func word(of question: Question) -> String {
        question.writtenWord
    }

    // CHOICE: worked out when a line is tapped, not when Results is made, since only
    // the screen holds the lexicon and the conjugation service, as the quiz's do.
    // CHOICE: every row missed gets a card, even one with no tip and no word to show:
    // on Results the pop-up is the only way into the table.
    /// The Explain card each line of a miss card opens, in the card's order: one per row
    /// missed on a parse card, as the quiz's Explain card words it; one for a choice or a
    /// typed answer.
    ///
    ///     تَنْصُرُ, past and she picked   [Tense card, Pronoun card]
    ///     مُسْتَخْرَج, maṣdar picked       [Which derivative it is · You picked maṣdar · It is ism mafʿūl]
    ///     يَنْصُرُ typed for يَنْصُرَ        [Write the word · You wrote يَنْصُرُ · It is يَنْصُرَ]
    ///
    /// Used by: the Results screen, when a miss card's line is tapped; ResultsExplanationTests.
    func explanations(of miss: Miss, lexicon: LexiconService, conjugation: ConjugationService) -> [MissExplanation] {
        let answer = miss.answer
        let tip = Tip.forEachMissedRow(of: answer).first.map { QuizCopy.tipLine($0.tip) }
        switch miss.whatWasSaid {
        case .parse:
            return QuizModel.rowExplanations(of: answer, doerRowName: doerRowName,
                                             lexicon: lexicon, conjugation: conjugation).map {
                MissExplanation(title: $0.rowName, contents: $0.contents, tip: $0.tip, table: $0.table)
            }
        case .choice(let picked, let right):
            return [MissExplanation(
                title: popUpTitle(of: answer),
                contents: .pickedAgainstRight(pickedHead: QuizCopy.whyYouPicked, picked: picked.map(Self.chipLabel),
                                              rightHead: QuizCopy.whyRightHead(rightCount: right.count),
                                              right: right.map(Self.chipLabel), words: nil),
                tip: tip, table: nil)]
        case .typed(let text, let differingClusters):
            guard case .typed(let acceptedWord) = answer.question.response else {
                preconditionFailure("a typed miss answers a question that asks for typing")
            }
            let words = WhyCardWords(
                picked: .made(WhyCardWord(particle: nil, word: text, differingLetters: differingClusters)),
                right: WhyCardWord(particle: nil, word: acceptedWord, differingLetters: differingClusters))
            return [MissExplanation(
                title: popUpTitle(of: answer),
                contents: .pickedAgainstRight(pickedHead: ResultsCopy.youWrote, picked: [],
                                              rightHead: QuizCopy.whyItIs, right: [], words: words),
                tip: tip, table: nil)]
        }
    }

    /// The pop-up's title for a choice or typed answer: the name of what its one verdict
    /// judged, as By question names it.
    ///
    ///     which derivative   Which derivative it is
    ///     write the word     Write the word
    ///
    /// Used by: explanations(of:lexicon:conjugation:).
    private func popUpTitle(of answer: Answer) -> String {
        guard answer.verdicts.count == 1, let verdict = answer.verdicts.first else {
            preconditionFailure("a choice or typed answer is judged once, not \(answer.verdicts.count) times")
        }
        return verdict.category.label(doerRowName: doerRowName)
    }

    /// A choice option as the pop-up's column names it: a word behind its particle, in
    /// Arabic alone, or a noun type's or a form's two halves, as the quiz's option shows them.
    ///
    ///     word يَنْصُرْ, behind لَمْ   لَمْ يَنْصُرْ
    ///     derivedNounType(.ismFail)   ism fāʿil · اسْم فَاعِل
    ///
    /// Used by: explanations(of:lexicon:conjugation:).
    private static func chipLabel(_ option: AnswerOption) -> ChipLabel {
        switch option.key {
        case .word(let word):
            return ChipLabel(arabic: AnswerOption.written(word, behind: option.governingParticle))
        case .derivedNounType, .form, .tense, .irabState, .voice, .pronounSlot,
             .grammaticalGender, .grammaticalPerson, .grammaticalNumber:
            let label = QuizModel.optionLabel(option.key)
            return ChipLabel(english: label.english, arabic: label.arabic)
        }
    }
}

extension ResultsModel {
    // CHOICE: a verb's own meaning, not every pronoun's reading, so a word read many ways
    // isn't a wall of quotes, as the owner asked.
    /// The meanings a miss card writes beside its word: the verb's gloss for a word or a
    /// word to write, the one reading asked for a meaning question, and a derived noun's
    /// own readings.
    ///
    ///     تُقْصَيَا on a parse card       [to be taken far away]
    ///     لَمْ يُعَلِّمَا, meaning asked     [they two (m) did not teach]
    ///     مُسْتَخْرَج, which noun          [extracted]
    ///
    /// Used by: Miss.init(_:doerRowName:); ResultsMissTests.
    nonisolated static func readingsShown(for question: Question) -> [String] {
        switch question.prompt {
        case .word(_, let gloss), .spec(let gloss):  return [gloss]
        case .meaning(let reading):                  return [reading]
        case .derivedRequest, .derivedWord:          return question.feedback.readings
        }
    }
}

extension ResultsModel.Miss {
    /// A wrong answer, as its miss card shows it.
    ///
    /// Used by: ResultsModel.init(finished:), for each wrong answer.
    init(_ answer: Answer, doerRowName: DoerRowName) {
        self.answer = answer
        word = ResultsModel.word(of: answer.question)
        readings = ResultsModel.readingsShown(for: answer.question)
        whatWasSaid = WhatWasSaid(missed: answer)
        saidSentences = whatWasSaid.sentences(doerRowName: doerRowName)
        wordSpec = answer.question.wordSpec
    }

    /// How many lines the card has, each opening one pop-up: a row missed each on a
    /// parse card, one for a choice, and one, *You wrote*, for a typed answer.
    ///
    ///     تَنْصُرُ, Tense and Pronoun missed   2
    ///     يَنْصُرُ typed for يَنْصُرَ            1
    ///
    /// Used by: ResultsMissCard, for its lines.
    var lineCount: Int {
        switch whatWasSaid {
        case .parse(let rowsMissed): rowsMissed.count
        case .choice, .typed:        1
        }
    }
}
