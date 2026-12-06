// How a miss card says what was given beside what was right, and its tip's line.

import SarfQuiz

extension ResultsModel.Miss {
    /// The sentences saying what was given beside what was right, as
    /// WhatWasSaid words them for Results and History alike: one for a choice
    /// question, one per row missed on a parse card, none for a typed answer.
    ///
    ///     choice   You said ism fāʿil — it is ism mafʿūl.
    ///     parse    Who the doer can be — you said she; it is she and you (m).
    ///
    /// Used by: ResultsMissCard.
    var saidSentences: [[ResultsModel.SaidPhrase]] { whatWasSaid.sentences }

    /// The tip's line, as the answer sheet printed it. Nil when no tip fits.
    ///
    ///     doer-same-hiya-anta   In the muḍāriʿ, هِيَ and أَنْتَ are written the same: … Both are right.   ["تَكْتُبُ"]
    ///
    /// Used by: ResultsMissCard, under the sentences.
    var tipLine: TipLine? { tip.map(QuizCopy.tipLine) }
}
