// What a wrong answer gave beside what was right, and the phrases its sentences are made of: shared by Results' miss cards and History's question rows.

import SarfCore
import SarfQuiz

// CHOICE: the options themselves, not their labels: the glossary names a key,
// and a meaning option keeps its particle apart.
/// What the student gave in a miss, beside what was right, one case for each
/// way of answering.
///
///     choice   picked [ism fāʿil] · right [ism mafʿūl]
///     typed    يَنْصُ, differing from the fourth letter
///     parse    only the rows that went wrong: doer, picked [she] · right [she, you (m)]
///
/// Used by: ResultsModel.Miss and the miss cards ("You said …", "You wrote …");
/// the History session's question rows, for each miss.
enum WhatWasSaid: Hashable {
    /// The options picked and the right ones, each in the order shown.
    case choice(picked: [AnswerOption], right: [AnswerOption])

    /// The word as typed, and the letters, with their marks, where it differs
    /// from the accepted word (`SpellingDifference`). A miss always differs somewhere.
    case typed(text: String, differingClusters: Set<Int>)

    /// The rows answered wrong, in card order. The rows answered right are not
    /// here: they are not why the card is a miss.
    case parse(rowsMissed: [MissedRow])
}

/// One parse row answered wrong: the chips picked, and the right ones.
///
///     doer   picked [she]   right [she, you (m)]
///
/// Used by: WhatWasSaid.parse; the miss cards and History's question rows (one
/// line per row).
struct MissedRow: Hashable {
    let axis: ParseAxis
    /// The chips picked, in the order the row showed them. Never empty: a
    /// blank row can't be checked.
    let picked: [AnswerOption]
    /// The right chips, in the order the row showed them.
    let right: [AnswerOption]
}

/// One stretch of a miss's sentence: the sentence's own words, or an answer it
/// names, which is set apart.
///
///     You said · ism fāʿil · — it is · ism mafʿūl · .
///     plain      term         plain     term         plain
///
/// Used by: WhatWasSaid.sentences, SaidSentence.
enum SaidPhrase: Hashable {
    /// The sentence's own words: `You said `, ` — it is `, ` and `.
    case plain(String)
    /// An answer named in English: `she`, `past (māḍī)`. Set in ink and bold.
    case term(String)
    /// An answer that is an Arabic word: `لَمْ يَنْصُرْ`. Set in ink, in the
    /// Arabic face, never bold.
    case word(String)
}
