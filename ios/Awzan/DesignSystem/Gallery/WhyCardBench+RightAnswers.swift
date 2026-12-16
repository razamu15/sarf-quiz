// The gallery's Explain cards for rows with nothing picked wrong: each lists the right answers, found and missed.

import SwiftUI

/// The five lists WhyCardBench shows.
///
/// Used by: WhyCardBench's body.
extension WhyCardBench {
    /// تُحَاجَيْنَ: two pronouns, the second chip's name the longest the list holds.
    static var foundCard: some View {
        list("Iʿrāb", found: "Both are right. You found one of the two.",
             answers: [answer("marfūʿ", isPicked: true, pronoun: "أَنْتِ", "تُحَاجَيْنَ"),
                       answer("mabnī — no iʿrāb", isPicked: false, pronoun: "أَنْتُنَّ", "تُحَاجَيْنَ")],
             tip: TipLine(rule: "In nāqiṣ the weak letter drops before ـونَ and ـينَ, so the word can end up "
                          + "looking just like هُنَّ or أَنْتُنَّ. One is marfūʿ and the other is mabnī, so "
                          + "both are right.",
                          arabicExample: ["يَدْعُونَ", "تَقْضِينَ"]))
    }

    /// تُسَامِي: three answers, two of them with a pronoun and a particle.
    static var foundThreeCard: some View {
        list("Iʿrāb", found: "All three are right. You found two.",
             answers: [answer("marfūʿ", isPicked: true, pronoun: "هِيَ", "تُسَامِي"),
                       answer("manṣūb", isPicked: true, pronoun: "أَنْتِ", particle: "لَنْ", "تُسَامِي"),
                       answer("majzūm", isPicked: false, pronoun: "أَنْتِ", particle: "لَمْ", "تُسَامِي")],
             tip: TipLine(rule: "Without لَنْ or لَمْ this is هِيَ or أَنْتَ. After them it's أَنْتِ, because "
                          + "the nūn of ـينَ drops. So all of them are right.",
                          arabicExample: ["تَقْضِي", "لَنْ تَقْضِي"]))
    }

    /// تَنْصُرُ: the Pronoun row, with the button that opens the full table.
    static var foundPronounCard: some View {
        list("Pronoun", found: "Both are right. You found one of the two.",
             answers: [answer("she", isPicked: true, pronoun: "هِيَ", "تَنْصُرُ"),
                       answer("you (m)", isPicked: false, pronoun: "أَنْتَ", "تَنْصُرُ")],
             tip: TipLine(rule: "In the muḍāriʿ هِيَ and أَنْتَ are always written the same. It's the prefix تـ "
                          + "with no ending, so both are right.",
                          arabicExample: ["تَنْصُرُ"]),
             openTable: AnswerSheetButton("See the full table") {})
    }

    /// تَنْصُرُ: the Person row, each answer named in full.
    static var foundPersonCard: some View {
        list("Person", found: "Both are right. You found one of the two.",
             answers: [answer("3rd person", isPicked: true, pronoun: "هِيَ", "تَنْصُرُ"),
                       answer("2nd person", isPicked: false, pronoun: "أَنْتَ", "تَنْصُرُ")],
             tip: TipLine(rule: "In the muḍāriʿ هِيَ and أَنْتَ are always written the same. It's the prefix تـ "
                          + "with no ending, so both are right.",
                          arabicExample: ["تَنْصُرُ"]))
    }

    /// بِعْتَ: the same word in both voices, told apart by its English.
    static var foundVoiceCard: some View {
        list("Voice", found: "Both are right. You found one of the two.",
             answers: [answer("maʿrūf", isPicked: true, "بِعْتَ", meaning: "you (m) sold"),
                       answer("majhūl", isPicked: false, "بِعْتَ", meaning: "you (m) were sold")],
             tip: TipLine(rule: "The māḍī majhūl of ajwaf has a kasra on the ف kalima, and here the maʿrūf has "
                          + "one too. The weak letter is dropped, so nothing else can tell them apart. Both "
                          + "are right.",
                          arabicExample: ["بِعْتُ", "خِفْتُ"]))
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
