// Home's weakest row: the question's label and its accuracy, in words and for the meter, and no row while there is none to name.

import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Home's weakest row")
struct HomeStatsSectionTests {
    @Test func theRowNamesTheQuestionAndItsAccuracy() {
        let mood = CategoryAccuracy(judgementCategory: .mood, accuracy: Accuracy(correct: 23, answered: 40))
        #expect(HomeStatsSection.weakestQuestion(.read(mood))
                == WeakestQuestion(heading: "Weakest question", question: "Iʿrāb",
                                   accuracyText: "58% of 40 answers", accuracy: 0.575))
    }

    /// Too few answers, or a failed read: no row.
    @Test func noRowWithoutOne() {
        #expect(HomeStatsSection.weakestQuestion(.read(nil)) == nil)
        #expect(HomeStatsSection.weakestQuestion(.failed) == nil)
    }
}
