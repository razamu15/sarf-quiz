// Practice's three cards: their order, which one a tap leaves open, and when the closed cards show their line.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

struct PracticeCardTests {
    @Test func theCardsAreStackedQuestionVerbsCharts() {
        #expect(PracticeCard.allCases == [.quizType, .verbs, .charts])
    }

    /// A tap opens its card and closes the one open; a tap on the open card closes it.
    @Test(arguments: [
        (PracticeCard.verbs, PracticeCard?.none, PracticeCard?.some(.verbs)),
        (.charts, .verbs, .charts),
        (.quizType, .charts, .quizType),
        (.verbs, .verbs, nil),
        (.charts, .charts, nil),
    ])
    func aTapOpensItsCardOrClosesIt(tapped: PracticeCard, open: PracticeCard?, after: PracticeCard?) {
        #expect(PracticeCard.open(afterTapping: tapped, whileOpen: open) == after)
    }

    /// One card at most is open after any run of taps, and it is the last one tapped,
    /// unless that tap closed it.
    @Test func atMostOneCardIsOpen() {
        var open: PracticeCard?
        for tapped in [PracticeCard.quizType, .verbs, .verbs, .charts, .quizType, .quizType] {
            open = PracticeCard.open(afterTapping: tapped, whileOpen: open)
        }
        #expect(open == nil)
        open = PracticeCard.open(afterTapping: .charts, whileOpen: .verbs)
        #expect(open == .charts)
    }

    /// The closed cards show their line only while every card is closed.
    @Test func theClosedCardsShowTheirLineOnlyWhileNoneIsOpen() {
        #expect(PracticeCard.closedCardsShowTheirLine(whileOpen: nil))
        for card in PracticeCard.allCases {
            #expect(!PracticeCard.closedCardsShowTheirLine(whileOpen: card), "\(card)")
        }
    }
}
