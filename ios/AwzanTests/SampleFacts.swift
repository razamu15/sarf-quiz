// The answer-sheet facts the app's tests build feedback from, written out in letters.

@testable import SarfQuiz

extension FeedbackFact {
    static let formI = FeedbackFact(.form, arabic: "الثلاثي المجرد", english: "Form I")
    static let formVII = FeedbackFact(.form, arabic: "بَابُ الانْفِعَال", english: "Form VII")
    static let formX = FeedbackFact(.form, arabic: "بَابُ الاسْتِفْعَال", english: "Form X")

    static let present = FeedbackFact(.tense, arabic: "مُضَارِع", english: "present")
    static let maruf = FeedbackFact(.voice, arabic: "مَعْرُوف", english: "maʿrūf")
    static let marfu = FeedbackFact(.irabState, arabic: "مَرْفُوع", english: "marfūʿ")
    static let mansub = FeedbackFact(.irabState, arabic: "مَنْصُوب", english: "manṣūb")
    static let she = FeedbackFact(.doer, arabic: "هِيَ", english: "she")
    static let he = FeedbackFact(.doer, arabic: "هُوَ", english: "he")
    static let fathaDamma = FeedbackFact(.bab, arabic: "نَصَرَ يَنْصُرُ", english: "fatḥa / ḍamma")

    static let ismFail = FeedbackFact(.derivedNounType, arabic: "اسْم فَاعِل", english: "doer noun")
    static let ismMaful = FeedbackFact(.derivedNounType, arabic: "اسْم مَفْعُول", english: "receiver noun")

    /// What the verb means, in English only.
    static func meaning(_ english: String) -> FeedbackFact {
        FeedbackFact(.meaning, arabic: nil, english: english)
    }
}
