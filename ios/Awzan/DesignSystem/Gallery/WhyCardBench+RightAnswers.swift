// The gallery's Why? cards for rows with nothing picked wrong: each lists the right answers, found and missed.

import SwiftUI

/// The three lists WhyCardBench shows.
///
/// Used by: WhyCardBench's body.
extension WhyCardBench {
    /// تُحَاجَيْنَ: two pronouns, the second chip's name the longest the list holds.
    static var foundCard: some View {
        list("Iʿrāb", found: "Both are right. You found one of the two.",
             answers: [answer("marfūʿ", isPicked: true, lead: "أَنْتِ", "تُحَاجَيْنَ"),
                       answer("mabnī — no iʿrāb", isPicked: false, lead: "أَنْتُنَّ", "تُحَاجَيْنَ")],
             tip: TipLine(rule: "Here the nūn can be the marfūʿ ending or the nūn of هُنَّ and أَنْتُنَّ, so marfūʿ and "
                          + "mabnī are both right.",
                          arabicExample: ["يَدْعُونَ", "تَرْمِينَ"]))
    }

    /// تُسَامِي: three answers, two of them with a pronoun and a particle.
    static var foundThreeCard: some View {
        list("Iʿrāb", found: "All three are right. You found two.",
             answers: [answer("marfūʿ", isPicked: true, lead: "هِيَ", "تُسَامِي"),
                       answer("manṣūb", isPicked: true, lead: "أَنْتِ لَنْ", "تُسَامِي"),
                       answer("majzūm", isPicked: false, lead: "أَنْتِ لَمْ", "تُسَامِي")],
             tip: TipLine(rule: "Here the yāʾ can end هِيَ or أَنْتَ in marfūʿ, or أَنْتِ in manṣūb and majzūm once its nūn "
                          + "drops, so every one of them is right.",
                          arabicExample: ["تَرْمِي", "لَنْ تَرْمِي"]))
    }

    /// بِعْتَ: the same word in both voices, told apart by its English.
    static var foundVoiceCard: some View {
        list("Voice", found: "Both are right. You found one of the two.",
             answers: [answer("maʿrūf", isPicked: true, lead: nil, "بِعْتَ", meaning: "you (m) sold"),
                       answer("majhūl", isPicked: false, lead: nil, "بِعْتَ", meaning: "you (m) were sold")],
             tip: TipLine(rule: "This word is written the same in both voices. Both are right.", arabicExample: ["بِعْتُ"]))
    }

    private static func list(_ title: String, found: String, answers: [WhyCardRightAnswer], tip: TipLine) -> some View {
        WhyCard(title: title, contents: .rightAnswers(found: found, answers: answers), tip: tip,
                close: AnswerSheetButton("Got it") {})
    }

    private static func answer(_ name: String, isPicked: Bool, lead: String?, _ word: String,
                               meaning: String? = nil) -> WhyCardRightAnswer {
        WhyCardRightAnswer(name: name, isPicked: isPicked, status: isPicked ? "you picked this" : "you missed this",
                           lead: lead, word: word, meaning: meaning)
    }
}
