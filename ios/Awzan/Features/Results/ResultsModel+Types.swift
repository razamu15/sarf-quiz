// The values the Results model hands its screen: a miss, what was said in it and how its sentence reads, a vocabulary entry and a way out.

import SarfCore
import SarfQuiz

extension ResultsModel {
    /// One wrong answer, as its miss card shows it: the word, its readings, what
    /// was said, and the tip that says why.
    ///
    ///     تَنْصُرُ   “she helps / will help” · “you (m) help / will help”
    ///     parse: the doer row, picked [she], right [she, you (m)]
    ///     tip taa-serves-hiya-and-anta · chart: muḍāriʿ maʿrūf marfūʿ, she outlined
    ///
    /// Used by: ResultsModel.misses, the miss cards.
    struct Miss: Hashable {
        /// The word the question was about, as Results writes it: لَمْ يُعَلِّمَا
        /// for a meaning question.
        let word: String

        /// Every English reading of the word, in the question's order. Empty when
        /// it has none, as some derived nouns don't.
        let readings: [String]

        let whatWasSaid: WhatWasSaid

        /// The first tip the answer sheet showed under this answer. Nil when no
        /// tip fits.
        let tip: Tip?

        /// Which word the question was about: the chart *See the table* opens,
        /// and the cell in it.
        let wordSpec: WordSpec

        // FUTURE FIX, one chart rule: the quiz sheet's Full table button shows by
        // this same rule. The two belong in one rule in SarfQuiz, on WordPosition.
        // FUTURE FIX, one peek: the chart and the peek's model are the quiz's own
        // (QuizModel.FullTableChart, QuizPeekModel). Both screens open the peek, so
        // the two belong in a file the screens share.
        // CHOICE: the word's own cell is outlined, where the quiz's Full table
        // outlines every cell a parse card's doer row grades right.
        /// The chart *See the table* opens, with the word's own cell outlined. Nil
        /// for a derived noun, which sits in no chart, so the card has no link.
        ///
        ///     تَنْصُرُ (she)   muḍāriʿ maʿrūf marfūʿ · she outlined
        ///     مُسْتَخْرَج      nil
        ///
        /// Used by: the miss cards (the link, and the peek it opens).
        var chart: QuizModel.FullTableChart? {
            switch wordSpec.position {
            case .chartCell(let shape, let slot):
                return QuizModel.FullTableChart(wordSpec: wordSpec, shape: shape, outlinedSlots: [slot])
            case .derivedNoun:
                return nil
            }
        }
    }

    // CHOICE: the options themselves, not their labels: the glossary names a key,
    // and a meaning option keeps its particle apart.
    /// What the student gave in a miss, beside what was right, one case for each
    /// way of answering.
    ///
    ///     choice   picked [ism fāʿil] · right [ism mafʿūl]
    ///     typed    يَنْصُ, differing from the fourth letter
    ///     parse    only the rows that went wrong: doer, picked [she] · right [she, you (m)]
    ///
    /// Used by: Miss, the miss cards ("You said …", "You wrote …").
    enum WhatWasSaid: Hashable {
        /// The options picked and the right ones, each in the order shown.
        case choice(picked: [AnswerOption], right: [AnswerOption])

        /// The word as typed, and where it first differs from the accepted word:
        /// the index of a letter with its marks.
        case typed(text: String, divergeAt: Int?)

        /// The rows answered wrong, in card order. The rows answered right are not
        /// here: they are not why the card is a miss.
        case parse(rowsMissed: [MissedRow])
    }

    /// One parse row answered wrong: the chips picked, and the right ones.
    ///
    ///     doer   picked [she]   right [she, you (m)]
    ///
    /// Used by: WhatWasSaid.parse, the miss cards (one line per row).
    struct MissedRow: Hashable {
        let axis: ParseAxis
        /// The chips picked, in the order the row showed them. Never empty: a
        /// blank row can't be checked.
        let picked: [AnswerOption]
        /// The right chips, in the order the row showed them.
        let right: [AnswerOption]
    }

    /// One stretch of a miss card's sentence: the sentence's own words, or an
    /// answer it names, which the card sets apart.
    ///
    ///     You said · ism fāʿil · — it is · ism mafʿūl · .
    ///     plain      term         plain     term         plain
    ///
    /// Used by: Miss.saidSentences, ResultsMissSentence.
    enum SaidPhrase: Hashable {
        /// The sentence's own words: `You said `, ` — it is `, ` and `.
        case plain(String)
        /// An answer named in English: `she`, `past (māḍī)`. Set in ink and bold.
        case term(String)
        /// An answer that is an Arabic word: `لَمْ يَنْصُرْ`. Set in ink, in the
        /// Arabic face, never bold.
        case word(String)
    }

    /// One word of the session's vocabulary, beside its readings.
    ///
    ///     شَرِبَتْ   “she drank”
    ///     لَمْ يُعَلِّمَا   “they two (m) did not teach”
    ///
    /// Used by: ResultsModel.vocabulary, the vocabulary section.
    struct VocabularyEntry: Hashable {
        let word: String
        /// Never empty: a word with no reading has no entry.
        let readings: [String]
    }

    // CHOICE: the model lists which ways out are open and what each hands the
    // quiz cover. It starts no run: the cover starts both new rounds.
    /// One way to leave Results. Same setup again starts from the run's own pool,
    /// so it carries nothing.
    ///
    ///     drillTheMisses   the questions missed, in the order asked   Drill these 2 again
    ///     sameSetupAgain                                              Same setup again
    ///     done                                                        Done
    ///
    /// Used by: ResultsModel.exits, the buttons, the quiz cover (each one's intent).
    enum Exit: Hashable {
        /// Ask every question missed again, exactly as it was asked.
        case drillTheMisses([Question])
        /// The same plan, a fresh draw.
        case sameSetupAgain
        /// Close the quiz.
        case done
    }
}
