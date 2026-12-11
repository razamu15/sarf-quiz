// The answer sheets the gallery shows: a Form II word, a Form I word, a right answer and a typed miss.

import SwiftUI

/// The sheets of the gallery's answer-sheet pages, worded as the quiz words them, the
/// words and verbs as the lexicon has them, the tips as the tip tables word them.
///
/// Used by: AnswerSheetBench.
@MainActor enum AnswerSheetBenchSamples {
    /// يُقَدِّمَانِ read as يُقَدِّمُ: Form II, the Pronoun row missed.
    static func formII(_ height: AnswerSheetHeight) -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: "1 mistake",
            incorrectRows: [.axisName("Pronoun"), .plain(" incorrect.")],
            seeWhy: "See why",
            fullTable: AnswerSheetButton("Full table") {},
            diff: nil,
            facts: AnswerSheetFacts(
                word: "يُقَدِّمَانِ",
                sourceLines: [
                    AnswerSheetSourceLine("Root", .rootLetters(["ق", "د", "م"])),
                    AnswerSheetSourceLine("Verb", .text("قَدَّمَ يُقَدِّمُ · Form II")),
                ],
                grid: [
                    AnswerSheetFact(label: "Tense", arabic: "مُضَارِع", english: "present"),
                    AnswerSheetFact(label: "Iʿrāb", arabic: "مَرْفُوع", english: "marfūʿ"),
                    AnswerSheetFact(label: "Voice", arabic: "مَعْرُوف", english: "maʿrūf"),
                    AnswerSheetFact(label: "Pronoun", arabic: "هُمَا", english: "they two (m)"),
                ],
                notes: ["Form II (tafʿīl) takes no bāb."]),
            tips: [
                AnswerSheetTip(rowName: "Pronoun", line: TipLine(
                    rule: "The prefix يـ with the ending ـَانِ, or ـَا once the nūn drops, is هُمَا.",
                    arabicExample: ["يَكْتُبَانِ", "لَنْ يَكْتُبَا"])),
            ],
            continueButton: AnswerSheetButton("Continue") {},
            quitButton: AnswerSheetButton("Quit") {},
            height: height,
            room: room)
    }

    /// تَنْصُرُ with the Pronoun row missed: Form I, so its bāb is a note.
    static func formI() -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: "1 mistake",
            incorrectRows: [.axisName("Pronoun"), .plain(" incorrect.")],
            seeWhy: "See why",
            fullTable: AnswerSheetButton("Full table") {},
            diff: nil,
            facts: AnswerSheetFacts(
                word: "تَنْصُرُ",
                sourceLines: [
                    AnswerSheetSourceLine("Root", .rootLetters(["ن", "ص", "ر"])),
                    AnswerSheetSourceLine("Verb", .text("نَصَرَ يَنْصُرُ · Form I")),
                ],
                grid: [
                    AnswerSheetFact(label: "Tense", arabic: "مُضَارِع", english: "present"),
                    AnswerSheetFact(label: "Iʿrāb", arabic: "مَرْفُوع", english: "marfūʿ"),
                    AnswerSheetFact(label: "Voice", arabic: "مَعْرُوف", english: "maʿrūf"),
                    AnswerSheetFact(label: "Pronoun", arabic: "هِيَ", english: "she"),
                ],
                notes: [
                    "It follows نَصَرَ يَنْصُرُ, fatḥa / ḍamma.",
                    "One written form, several readings: who the doer can be.",
                ]),
            tips: [
                AnswerSheetTip(rowName: "Pronoun", line: TipLine(
                    rule: "In the muḍāriʿ, هِيَ and أَنْتَ are written the same: the prefix تـ with no ending. "
                        + "Both are right.",
                    arabicExample: ["تَكْتُبُ"])),
            ],
            continueButton: AnswerSheetButton("Continue") {},
            quitButton: AnswerSheetButton("Quit") {},
            height: tall,
            room: room)
    }

    /// مُسْتَمِدّ, which derivative, answered right: no chart, so no Full table, and a
    /// grid with one fact no row names.
    static func right() -> AnswerSheet {
        AnswerSheet(
            verdict: .tick, verdictWord: "Correct",
            verdictNote: nil,
            incorrectRows: nil,
            fullTable: nil,
            diff: nil,
            facts: AnswerSheetFacts(
                word: "مُسْتَمِدّ",
                sourceLines: [
                    AnswerSheetSourceLine("Root", .rootLetters(["م", "د", "د"])),
                    AnswerSheetSourceLine("Verb", .text("اِسْتَمَدَّ يَسْتَمِدُّ · Form X")),
                ],
                grid: [AnswerSheetFact(label: nil, arabic: "اسْم فَاعِل", english: "doer noun")],
                notes: []),
            tips: [],
            continueButton: AnswerSheetButton("Continue") {},
            quitButton: AnswerSheetButton("Quit") {},
            height: tall,
            room: room)
    }

    /// يَظْهَرَ written for يَظْهَرُ: the diff, then the word's verb and its meaning.
    static func writeMiss() -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: nil,
            incorrectRows: nil,
            seeWhy: "See why",
            fullTable: AnswerSheetButton("Full table") {},
            diff: AnswerDiff(typed: "يَظْهَرَ", typedLabel: "You wrote", expected: "يَظْهَرُ", expectedLabel: "Correct",
                             marking: [3], note: "It diverges at letter 4."),
            facts: AnswerSheetFacts(
                word: "يَظْهَرُ",
                sourceLines: [
                    AnswerSheetSourceLine("Root", .rootLetters(["ظ", "ه", "ر"])),
                    AnswerSheetSourceLine("Verb", .text("ظَهَرَ يَظْهَرُ · Form I")),
                ],
                grid: [AnswerSheetFact(label: "Meaning", arabic: nil, english: "to appear")],
                notes: []),
            tips: [
                AnswerSheetTip(rowName: nil, line: TipLine(
                    rule: "A marfūʿ muḍāriʿ ends in a ḍamma.",
                    arabicExample: ["يَكْتُبُ"])),
            ],
            continueButton: AnswerSheetButton("Continue") {},
            quitButton: AnswerSheetButton("Quit") {},
            height: tall,
            room: room)
    }

    static let short = AnswerSheetHeight.short(open: AnswerSheetButton("Show the explanation") {})
    static let tall = AnswerSheetHeight.tall(close: AnswerSheetButton("Hide the explanation") {})
    /// Too little short room for every block, so a short sheet is the head and Continue;
    /// no limit when tall, so a tall one shows every block.
    static let room = AnswerSheetRoom(short: 120, tall: nil)
}
