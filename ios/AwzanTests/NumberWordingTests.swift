// A count and an accuracy as the screens write them: a thousands comma, and whole percent.

import Testing
@testable import Awzan

struct NumberWordingTests {
    /// Whole percent, a half rounded up, as the prototype's Math.round. The Stats wording writes it.
    @Test func wholePercent() {
        #expect(NumberWording.wholePercent(Accuracy(correct: 24, answered: 25)) == 96)
        #expect(NumberWording.wholePercent(Accuracy(correct: 1, answered: 8)) == 13)
        #expect(NumberWording.wholePercent(Accuracy(correct: 2, answered: 3)) == 67)
        #expect(NumberWording.wholePercent(Accuracy(correct: 0, answered: 3)) == 0)
        #expect(NumberWording.wholePercent(Accuracy(correct: 3, answered: 3)) == 100)
        #expect(NumberWording.percent(Accuracy(correct: 71, answered: 100)) == "71%")
        #expect(NumberWording.count(1204) == "1,204")
    }
}
