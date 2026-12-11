// The answer sheets the gallery shows: a Form II word, a Form I word, a word whose root has no Form I, a right answer and a typed miss.

import SwiftUI

/// The sheets of the gallery's answer-sheet pages, worded as the quiz words them, the
/// words and verbs as the lexicon has them, the tips as the tip tables word them.
///
/// Used by: AnswerSheetBench.
@MainActor enum AnswerSheetBenchSamples {
    /// يُقَدِّمَانِ read as يُقَدِّمُ: Form II, the Pronoun row missed. قدم is in the
    /// lexicon in Form I, so the sheet names that verb.
    static func formII(_ height: AnswerSheetHeight) -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: [.plain("Four rows right · "), .axisName("Pronoun"), .plain(" missed.")],
            seeWhy: "See why",
            fullTable: AnswerSheetButton("Full table") {},
            diff: nil,
            facts: AnswerSheetFacts(
                word: "يُقَدِّمَانِ",
                sourceLines: [
                    AnswerSheetSourceLine("Root", .rootLetters(["ق", "د", "م"])),
                    AnswerSheetSourceLine("Verb", .text("قَدَّمَ يُقَدِّمُ · Form II")),
                    AnswerSheetSourceLine("Form I", .text("قَدُمَ يَقْدُمُ · “to be old / ancient”")),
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

    /// تَنْصُرُ with the Pronoun row missed: Form I, so no second verb; its bāb is a note.
    static func formI() -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: [.plain("Four rows right · "), .axisName("Pronoun"), .plain(" missed.")],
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

    /// يَشْتَرِكُونَ with the Tense row missed: Form VIII of شرك, which the lexicon has in
    /// no Form I, so the sheet says nothing of one.
    static func noFormI() -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: [.plain("Four rows right · "), .axisName("Tense"), .plain(" missed.")],
            seeWhy: "See why",
            fullTable: AnswerSheetButton("Full table") {},
            diff: nil,
            facts: AnswerSheetFacts(
                word: "يَشْتَرِكُونَ",
                sourceLines: [
                    AnswerSheetSourceLine("Root", .rootLetters(["ش", "ر", "ك"])),
                    AnswerSheetSourceLine("Verb", .text("اِشْتَرَكَ يَشْتَرِكُ · Form VIII")),
                ],
                grid: [
                    AnswerSheetFact(label: "Tense", arabic: "مُضَارِع", english: "present"),
                    AnswerSheetFact(label: "Iʿrāb", arabic: "مَرْفُوع", english: "marfūʿ"),
                    AnswerSheetFact(label: "Voice", arabic: "مَعْرُوف", english: "maʿrūf"),
                    AnswerSheetFact(label: "Pronoun", arabic: "هُمْ", english: "they (m, 3+)"),
                ],
                notes: ["Form VIII (iftiʿāl) takes no bāb."]),
            tips: [
                AnswerSheetTip(rowName: "Tense", line: TipLine(
                    rule: "In Forms VII, VIII and X a māḍī opens on a hamzat al-waṣl. A muḍāriʿ has its prefix there instead.",
                    arabicExample: ["اِنْكَسَرَ", "يَنْكَسِرُ"])),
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
            fullTable: nil,
            diff: nil,
            facts: AnswerSheetFacts(
                word: "مُسْتَمِدّ",
                sourceLines: [
                    AnswerSheetSourceLine("Root", .rootLetters(["م", "د", "د"])),
                    AnswerSheetSourceLine("Verb", .text("اِسْتَمَدَّ يَسْتَمِدُّ · Form X")),
                    AnswerSheetSourceLine("Form I", .text("مَدَّ يَمُدُّ · “to stretch out / extend”")),
                ],
                grid: [AnswerSheetFact(label: nil, arabic: "اسْم فَاعِل", english: "doer noun")],
                notes: []),
            tips: [],
            continueButton: AnswerSheetButton("Continue") {},
            quitButton: AnswerSheetButton("Quit") {},
            height: tall,
            room: room)
    }

    /// يَظْهَرَ written for يَظْهَرُ: the diff, then the word's verb and its meaning, which
    /// no row names.
    static func writeMiss() -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: nil,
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
                grid: [AnswerSheetFact(label: nil, arabic: nil, english: "to appear")],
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
