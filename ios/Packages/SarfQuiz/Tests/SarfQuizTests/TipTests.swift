// The tip table's shape, and the two tips the answer sheet shows for an answer.
//
// The table's checks and the picker's properties are smoke.mjs's tip assertions;
// the expected tips are the JS table's, worked by hand.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private typealias Samples = QuestionSamples

@Suite("Tips")
struct TipTests {
    // MARK: The table

    @Test func everyTipIdIsUnique() {
        #expect(Set(Tip.all.map(\.id)).count == Tip.all.count)
    }

    /// Every row says something: an id, a sentence, and an example only when it
    /// has one.
    @Test func everyTipCarriesAnIdAndASentence() {
        for tip in Tip.all {
            #expect(!tip.id.isEmpty)
            #expect(!tip.english.isEmpty, "\(tip.id)")
            #expect(tip.arabicExample.map { !$0.isEmpty } ?? true, "\(tip.id): an absent example is nil, never empty")
        }
    }

    /// A tip's category is one a verdict counts in: a parse row's, or a kind of
    /// question's. And every one of those has a tip.
    @Test func everyCategoryAVerdictCountsInHasATipAndNoOtherDoes() {
        let categories = Set(ParseAxisRule.all.map(\.judgementCategory) + QuestionRule.all.map(\.judgementCategory))
        #expect(Set(Tip.all.map(\.category)) == categories)
        #expect(categories == Set(JudgementCategory.allCases))
    }

    /// A trigger on keys sits in a category answered with keys, and one on a
    /// typed word in the category answered by typing, so no trigger is read
    /// against an answer it can't read.
    @Test func everyTriggerReadsWhatItsCategoryIsAnsweredWith() {
        for tip in Tip.all {
            switch tip.trigger {
            case .always, .drawnInMoods, .sameLettersOtherVowels:
                break
            case .otherLetters, .divergesAtLastLetter:
                #expect(tip.category == .produce, "\(tip.id)")
            case .missed, .wanted, .pickedWrongly, .confused, .touches, .pickedOnTense, .severalRight,
                 .severalRightFewerPicked, .everyRightPickedAndMore, .wantedOnSlots:
                #expect(tip.category != .produce, "\(tip.id)")
            }
        }
        let comparesWords = Tip.all.filter { $0.trigger == .sameLettersOtherVowels }.map(\.category)
        #expect(Set(comparesWords).isSubset(of: [.derivedPick, .produce]))
    }

    // MARK: No tip after a right answer

    @Test func aRightParseCardGetsNoTip() throws {
        let card = try Samples.parseCard()
        #expect(Tip.shown(for: Self.answer(card, rows: [:], isCorrect: true)).isEmpty)
    }

    @Test func aRightChoiceOrTypedAnswerGetsNoTip() throws {
        let meaning = try Samples.fromMeaning()
        #expect(Tip.shown(for: Self.answer(meaning, .choice(picked: [.word("تُنْصَرَ")]), isCorrect: true)).isEmpty)
        let produce = try Samples.produce()
        #expect(Tip.shown(for: Self.answer(produce, .typed(text: "يَنْصُرَ", divergeAt: nil), isCorrect: true)).isEmpty)
    }

    // MARK: The two shown

    /// Wrong on Form, Tense and Who the doer can be: Form's tip, then Tense's.
    /// The doer row's tips are not shown.
    @Test func aCardWrongOnThreeRowsShowsTheFirstTwoRowsTips() throws {
        let answer = Self.answer(try Samples.parseCard(), rows: [
            .form: [.form(.iii)], .tense: [.tense(.madi)], .doer: [.pronounSlot(.p3ms)],
        ], isCorrect: false)
        #expect(Tip.shown(for: answer).map(\.id) == ["form-is-the-pattern-not-the-root", "mudari-prefix-letters"])
    }

    /// One wrong row with three tips: the first two.
    @Test func aRowWithThreeTipsShowsTwo() throws {
        let answer = Self.answer(try Samples.parseCard(), rows: [.doer: [.pronounSlot(.p3fs)]], isCorrect: false)
        let doerRow = try #require(Confusion.all(in: answer).first)
        #expect(Tip.fitting(doerRow, in: answer.question).map(\.id) == [
            "taa-serves-hiya-and-anta", "select-every-matching-pronoun", "read-both-ends-of-the-word",
        ])
        #expect(Tip.shown(for: answer).map(\.id) == ["taa-serves-hiya-and-anta", "select-every-matching-pronoun"])
    }

    /// هِيَ and هُوَ for هِيَ and أَنْتَ: as many picks as right ones, so the sheet
    /// does not ask for every matching pronoun.
    @Test func aDoerRowWithAsManyPicksAsRightOnes() throws {
        let picked: [OptionKey] = [.pronounSlot(.p3fs), .pronounSlot(.p3ms)]
        let answer = Self.answer(try Samples.parseCard(), rows: [.doer: picked], isCorrect: false)
        #expect(Tip.shown(for: answer).map(\.id) == ["taa-serves-hiya-and-anta", "read-both-ends-of-the-word"])
    }

    /// A tip is about the confusion, not the word: the same card answered two
    /// wrong ways gets different tips.
    @Test func theSameCardAnsweredTwoWrongWaysGetsDifferentTips() throws {
        let card = try Samples.parseCard()
        let she = Tip.shown(for: Self.answer(card, rows: [.doer: [.pronounSlot(.p3fs)]], isCorrect: false))
        let he = Tip.shown(for: Self.answer(card, rows: [.doer: [.pronounSlot(.p3ms)]], isCorrect: false))
        #expect(she.map(\.id) == ["taa-serves-hiya-and-anta", "select-every-matching-pronoun"])
        #expect(he.map(\.id) == ["select-every-matching-pronoun", "read-both-ends-of-the-word"])
    }

    /// The same answer always gets the same tips: no clock, no randomness.
    @Test func theTipsAreAFunctionOfTheAnswer() throws {
        let answer = Self.answer(try Samples.parseCard(), rows: [
            .tense: [.tense(.madi)], .mood: [.irabState(.mabni)], .voice: [.voice(.majhul)],
        ], isCorrect: false)
        #expect(Tip.shown(for: answer) == Tip.shown(for: answer))
        #expect(Tip.shown(for: answer).map(\.id) == ["mudari-prefix-letters", "raf-is-the-default"])
    }

    /// يَنْصُرُ for يَنْصُرَ: one ḥaraka off, the last one.
    @Test func aTypedWordWrongOnlyInItsLastVowel() throws {
        let answer = Self.answer(try Samples.produce(), .typed(text: "يَنْصُرُ", divergeAt: 3), isCorrect: false)
        #expect(Tip.shown(for: answer).map(\.id) == [
            "produce-final-haraka-is-the-irab", "produce-letters-right-vowels-wrong",
        ])
    }

    /// يَكْتُبَ for يَنْصُرَ: the wrong letters altogether.
    @Test func aTypedWordWithOtherLetters() throws {
        let answer = Self.answer(try Samples.produce(), .typed(text: "يَكْتُبَ", divergeAt: 1), isCorrect: false)
        #expect(Tip.shown(for: answer).map(\.id) == ["produce-check-the-form-first"])
    }

    /// مُسْتَخْرِج for مُسْتَخْرَج is one vowel apart; مُخْرَج is not.
    @Test func aDerivedNounPickedOneVowelApart() throws {
        let question = try Samples.derivedPick()
        let nearMiss = Self.answer(question, .choice(picked: [.word("مُسْتَخْرِج")]), isCorrect: false)
        #expect(Tip.shown(for: nearMiss).map(\.id) == ["derived-pick-one-vowel-apart", "derived-pick-prefix-first"])
        let farMiss = Self.answer(question, .choice(picked: [.word("مُخْرَج")]), isCorrect: false)
        #expect(Tip.shown(for: farMiss).map(\.id) == ["derived-pick-prefix-first"])
    }

    /// نَاصِر called an ism mafʿūl, or a maṣdar.
    @Test func aDerivedNounCalledTheWrongKind() throws {
        let question = try Samples.derivedKind()
        let maful = Self.answer(question, .choice(picked: [.derivedNounType(.ismMaful)]), isCorrect: false)
        #expect(Tip.shown(for: maful).map(\.id) == ["fail-against-maful-is-one-vowel"])
        let masdar = Self.answer(question, .choice(picked: [.derivedNounType(.masdar)]), isCorrect: false)
        #expect(Tip.shown(for: masdar).map(\.id) == ["masdar-names-the-act"])
    }

    /// "she will not be helped" answered with لَمْ تَنْصُرْ: the word drawn is manṣūb.
    @Test func aMeaningMissedOnAGovernedVerb() throws {
        let answer = Self.answer(try Samples.fromMeaning(), .choice(picked: [.word("تَنْصُرْ")]), isCorrect: false)
        #expect(Tip.shown(for: answer).map(\.id) == ["the-particle-names-the-irab", "all-four-share-the-root"])
        #expect(Tip.shown(for: answer).first?.arabicExample == "لَنْ يَكْتُبَ · لَمْ يَكْتُبْ")
    }

    // MARK: Building the answers

    /// An answer as grade() would make it, for a choice or typed sample.
    ///
    /// Used by: the tests above.
    private static func answer(_ question: Question, _ given: GivenAnswer, isCorrect: Bool) -> Answer {
        Answer(question: question, given: given, isCorrect: isCorrect, answeredAt: Date(timeIntervalSince1970: 0))
    }

    /// The parse sample answered right on every row but those in `wrong`, which
    /// are picked as given there.
    ///
    /// Used by: the parse card tests above.
    private static func answer(_ card: Question, rows wrong: [ParseAxis: [OptionKey]], isCorrect: Bool) -> Answer {
        guard case .parse(let rows) = card.response else { preconditionFailure("not a parse card") }
        let judgements = rows.map { row in
            AxisJudgement(axis: row.axis, picked: wrong[row.axis] ?? row.correctKeys, isCorrect: wrong[row.axis] == nil)
        }
        return answer(card, .parse(rows: judgements), isCorrect: isCorrect)
    }
}
