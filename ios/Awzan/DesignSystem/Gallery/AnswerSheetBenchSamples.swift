// The answer sheets the gallery shows: a Form II word, a Form I word, a long Form X word, a right answer and a typed miss.

import SwiftUI

/// The sheets of the gallery's answer-sheet pages, worded as the quiz words them, the
/// words and verbs as the lexicon has them, the tips as the tip book words them.
///
/// Used by: AnswerSheetBench.
@MainActor enum AnswerSheetBenchSamples {
    /// يُقَدِّمَانِ read as يُقَدِّمُ: Form II, the Pronoun row missed.
    static func formII(_ height: AnswerSheetHeight) -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: "1 mistake",
            incorrectRows: ["Pronoun"],
            fullTable: AnswerSheetButton("Full table") {},
            diff: nil,
            facts: AnswerSheetFacts(
                word: "يُقَدِّمَانِ",
                pronounParts: [AnswerSheetPronounParts(gender: "masculine", number: "dual", person: "3rd person")],
                source: AnswerSheetWordSource(rootName: "Root", rootLetters: ["ق", "د", "م"], verbName: "Verb",
                                              verb: "قَدَّمَ يُقَدِّمُ", verbNote: "Form II"),
                grid: presentMarufMarfu,
                notes: []),
            tips: [
                AnswerSheetTip(rowName: "Pronoun", line: TipLine(
                    rule: "The prefix يـ with ـَانِ is هُمَا. Once the nūn drops it's just ـَا.",
                    arabicExample: ["يَنْصُرَانِ", "لَنْ يَنْصُرَا"])),
            ],
            foot: AnswerSheetFoot(side: AnswerSheetButton("Quit") {}, main: AnswerSheetButton("Continue") {}),
            height: height,
            room: room)
    }

    /// تَنْصُرُ with the Pronoun row missed: Form I, so its bāb is named under its verb, and
    /// two pronouns, هِيَ and أَنْتَ, so a line for each.
    static func formI() -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: "1 mistake",
            incorrectRows: ["Pronoun"],
            fullTable: AnswerSheetButton("Full table") {},
            diff: nil,
            facts: AnswerSheetFacts(
                word: "تَنْصُرُ",
                pronounParts: [
                    AnswerSheetPronounParts(gender: "feminine", number: "singular", person: "3rd"),
                    AnswerSheetPronounParts(gender: "masculine", number: "singular", person: "2nd"),
                ],
                source: AnswerSheetWordSource(rootName: "Root", rootLetters: ["ن", "ص", "ر"], verbName: "Verb",
                                              verb: "نَصَرَ يَنْصُرُ", verbNote: "Form I · bāb نَصَرَ يَنْصُرُ"),
                grid: presentMarufMarfu,
                notes: []),
            tips: [
                AnswerSheetTip(rowName: "Pronoun", line: TipLine(
                    rule: "In the muḍāriʿ هِيَ and أَنْتَ are always written the same. It's the prefix تـ "
                        + "with no ending, so both are right.",
                    arabicExample: ["تَنْصُرُ"])),
            ],
            foot: AnswerSheetFoot(side: AnswerSheetButton("Quit") {}, main: AnswerSheetButton("Continue") {}),
            height: tall,
            room: room)
    }

    /// يَسْتَغْفِرُونَ read as هُوَ, the Pronoun row missed: the widest word and verb, which just fit
    /// side by side at the usual text size.
    static func longWord() -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: "1 mistake",
            incorrectRows: ["Pronoun"],
            fullTable: AnswerSheetButton("Full table") {},
            diff: nil,
            facts: AnswerSheetFacts(
                word: "يَسْتَغْفِرُونَ",
                pronounParts: [AnswerSheetPronounParts(gender: "masculine", number: "plural", person: "3rd person")],
                source: AnswerSheetWordSource(rootName: "Root", rootLetters: ["غ", "ف", "ر"], verbName: "Verb",
                                              verb: "اِسْتَغْفَرَ يَسْتَغْفِرُ", verbNote: "Form X"),
                grid: presentMarufMarfu,
                notes: []),
            tips: [
                AnswerSheetTip(rowName: "Pronoun", line: TipLine(
                    rule: "Both start with يـ, so look at the ending. No ending is هُوَ. "
                        + "The ending ـونَ, or ـوا once the nūn drops, is هُمْ.",
                    arabicExample: ["يَكْتُبُ", "يَكْتُبُونَ"])),
            ],
            foot: AnswerSheetFoot(side: AnswerSheetButton("Quit") {}, main: AnswerSheetButton("Continue") {}),
            height: tall,
            room: room)
    }

    /// مُسْتَمِدّ, which derivative, answered right: no chart, so no Full table, and a
    /// grid with one fact no row names.
    static func right(_ height: AnswerSheetHeight) -> AnswerSheet {
        AnswerSheet(
            verdict: .tick, verdictWord: "Correct",
            verdictNote: nil,
            incorrectRows: nil,
            fullTable: nil,
            diff: nil,
            facts: AnswerSheetFacts(
                word: "مُسْتَمِدّ",
                pronounParts: [],
                source: AnswerSheetWordSource(rootName: "Root", rootLetters: ["م", "د", "د"], verbName: "Verb",
                                              verb: "اِسْتَمَدَّ يَسْتَمِدُّ", verbNote: "Form X"),
                grid: [AnswerSheetFact(label: nil, arabic: "اسْم فَاعِل", english: "doer noun")],
                notes: []),
            tips: [],
            foot: AnswerSheetFoot(side: AnswerSheetButton("Quit") {}, main: AnswerSheetButton("Continue") {}),
            height: height,
            room: room)
    }

    /// يَظْهَرَ written for يَظْهَرُ: the diff, then the word's verb and its meaning.
    static func writeMiss() -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: nil,
            incorrectRows: nil,
            fullTable: AnswerSheetButton("Full table") {},
            diff: AnswerDiff(typed: "يَظْهَرَ", typedLabel: "You wrote", expected: "يَظْهَرُ", expectedLabel: "Correct",
                             marking: [3], note: "It diverges at letter 4."),
            facts: AnswerSheetFacts(
                word: "يَظْهَرُ",
                pronounParts: [],
                source: AnswerSheetWordSource(rootName: "Root", rootLetters: ["ظ", "ه", "ر"], verbName: "Verb",
                                              verb: "ظَهَرَ يَظْهَرُ", verbNote: "Form I"),
                grid: [AnswerSheetFact(label: "Meaning", arabic: nil, english: "to appear")],
                notes: []),
            tips: [
                AnswerSheetTip(rowName: nil, line: TipLine(
                    rule: "With no ending added, marfūʿ is just a ḍamma on the last letter.",
                    arabicExample: ["يَنْصُرُ"])),
            ],
            foot: AnswerSheetFoot(side: AnswerSheetButton("Quit") {}, main: AnswerSheetButton("Continue") {}),
            height: tall,
            room: room)
    }

    /// تَنْصُرُ read as Form III, majhūl, with she alone picked: three mistakes, so a line for
    /// each under the whole word.
    static func mistakes(_ height: AnswerSheetHeight) -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: "3 mistakes",
            incorrectRows: nil,
            fullTable: AnswerSheetButton("Full table") {},
            diff: nil,
            facts: AnswerSheetFacts(
                word: "تَنْصُرُ",
                pronounParts: [],
                source: AnswerSheetWordSource(rootName: "Root", rootLetters: ["ن", "ص", "ر"], verbName: "Verb",
                                              verb: "نَصَرَ يَنْصُرُ", verbNote: "Form I · bāb نَصَرَ يَنْصُرُ"),
                grid: presentMarufMarfu,
                notes: []),
            tips: [],
            mistakes: AnswerSheetMistakes(mistakesTab: "Mistakes (3)", detailsTab: "Details", content: threeMistakes),
            foot: AnswerSheetFoot(side: AnswerSheetButton("Quit") {}, main: AnswerSheetButton("Continue") {}),
            closedFoot: AnswerSheetFoot(side: AnswerSheetButton("Continue") {}, main: AnswerSheetButton("See 3 mistakes") {}),
            height: height,
            room: room)
    }

    /// The Mistakes tab of `mistakes(_:)`.
    ///
    /// Used by: mistakes(_:); AnswerSheetMistakesPane's previews.
    static let threeMistakes = AnswerSheetMistakes.Content.several(
        wholeWords: AnswerSheetWholeWords(
            pickedHead: "Your answer makes", rightHead: "The word is",
            words: WhyCardWords(
                picked: .made(WhyCardWord(particle: nil, word: "تُنَاصَرُ", differingLetters: [0, 1, 2])),
                right: WhyCardWord(particle: nil, word: "تَنْصُرُ", differingLetters: [0, 1, 2]))),
        lines: [
            AnswerSheetMistakeLine(name: "Form", found: nil, words: [
                word(.wrong, "تُنَاصِرُ", [0, 1, 2], "III"), word(.right, "تَنْصُرُ", [0, 1, 2], "I"),
            ], open: AnswerSheetButton("Explain") {}),
            AnswerSheetMistakeLine(name: "Voice", found: nil, words: [
                word(.wrong, "تُنْصَرُ", [0, 2], "majhūl"), word(.right, "تَنْصُرُ", [0, 2], "maʿrūf"),
            ], open: AnswerSheetButton("Explain") {}),
            AnswerSheetMistakeLine(name: "Pronoun", found: "1 of 2 found", words: [
                word(.right, "هِيَ", [], "she"), word(.missed, "أَنْتَ", [], "you (m)"),
            ], open: AnswerSheetButton("Explain") {}),
        ])

    private static func word(_ verdict: AnswerSheetMistakeWord.Verdict, _ arabic: String, _ letters: Set<Int>,
                             _ name: String) -> AnswerSheetMistakeWord {
        AnswerSheetMistakeWord(verdict: verdict, word: WhyCardWord(particle: nil, word: arabic, differingLetters: letters),
                               name: name)
    }

    /// A present, maʿrūf, marfūʿ word's grid.
    private static let presentMarufMarfu = [
        AnswerSheetFact(label: "Tense", arabic: "مُضَارِع", english: "present"),
        AnswerSheetFact(label: "Voice", arabic: "مَعْرُوف", english: "maʿrūf"),
        AnswerSheetFact(label: "Iʿrāb", arabic: "مَرْفُوع", english: "marfūʿ"),
    ]

    /// Short after a miss, and after a right answer: what the pull bar says differs.
    static let short = AnswerSheetHeight.short(open: AnswerSheetButton("See why") {})
    static let shortRight = AnswerSheetHeight.short(open: AnswerSheetButton("See the word") {})
    static let tall = AnswerSheetHeight.tall(close: AnswerSheetButton("Hide the explanation") {})
    /// Too little short room for every block, so a short sheet is the head and Continue;
    /// no limit when tall, so a tall one shows every block.
    static let room = AnswerSheetRoom(short: 120, tall: nil)
}
