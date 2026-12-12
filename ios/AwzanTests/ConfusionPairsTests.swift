// The confusion pairs: wrong verdicts read from the saved answers, counted as what was picked against what was wanted.

import Foundation
import SarfCore
import Testing
@testable import Awzan
@testable import SarfQuiz
@testable import SarfTips

@MainActor
@Suite("Confusion pairs")
struct ConfusionPairsTests {
    private let answeredAt = HistoryContainer.answeredAt

    /// The تَنْصُرُ card with only the doer row wrong, its chips picked as given.
    ///
    /// Used by: aSetPickedInAnotherOrderIsTheSamePair.
    private func doerMissed(picking picked: [OptionKey], at time: Date) throws -> Answer {
        let answer = try SampleAnswers.parseAnswer(wrong: [.doer], at: time)
        guard case .parse(let rows) = answer.given else { preconditionFailure("a parse answer has rows") }
        let judged = rows.map { $0.axis == .doer ? AxisJudgement(axis: .doer, picked: picked, isCorrect: false) : $0 }
        return Answer(question: answer.question, given: .parse(rows: judged), isCorrect: false, answeredAt: time)
    }

    /// A counted mistake without its example word, which the example tests check apart.
    ///
    /// Used by: the tests below.
    private struct Tally: Equatable {
        let confusionPair: ConfusionPair
        let count: Int
        let lastMadeAt: Date

        init(confusionPair: ConfusionPair, count: Int, lastMadeAt: Date) {
            self.confusionPair = confusionPair
            self.count = count
            self.lastMadeAt = lastMadeAt
        }

        init(_ pairCount: ConfusionPairCount) {
            self.init(confusionPair: pairCount.confusionPair, count: pairCount.count, lastMadeAt: pairCount.lastMadeAt)
        }
    }

    /// One Practice session of these answers.
    ///
    /// Used by: the tests below.
    private func history(of answers: [Answer]) throws -> RecordedHistory {
        let history = try RecordedHistory()
        try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt, answers: answers,
                         endedAt: answeredAt + 600)
        return history
    }

    @Test func noHistoryIsNoMistakes() throws {
        let history = try RecordedHistory()
        #expect(try history.stats.confusionPairs(upTo: 5) == ConfusionPairs(pairCounts: [], unreadableQuestionCount: 0))
    }

    /// The doer row of تَنْصُرُ wanted she and you (m); picking she alone is the set
    /// {she} against the set {she, you (m)}.
    @Test func aManyPickRowIsTheSetPickedAgainstTheSetWanted() throws {
        let history = try history(of: [try SampleAnswers.parseAnswer(wrong: [.doer], at: answeredAt)])
        let pairs = try history.stats.confusionPairs(upTo: 5)
        #expect(pairs.unreadableQuestionCount == 0)
        #expect(pairs.pairCounts.map(Tally.init) == [
            Tally(confusionPair: .keys(category: .doer, picked: [.pronounSlot(.p3fs)],
                                       wanted: [.pronounSlot(.p3fs), .pronounSlot(.p2ms)]),
                  count: 1, lastMadeAt: answeredAt),
        ])
    }

    /// A mistake keeps the word it was last made on, as the card showed it, and the
    /// tip the answer sheet gave for it.
    @Test func aMistakeKeepsItsWordAndTip() throws {
        let history = try history(of: [try SampleAnswers.parseAnswer(wrong: [.doer], at: answeredAt)])
        let example = try #require(try history.stats.confusionPairs(upTo: 5).pairCounts.first).latestExample
        #expect(example.shownWord == "تَنْصُرُ")
        #expect(example.wordSpec.slot == .p3fs)
        #expect(example.tip == .named("doer-same-hiya-anta"))
    }

    /// Write the word shows no Arabic, so its mistake keeps no word to show.
    @Test func aTypedMistakeKeepsNoShownWord() throws {
        let history = try history(of: [try SampleAnswers.produceAnswer(isCorrect: false, at: answeredAt)])
        let example = try #require(try history.stats.confusionPairs(upTo: 5).pairCounts.first).latestExample
        #expect(example.shownWord == nil)
    }

    /// The doer missed twice, then tense missed later: the doer first for being made
    /// more often, then tense for being made last, then mood.
    @Test func mostOftenFirstThenMadeLast() throws {
        let history = try history(of: [
            try SampleAnswers.parseAnswer(wrong: [.doer], at: answeredAt),
            try SampleAnswers.parseAnswer(wrong: [.doer, .mood], at: answeredAt + 60),
            try SampleAnswers.parseAnswer(wrong: [.tense], at: answeredAt + 120),
        ])
        let pairs = try history.stats.confusionPairs(upTo: 5).pairCounts
        #expect(pairs.map(\.count) == [2, 1, 1])
        #expect(pairs.map(\.lastMadeAt) == [answeredAt + 60, answeredAt + 120, answeredAt + 60])
        #expect(pairs.map(\.confusionPair) == [
            .keys(category: .doer, picked: [.pronounSlot(.p3fs)], wanted: [.pronounSlot(.p3fs), .pronounSlot(.p2ms)]),
            .keys(category: .tense, picked: [.tense(.madi)], wanted: [.tense(.mudari)]),
            .keys(category: .mood, picked: [.irabState(.nasb)], wanted: [.irabState(.raf)]),
        ])
    }

    /// Two misses in one card at one time: the category first in case order goes first.
    @Test func aTieInCountAndTimeGoesToTheCategoryFirstInOrder() throws {
        let history = try history(of: [try SampleAnswers.parseAnswer(wrong: [.voice, .form], at: answeredAt)])
        let pairs = try history.stats.confusionPairs(upTo: 5).pairCounts
        #expect(pairs.map(\.confusionPair) == [
            .keys(category: .form, picked: [.form(.iii)], wanted: [.form(.i)]),
            .keys(category: .voice, picked: [.voice(.majhul)], wanted: [.voice(.malum)]),
        ])
        #expect(try history.stats.confusionPairs(upTo: 1).pairCounts.map(\.count) == [1])
    }

    /// He and you (f) picked in either order are one mistake, never a position.
    @Test func aSetPickedInAnotherOrderIsTheSamePair() throws {
        let history = try history(of: [
            try doerMissed(picking: [.pronounSlot(.p3ms), .pronounSlot(.p2fs)], at: answeredAt),
            try doerMissed(picking: [.pronounSlot(.p2fs), .pronounSlot(.p3ms)], at: answeredAt + 60),
        ])
        #expect(try history.stats.confusionPairs(upTo: 5).pairCounts.map(Tally.init) == [
            Tally(confusionPair: .keys(category: .doer, picked: [.pronounSlot(.p2fs), .pronounSlot(.p3ms)],
                                       wanted: [.pronounSlot(.p3fs), .pronounSlot(.p2ms)]),
                  count: 2, lastMadeAt: answeredAt + 60),
        ])
    }

    /// A typed word against the accepted one, and a wrong derived-noun pick; right
    /// answers have no mistake.
    @Test func typedAndChoiceMistakes() throws {
        let history = try history(of: [
            try SampleAnswers.produceAnswer(isCorrect: false, at: answeredAt),
            try SampleAnswers.produceAnswer(isCorrect: true, at: answeredAt + 30),
            try SampleAnswers.produceAnswer(isCorrect: false, at: answeredAt + 60),
            try SampleAnswers.whichNounAnswer(isCorrect: false, at: answeredAt + 90),
            try SampleAnswers.whichNounAnswer(isCorrect: true, at: answeredAt + 120),
        ])
        #expect(try history.stats.confusionPairs(upTo: 5).pairCounts.map(Tally.init) == [
            Tally(confusionPair: .typed(category: .produce, text: "يَنْصُرُ", acceptedWord: "يَنْصُرَ"),
                  count: 2, lastMadeAt: answeredAt + 60),
            Tally(confusionPair: .keys(category: .derivedKind, picked: [.derivedNounType(.ismFail)],
                                       wanted: [.derivedNounType(.ismMaful)]),
                  count: 1, lastMadeAt: answeredAt + 90),
        ])
    }

    /// The doer asked as gender, person and number: each wrong row is its own pair.
    @Test func aSplitDoerCardsRowsAreTheirOwnPairs() throws {
        let history = try history(of: [try SampleAnswers.splitDoerParseAnswer(wrong: [.person, .gender], at: answeredAt)])
        #expect(try history.stats.confusionPairs(upTo: 5).pairCounts.map(\.confusionPair) == [
            .keys(category: .gender, picked: [.grammaticalGender(.feminine)],
                  wanted: [.grammaticalGender(.masculine), .grammaticalGender(.feminine)]),
            .keys(category: .person, picked: [.grammaticalPerson(.third)],
                  wanted: [.grammaticalPerson(.second), .grammaticalPerson(.third)]),
        ])
    }

    /// An answer with a wrong row that can't be read is skipped and counted; one
    /// with every row right is never opened.
    @Test func anUnreadableAnswerWithAMistakeIsSkippedAndCounted() throws {
        let history = try RecordedHistory()
        let session = try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [.doer], at: answeredAt)],
                                       endedAt: nil)
        try history.addUnreadableAnswer(to: session, verdicts: [(.form, true), (.doer, false)], at: answeredAt + 30)
        try history.addUnreadableAnswer(to: session, verdicts: [(.form, true), (.doer, true)], at: answeredAt + 60)
        let pairs = try history.stats.confusionPairs(upTo: 5)
        #expect(pairs.unreadableQuestionCount == 1)
        #expect(pairs.pairCounts.map(\.count) == [1])
    }
}
