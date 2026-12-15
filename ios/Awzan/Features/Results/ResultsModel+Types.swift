// The values the Results model hands its screen: a miss, its names for what was said in it, the pop-up it opens and a way out.

import SarfCore
import SarfQuiz

extension ResultsModel {
    /// A quiz quit before its last question: how many were answered, out of how many it had.
    ///
    ///     answered 7, length 20      You stopped after 7 of 20.
    ///
    /// Used by: ResultsModel.stoppedEarly, and the line under the score.
    struct StoppedEarly: Hashable {
        let answered: Int
        let length: Int
    }

    /// One wrong answer, as its miss card shows it: the word, its readings, and what
    /// was said, a line per row missed. Each line opens a pop-up that says why.
    ///
    ///     تَنْصُرُ   “she helps / will help” · “you (m) help / will help”
    ///     parse: the doer row, picked [she], right [she, you (m)]
    ///     chart: muḍāriʿ maʿrūf marfūʿ, she outlined
    ///
    /// Used by: ResultsModel.misses, the miss cards, the miss pop-up.
    struct Miss: Hashable {
        /// The answer itself, which the pop-up's explanations are read from.
        let answer: Answer


        /// The word the question was about, as Results writes it: لَمْ يُعَلِّمَا
        /// for a meaning question.
        let word: String

        /// Every English reading of the word, in the question's order. Empty when
        /// it has none, as some derived nouns don't.
        let readings: [String]

        let whatWasSaid: WhatWasSaid

        /// The sentences saying what was given beside what was right, as WhatWasSaid words
        /// them for Results and History alike: one for a choice question, one per row missed
        /// on a parse card, none for a typed answer. The doer's row is named with the word
        /// the setting gave when Results was made.
        ///
        ///     choice   You said ism fāʿil — it is ism mafʿūl.
        ///     parse    Pronoun — you said she; it is she and you (m).
        ///
        /// Used by: ResultsMissCard.
        let saidSentences: [[SaidPhrase]]

        /// Which word the question was about: the chart the pop-up's table opens,
        /// and the cell in it.
        let wordSpec: WordSpec

        // FUTURE FIX, one peek: the chart and the peek's model are the quiz's own
        // (QuizModel.FullTableChart, QuizPeekModel). Both screens open the peek, so
        // the two belong in a file the screens share.
        /// The chart the pop-up's *See the full table* opens, with the cells the quiz's
        /// Full table outlines: on a parse card every slot its doer row grades right. Nil
        /// for a derived noun, which sits in no chart, so its pop-up has no such button.
        ///
        ///     تَنْصُرُ (she), the doer row missed   muḍāriʿ maʿrūf marfūʿ · she, you (m) outlined
        ///     مُسْتَخْرَج                            nil
        ///
        /// Used by: the Results screen (the pop-up's button, and the peek it opens).
        let chart: QuizModel.FullTableChart?
    }

    // CHOICE: what a miss said is History's too, so its types live in Features/Shared;
    // Results keeps its own names for them.
    /// What the student gave in a miss, beside what was right: the shared WhatWasSaid.
    ///
    /// Used by: Miss, the miss cards.
    typealias WhatWasSaid = Awzan.WhatWasSaid

    /// One parse row answered wrong: the shared MissedRow.
    ///
    /// Used by: WhatWasSaid.parse, the miss cards (one line per row).
    typealias MissedRow = Awzan.MissedRow

    /// One stretch of a miss card's sentence: the shared SaidPhrase.
    ///
    /// Used by: Miss.saidSentences, SaidSentence.
    typealias SaidPhrase = Awzan.SaidPhrase

    /// What one line of a miss card opens: the Explain card the quiz shows, for one row
    /// missed on a parse card, or for a whole choice or typed answer.
    ///
    ///     Pronoun · You picked she · It is she and you (m) · the هِيَ and أَنْتَ tip
    ///     Write the word · You wrote يَنْصُرُ beside يَنْصُرَ, رُ and رَ marked · the tip
    ///
    /// Used by: ResultsModel.explanations(of:lexicon:conjugation:), which makes them;
    /// ResultsMissPopUp, which draws one.
    struct MissExplanation: Equatable {
        /// `Pronoun`, `Which derivative it is`, `Write the word`.
        let title: String
        /// What was given beside what is right, or the right answers found and missed.
        let contents: WhyCardContents
        /// The tip for this row or answer; nil when none fits.
        let tip: TipLine?
    }

    // CHOICE: the model lists which ways out are open. It starts no run: the
    // cover starts the new round.
    /// One way to leave Results. Same setup again starts from the run's own pool,
    /// so it carries nothing.
    ///
    ///     sameSetupAgain   Same setup again
    ///     done             Done
    ///
    /// Used by: ResultsModel.exits, the buttons, the quiz cover (each one's intent).
    enum Exit: Hashable {
        /// The same plan, a fresh draw.
        case sameSetupAgain
        /// Close the quiz.
        case done
    }
}
