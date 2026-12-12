// How Results reads one wrong answer: the word it was about, what was said beside what was right, and its tip.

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
    /// Used by: Miss (the card's word), vocabulary(of:), ResultsModelTests (the
    /// words an endless run's vocabulary lists).
    nonisolated static func word(of question: Question) -> String {
        question.writtenWord
    }
}

extension ResultsModel.Miss {
    /// A wrong answer, as its miss card shows it.
    ///
    /// Used by: ResultsModel.init(finished:), for each wrong answer.
    init(_ answer: Answer, doerRowName: DoerRowName) {
        word = ResultsModel.word(of: answer.question)
        readings = answer.question.feedback.readings
        whatWasSaid = WhatWasSaid(missed: answer)
        saidSentences = whatWasSaid.sentences(doerRowName: doerRowName)
        // CHOICE: the first of the tips the answer sheet showed, the first missed
        // row's in card order, so Results teaches a rule the quiz did.
        tip = Tip.forEachMissedRow(of: answer).first?.tip
        wordSpec = answer.question.wordSpec
        chart = QuizModel.fullTableChart(of: answer.question)
    }
}
