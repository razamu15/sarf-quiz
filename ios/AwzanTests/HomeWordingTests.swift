// Home's own words: the sentence, Quick practice's title, line and switch, each row's title, why a drill can't start, an accuracy in whole percent, and a quotation's kind.

import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Home's words")
struct HomeWordingTests {
    @Test func theSentenceAndQuickPractice() {
        #expect(HomeWording.tagline == "The easiest way to learn ṣarf")
        #expect(HomeWording.quickPracticeTitle == "Quick practice")
        #expect(HomeWording.quickPracticeLine == "Pick a set of verbs, then press Start.")
        #expect(HomeWording.start == "Start")
    }

    /// The switch draws each drill's short name and reads out its full one, in the drills' order.
    @Test func theSwitchsSegments() {
        let segments = HomeQuickPracticeSection.segments
        #expect(segments.map(\.value) == [.salim, .mutall, .mazeed])
        #expect(segments.map(\.english) == ["Sound", "Weak", "Mazīd"])
        #expect(segments.map(\.spokenName) == ["Sound verbs", "Weak verbs", "Mazīd fīhi"])
        #expect(segments.map(\.disabledReason) == [nil, nil, nil])
    }

    @Test func eachRowsTitle() {
        #expect(HomeDestination.allCases.map(\.title) == ["Build your own quiz", "Look up a verb", "See my weak spots"])
    }

    @Test func eachReasonADrillCantStart() {
        #expect(HomeModel.CannotStartReason.noWords.explanation == "None of this drill's verbs can be drawn yet.")
        #expect(HomeModel.CannotStartReason.gaveNoQuestion.explanation == "This drill could not make a question.")
    }

    /// Whole percent, a half rounded up, as the prototype's Math.round. The Stats wording writes it.
    @Test func wholePercent() {
        #expect(HomeWording.wholePercent(Accuracy(correct: 24, answered: 25)) == 96)
        #expect(HomeWording.wholePercent(Accuracy(correct: 1, answered: 8)) == 13)
        #expect(HomeWording.wholePercent(Accuracy(correct: 2, answered: 3)) == 67)
        #expect(HomeWording.wholePercent(Accuracy(correct: 0, answered: 3)) == 0)
        #expect(HomeWording.wholePercent(Accuracy(correct: 3, answered: 3)) == 100)
        #expect(HomeWording.percent(Accuracy(correct: 71, answered: 100)) == "71%")
        #expect(HomeWording.count(1204) == "1,204")
    }

    @Test func theQuotationKinds() {
        #expect(HomeQuote.SourceKind.allCases.map(\.label) == ["Qurʾān", "Ḥadīth", "Athar", "Said by"])
    }
}
