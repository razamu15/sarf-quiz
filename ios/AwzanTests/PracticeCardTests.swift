// Practice's three cards: their order, which one a tap leaves open, when the closed cards show their line, and when a card is unavailable.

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

    // MARK: Availability

    private static func draft(_ quizType: QuizType) -> PlanDraft {
        var draft = PlanDraft.firstOpen(length: .fixed(15))
        draft.quizType = quizType
        return draft
    }

    /// The charts card is unavailable for a derived noun quiz, with its reason, and
    /// available for every other kind. The other two cards are always available.
    @Test(arguments: QuizType.allCases)
    func theChartsCardIsUnavailableOnlyForDerivedNouns(_ quizType: QuizType) {
        let draft = Self.draft(quizType)
        let charts = PracticeCard.availability(of: .charts, for: draft)
        if quizType == .derived {
            #expect(charts == .unavailable(reason: "Charts do not apply to derived nouns."))
        } else {
            #expect(charts == .available)
        }
        #expect(charts.isAvailable == quizType.wordsSitInCharts)
        #expect(PracticeCard.availability(of: .quizType, for: draft) == .available)
        #expect(PracticeCard.availability(of: .verbs, for: draft) == .available)
    }

    /// An unavailable card is never shown open, whichever the screen holds; an
    /// available one keeps its place.
    @Test func anUnavailableCardIsNeverShownOpen() {
        let derived = Self.draft(.derived)
        let identify = Self.draft(.identify)
        #expect(PracticeCard.shownOpen(.charts, for: derived) == nil)
        #expect(PracticeCard.shownOpen(.charts, for: identify) == .charts)
        #expect(PracticeCard.shownOpen(.verbs, for: derived) == .verbs)
        #expect(PracticeCard.shownOpen(nil, for: derived) == nil)
    }

    /// The student's chart choices are kept while the card is off and are back, with
    /// the card, on a kind that uses charts.
    @Test func theChartChoicesSurviveARoundTripThroughDerivedNouns() {
        var draft = Self.draft(.identify)
        draft.toggle(Tense.amr)
        draft.toggle(Voice.majhul)
        draft.toggle(Mood.nasb)
        let before = (draft.tenses, draft.voices, draft.moods)
        let answerBefore = PracticeCardAnswers.charts(draft)

        draft.quizType = .derived
        #expect(!PracticeCard.availability(of: .charts, for: draft).isAvailable)
        #expect(draft.tenses == before.0 && draft.voices == before.1 && draft.moods == before.2)
        #expect(PracticeCardAnswers.charts(draft) == answerBefore)

        draft.quizType = .produce
        #expect(PracticeCard.availability(of: .charts, for: draft) == .available)
        #expect(draft.tenses == before.0 && draft.voices == before.1 && draft.moods == before.2)
    }
}
