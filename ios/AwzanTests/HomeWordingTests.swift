// Home's own words: Quick practice's title, line and switch, each row's title, why a drill can't start, and a quotation's kind.

import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Home's words")
struct HomeWordingTests {
    @Test func quickPractice() {
        #expect(HomeWording.quickPracticeTitle == "Quick practice")
        #expect(HomeWording.quickPracticeLine == "Pick a set of verbs, then press Start.")
        #expect(HomeWording.start == "Start")
    }

    /// The switch draws each drill's short name and Arabic and reads out its full one, in the drills' order.
    @Test func theSwitchsSegments() {
        let segments = HomeQuickPracticeSection.segments
        #expect(segments.map(\.value) == [.salim, .mutall, .mazeed])
        #expect(segments.map(\.english) == ["Sound", "Weak", "Mazīd"])
        #expect(segments.map(\.arabic) == ["سَالِم", "مُعْتَلّ", "مَزِيد فِيه"])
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

    @Test func theQuotationKinds() {
        #expect(HomeQuote.SourceKind.allCases.map(\.label) == ["Qurʾān", "Ḥadīth", "Athar", "Said by"])
    }
}
