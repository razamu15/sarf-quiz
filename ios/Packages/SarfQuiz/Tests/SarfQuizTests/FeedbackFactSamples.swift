// The facts the feedback tests expect, written out in letters, not read from the glossary.

@testable import SarfQuiz

extension FeedbackFact {
    static let formI = FeedbackFact(.form, arabic: "الثلاثي المجرد", english: "Form I")
    static let formII = FeedbackFact(.form, arabic: "بَابُ التَّفْعِيل", english: "Form II")
    static let formIII = FeedbackFact(.form, arabic: "بَابُ المُفَاعَلَة", english: "Form III")
    static let formIV = FeedbackFact(.form, arabic: "بَابُ الإِفْعَال", english: "Form IV")
    static let formVI = FeedbackFact(.form, arabic: "بَابُ التَّفَاعُل", english: "Form VI")
    static let formVIII = FeedbackFact(.form, arabic: "بَابُ الافْتِعَال", english: "Form VIII")
    static let formX = FeedbackFact(.form, arabic: "بَابُ الاسْتِفْعَال", english: "Form X")

    static let past = FeedbackFact(.tense, arabic: "مَاضٍ", english: "past")
    static let present = FeedbackFact(.tense, arabic: "مُضَارِع", english: "present")
    static let command = FeedbackFact(.tense, arabic: "أَمْر", english: "command")

    static let maruf = FeedbackFact(.voice, arabic: "مَعْرُوف", english: "maʿrūf")
    static let majhul = FeedbackFact(.voice, arabic: "مَجْهُول", english: "majhūl")

    static let marfu = FeedbackFact(.irabState, arabic: "مَرْفُوع", english: "marfūʿ")
    static let mansub = FeedbackFact(.irabState, arabic: "مَنْصُوب", english: "manṣūb")
    static let majzum = FeedbackFact(.irabState, arabic: "مَجْزُوم", english: "majzūm")
    static let mabni = FeedbackFact(.irabState, arabic: "مَبْنِيّ", english: "mabnī — no iʿrāb")

    static let fathaDamma = FeedbackFact(.bab, arabic: "نَصَرَ يَنْصُرُ", english: "fatḥa / ḍamma")

    static let ismFail = FeedbackFact(.derivedNounType, arabic: "اسْم فَاعِل", english: "doer noun")
    static let ismMaful = FeedbackFact(.derivedNounType, arabic: "اسْم مَفْعُول", english: "receiver noun")
    static let masdar = FeedbackFact(.derivedNounType, arabic: "مَصْدَر", english: "verbal noun")

    /// A root, by its three letters joined: نصر.
    static func root(_ letters: String) -> FeedbackFact {
        FeedbackFact(.root, arabic: letters, english: nil)
    }

    /// The Form I verb of a word's root: its citation and meaning.
    static func formIVerb(_ citation: String, _ meaning: String) -> FeedbackFact {
        FeedbackFact(.formIVerb, arabic: citation, english: meaning)
    }

    /// A pronoun: هِيَ, she.
    static func doer(_ arabic: String, _ english: String) -> FeedbackFact {
        FeedbackFact(.doer, arabic: arabic, english: english)
    }

    /// What the verb means, in English only.
    static func meaning(_ english: String) -> FeedbackFact {
        FeedbackFact(.meaning, arabic: nil, english: english)
    }
}
