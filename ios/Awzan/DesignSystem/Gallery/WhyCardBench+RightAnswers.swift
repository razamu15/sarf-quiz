// The gallery's Explain cards for rows with nothing picked wrong: each lists the right answers, found and missed.

import SwiftUI

/// The four lists WhyCardBench shows.
///
/// Used by: WhyCardBench's body.
extension WhyCardBench {
    /// تُحَاجَيْنَ: two pronouns, the second chip's name the longest the list holds.
    static var foundCard: some View {
        list("Iʿrāb", found: "Both are right. You found one of the two.",
             answers: [answer("marfūʿ", isPicked: true, pronoun: "أَنْتِ", "تُحَاجَيْنَ"),
                       answer("mabnī — no iʿrāb", isPicked: false, pronoun: "أَنْتُنَّ", "تُحَاجَيْنَ")],
             tip: TipLine(rule: "Here the nūn can be the marfūʿ ending or the nūn of هُنَّ and أَنْتُنَّ, so marfūʿ and "
                          + "mabnī are both right.",
                          arabicExample: ["يَدْعُونَ", "تَرْمِينَ"]))
    }

    /// تُسَامِي: three answers, two of them with a pronoun and a particle.
    static var foundThreeCard: some View {
        list("Iʿrāb", found: "All three are right. You found two.",
             answers: [answer("marfūʿ", isPicked: true, pronoun: "هِيَ", "تُسَامِي"),
                       answer("manṣūb", isPicked: true, pronoun: "أَنْتِ", particle: "لَنْ", "تُسَامِي"),
                       answer("majzūm", isPicked: false, pronoun: "أَنْتِ", particle: "لَمْ", "تُسَامِي")],
             tip: TipLine(rule: "Here the yāʾ can end هِيَ or أَنْتَ in marfūʿ, or أَنْتِ in manṣūb and majzūm once its nūn "
                          + "drops, so every one of them is right.",
                          arabicExample: ["تَرْمِي", "لَنْ تَرْمِي"]))
    }

    /// تَنْصُرُ: the Pronoun row, with the button that opens the full table.
    static var foundPronounCard: some View {
        list("Pronoun", found: "Both are right. You found one of the two.",
             answers: [answer("she", isPicked: true, pronoun: "هِيَ", "تَنْصُرُ"),
                       answer("you (m)", isPicked: false, pronoun: "أَنْتَ", "تَنْصُرُ")],
             tip: TipLine(rule: "In the muḍāriʿ, هِيَ and أَنْتَ are written the same: the prefix تـ with no ending. "
                          + "Both are right.",
                          arabicExample: ["تَكْتُبُ"]),
             openTable: AnswerSheetButton("See the full table") {})
    }

    /// بِعْتَ: the same word in both voices, told apart by its English.
    static var foundVoiceCard: some View {
        list("Voice", found: "Both are right. You found one of the two.",
             answers: [answer("maʿrūf", isPicked: true, "بِعْتَ", meaning: "you (m) sold"),
                       answer("majhūl", isPicked: false, "بِعْتَ", meaning: "you (m) were sold")],
             tip: TipLine(rule: "This word is written the same in both voices. Both are right.", arabicExample: ["بِعْتُ"]))
    }

    private static func list(_ title: String, found: String, answers: [WhyCardRightAnswer], tip: TipLine,
                             openTable: AnswerSheetButton? = nil) -> some View {
        WhyCard(title: title, contents: .rightAnswers(found: found, answers: answers), tip: tip,
                openTable: openTable, close: AnswerSheetButton("Got it") {})
    }

    private static func answer(_ name: String, isPicked: Bool, pronoun: String? = nil, particle: String? = nil,
                               _ word: String, meaning: String? = nil) -> WhyCardRightAnswer {
        WhyCardRightAnswer(name: name, isPicked: isPicked, status: isPicked ? "you picked this" : "you missed this",
                           pronoun: pronoun, particle: particle, word: word, meaning: meaning)
    }
}
