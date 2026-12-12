// The answers an Explain card keeps in its strip: from a list of right answers, and from a wrong pick against what is right.

import Testing
@testable import Awzan

@MainActor
struct WhyCardStripTests {
    private let he = ChipLabel(english: "he", arabic: "هُوَ")
    private let she = ChipLabel(english: "she", arabic: "هِيَ")
    private let youM = ChipLabel(english: "you (m)", arabic: "أَنْتَ")

    private func columns(picked: [ChipLabel], right: [ChipLabel]) -> WhyCardContents {
        .pickedAgainstRight(pickedHead: "You picked", picked: picked, rightHead: "It is", right: right, words: nil)
    }

    /// Each right answer, found or left out, with its pronoun and without its particle.
    @Test func aHalfRightRowKeepsEveryRightAnswer() {
        let contents = WhyCardContents.rightAnswers(found: "Both are right. You found one of the two.", answers: [
            WhyCardRightAnswer(name: "she", isPicked: true, status: "you picked this", pronoun: "هِيَ", particle: nil,
                               word: "تُسَامِي", meaning: nil),
            WhyCardRightAnswer(name: "you (f)", isPicked: false, status: "you missed this", pronoun: "أَنْتِ",
                               particle: "لَنْ", word: "تُسَامِي", meaning: nil),
        ])
        #expect(contents.stripAnswers == [
            WhyCardStripAnswer(mark: .right, label: she),
            WhyCardStripAnswer(mark: .missed, label: ChipLabel(english: "you (f)", arabic: "أَنْتِ")),
        ])
    }

    /// An answer with no pronoun beside it keeps its name alone.
    @Test func anAnswerWithNoPronounKeepsItsName() {
        let contents = WhyCardContents.rightAnswers(found: "", answers: [
            WhyCardRightAnswer(name: "masculine", isPicked: true, status: "", pronoun: nil, particle: nil, word: "تَنْصُرُ",
                               meaning: nil),
        ])
        #expect(contents.stripAnswers == [WhyCardStripAnswer(mark: .right, label: ChipLabel(english: "masculine"))])
    }

    @Test func aWrongPickStandsBeforeWhatIsRight() {
        #expect(columns(picked: [he], right: [she, youM]).stripAnswers == [
            WhyCardStripAnswer(mark: .wrong, label: he),
            WhyCardStripAnswer(mark: .right, label: she),
            WhyCardStripAnswer(mark: .right, label: youM),
        ])
    }

    /// She was picked beside he and is right, so only he is crossed.
    @Test func aRightPickBesideAWrongOneIsNotCrossed() {
        #expect(columns(picked: [he, she], right: [she, youM]).stripAnswers == [
            WhyCardStripAnswer(mark: .wrong, label: he),
            WhyCardStripAnswer(mark: .right, label: she),
            WhyCardStripAnswer(mark: .right, label: youM),
        ])
    }
}
