// The stats segment's words: the mistake cards, the lines left-out answers get, and why Drill these now is off.

import Foundation
import SarfCore
@testable import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Stats wording")
struct StatsWordingTests {
    private let now = HistoryContainer.answeredAt

    /// Figures over no row, with these mistakes, read from `questionsRead` questions.
    ///
    /// Used by: the mistake tests below.
    private func figures(mistakes: [ConfusionPairCount], unreadable: Int = 0,
                         questionsRead: Int = 1, countedFrom: Date? = nil) throws -> StatsModel.Figures {
        let snapshot = StatsSnapshot(verdictRows: [], questionCount: 0, sessionStarts: [],
                                     latestMistakeReadings: [], calendar: try LocalClock.calendar(LocalClock.utc))
        let none = StatsModel.Figures(snapshot: snapshot, countedFrom: nil)
        return StatsModel.Figures(copying: none, countedFrom: countedFrom, weakSpots: none.weakSpots, map: none.map,
                                  doerBySlot: none.doerBySlot,
                                  mistakes: ConfusionPairs(pairCounts: mistakes, unreadableQuestionCount: unreadable),
                                  mistakeQuestionsRead: questionsRead)
    }

    /// A mistake made `count` times, last on `example`, or on يَنْصُرُ with no word shown and no tip.
    ///
    /// Used by: the mistake tests below.
    private func made(_ pair: ConfusionPair, _ count: Int, example: MistakeExample? = nil) throws -> ConfusionPairCount {
        ConfusionPairCount(confusionPair: pair, count: count, lastMadeAt: now,
                           latestExample: try example ?? MistakeExample(wordSpec: SampleWords.wrote(.ii), shownWord: nil, tip: nil))
    }

    // MARK: The most common mistakes

    /// Each side is named as a miss sentence names it: a voice by its name, a tense
    /// with its translation, a set of pronouns in the glossary's order. Beside how
    /// often, out of every mistake of its kind.
    @Test func aMistakeCardSaysWhatWasSaidAndWhatItWas() throws {
        let cards = try figures(mistakes: [
            made(.keys(category: .voice, picked: [.voice(.malum)], wanted: [.voice(.majhul)]), 9),
            made(.keys(category: .doer, picked: [.pronounSlot(.p3fs)],
                       wanted: [.pronounSlot(.p2ms), .pronounSlot(.p3fs)]), 4),
            made(.keys(category: .tense, picked: [.tense(.mudari)], wanted: [.tense(.madi)]), 3),
            made(.keys(category: .doer, picked: [.pronounSlot(.p3ms)], wanted: [.pronounSlot(.p3mp)]), 2),
        ]).mistakeCards(doerRowName: .pronoun).map(\.content)
        #expect(cards.map(\.category) == ["Voice", "Pronoun", "Tense", "Pronoun"])
        #expect(cards.map(\.said) == [.terms("maʿrūf"), .terms("she"), .terms("present (muḍāriʿ)"), .terms("he")])
        #expect(cards.map(\.was) == [.terms("majhūl"), .terms("she and you (m)"), .terms("past (māḍī)"), .terms("they (m, 3+)")])
        #expect(cards.map(\.count) == ["9×", "4×", "3×", "2×"])
        #expect(cards.map(\.share) == ["of 9 voice mistakes", "of 6 pronoun mistakes", "of 3 tense mistakes",
                                       "of 6 pronoun mistakes"])
        #expect(cards[0].spoken == "Voice: said maʿrūf, was majhūl. 9 times, of 9 voice mistakes.")
    }

    /// A doer mistake is named by the word the setting gives the doer's row, in the card, its
    /// count line and what VoiceOver reads.
    @Test func aDoerMistakeTakesTheRowName() throws {
        let cards = try figures(mistakes: [
            made(.keys(category: .doer, picked: [.pronounSlot(.p3ms)], wanted: [.pronounSlot(.p3mp)]), 2),
        ]).mistakeCards(doerRowName: .subject).map(\.content)
        #expect(cards.map(\.category) == ["Subject"])
        #expect(cards.map(\.share) == ["of 2 subject mistakes"])
        #expect(cards[0].spoken == "Subject: said he, was they (m, 3+). 2 times, of 2 subject mistakes.")
    }

    /// A typed mistake shows both words in Arabic; with no word on its card it shows no example.
    @Test func aTypedMistakeShowsBothWords() throws {
        let card = try #require(try figures(mistakes: [
            made(.typed(category: .produce, text: "يَنْصُرُ", acceptedWord: "يَنْصُرَ"), 2),
        ]).mistakeCards(doerRowName: .pronoun).first?.content)
        #expect(card.said == .arabic("يَنْصُرُ") && card.was == .arabic("يَنْصُرَ"))
        #expect(card.example == nil && card.tip == nil)
    }

    /// The word a mistake was last made on, with where it sits in the table.
    @Test func aMistakeShowsTheWordItWasMadeOn() throws {
        let example = MistakeExample(wordSpec: try HistoryContainer.presentActiveShe(), shownWord: "تَنْصُرُ", tip: nil)
        let card = try #require(try figures(mistakes: [
            made(.keys(category: .doer, picked: [.pronounSlot(.p3fs)], wanted: [.pronounSlot(.p2ms), .pronounSlot(.p3fs)]),
                 1, example: example),
        ]).mistakeCards(doerRowName: .pronoun).first?.content)
        #expect(card.example == MistakeCard.Example(word: "تَنْصُرُ", whereFrom: "Form I · muḍāriʿ · هِيَ"))
    }

    /// Three picks are listed with commas, then "and".
    @Test func aSetOfThreeIsListedAsASentenceListsThem() throws {
        let card = try #require(try figures(mistakes: [
            made(.keys(category: .mood, picked: [.irabState(.raf), .irabState(.mabni), .irabState(.nasb)],
                       wanted: [.irabState(.jazm)]), 1),
        ]).mistakeCards(doerRowName: .pronoun).first?.content)
        #expect(card.category == "Iʿrāb")
        #expect(card.said == .terms("marfūʿ, manṣūb and mabnī — no iʿrāb"))
        #expect(card.was == .terms("majzūm"))
    }

    /// Twelve at most, most often first, as the read ordered them.
    @Test func atMostTwelveMistakesAreListed() throws {
        let slots = PronounSlot.allCases
        let mistakes = try slots.indices.map { index in
            try made(.keys(category: .doer, picked: [.pronounSlot(slots[index])],
                           wanted: [.pronounSlot(slots[(index + 1) % slots.count])]), 1)
        }
        #expect(mistakes.count == 14)
        #expect(try figures(mistakes: mistakes).mistakeCards(doerRowName: .pronoun).count == StatsModel.mistakeCount)
    }

    @Test func noMistakeIsALineOfWords() throws {
        let figures = try figures(mistakes: [])
        #expect(figures.mistakeCards(doerRowName: .pronoun).isEmpty)
        #expect(figures.mistakesEmptyLine == "No mistakes on record yet.")
        #expect(figures.mistakesUnreadableLine == nil)
    }

    /// After a reset, "on record" would be wrong: the mistakes are there, only not counted.
    @Test func noMistakeSinceAResetSaysSo() throws {
        let figures = try figures(mistakes: [], countedFrom: now)
        #expect(figures.mistakesEmptyLine == "No mistakes since the reset.")
        let mistake = try made(.keys(category: .voice, picked: [.voice(.malum)], wanted: [.voice(.majhul)]), 1)
        #expect(try self.figures(mistakes: [mistake], countedFrom: now).mistakesEmptyLine == nil)
    }

    @Test func theResetWordsSayItClearsMistakesToo() {
        #expect(StatsWording.resetMistakesAndWeakSpots == "Reset mistakes and weak spots")
        #expect(StatsWording.resetQuestion == "Reset mistakes and weak spots?")
        #expect(StatsWording.resetExplanation == "No questions are deleted, and your totals stay. "
                + "Common mistakes, weak spots and pronouns will count only the answers you give from now on.")
    }

    @Test func unreadableQuestionsAreALine() throws {
        #expect(try figures(mistakes: [], unreadable: 1).mistakesUnreadableLine
                == "1 question from an older version isn't counted here.")
        #expect(try figures(mistakes: [], unreadable: 1_204).mistakesUnreadableLine
                == "1,204 questions from an older version aren't counted here.")
    }

    /// The window is named only when the read reached its limit.
    @Test func theWindowIsNamedOnlyAtTheLimit() throws {
        #expect(try figures(mistakes: [], questionsRead: 12).mistakesWindowLine == nil)
        #expect(try figures(mistakes: [], questionsRead: StatsSnapshot.mistakeQuestionLimit).mistakesWindowLine
                == "Counted over your latest 500 questions with a mistake.")
    }

    // MARK: Lines and labels

    @Test func answersLeftOutAreALine() {
        #expect(StatsWording.unknownValueLine(1) == "1 answer from an older version isn't shown.")
        #expect(StatsWording.unknownValueLine(3) == "3 answers from an older version aren't shown.")
    }

    @Test func aWeakSpotIsNamedByItsRowAndForm() {
        #expect(StatsWording.weakSpotLabel(JudgementCategoryInForm(judgementCategory: .mood, form: .ii),
                                           doerRowName: .pronoun) == "Iʿrāb · Form II")
        #expect(StatsWording.rightOutOf(Accuracy(correct: 12, answered: 31)) == "12 of 31 right")
    }

    /// The pronoun chart's heading follows the word; its subtitle stays.
    @Test func thePronounChartsHeadingTakesTheRowName() {
        #expect(DoerRowName.allCases.map(StatsWording.pronounHeading) == ["By pronoun", "By subject"])
        #expect(StatsWording.pronounHeadingDetail == "% right, by pronoun")
    }

    @Test func aDoerWeakSpotIsNamedByTheRowName() {
        let doerVII = JudgementCategoryInForm(judgementCategory: .doer, form: .vii)
        #expect(StatsWording.weakSpotLabel(doerVII, doerRowName: .pronoun) == "Pronoun · Form VII")
        #expect(StatsWording.weakSpotLabel(doerVII, doerRowName: .subject) == "Subject · Form VII")
        #expect(StatsWording.mapCellSpoken(doerVII, accuracy: Accuracy(correct: 3, answered: 4), doerRowName: .subject)
                == "Subject in Form VII: only 4 answers")
        let retired = RetiredRule(judgementCategory: .doer, reason: .fewerThanTwoAnswers("only one pronoun reachable"))
        #expect(StatsModel.WorstSpotDrill.cannotDrill(.categoryRetired(retired))
            .explanation(drilling: doerVII, doerRowName: .subject)
                == "Subject can't be drilled in Form VII: only one pronoun reachable.")
    }

    // MARK: Why Drill these now is off

    @Test func eachReasonADrillIsOffIsWorded() {
        let formVII = JudgementCategoryInForm(judgementCategory: .form, form: .vii)
        let voiceVII = JudgementCategoryInForm(judgementCategory: .voice, form: .vii)
        let tenseIX = JudgementCategoryInForm(judgementCategory: .tense, form: .ix)
        #expect(StatsModel.WorstSpotDrill.canStart.explanation(drilling: voiceVII, doerRowName: .pronoun) == nil)
        #expect(StatsModel.WorstSpotDrill.starting.explanation(drilling: voiceVII, doerRowName: .pronoun) == nil)
        #expect(StatsModel.WorstSpotDrill.cannotDrill(.needsAnotherForm).explanation(drilling: formVII, doerRowName: .pronoun)
                == "No other form has been mixed up with Form VII yet, so it can't be drilled yet.")
        #expect(StatsModel.WorstSpotDrill.cannotDrill(.noWordInForm).explanation(drilling: tenseIX, doerRowName: .pronoun)
                == "None of the verbs you can drill are in Form IX.")
        let retired = RetiredRule(judgementCategory: .voice, reason: .fewerThanTwoAnswers("only one voice reachable"))
        #expect(StatsModel.WorstSpotDrill.cannotDrill(.categoryRetired(retired)).explanation(drilling: voiceVII, doerRowName: .pronoun)
                == "Voice can't be drilled in Form VII: only one voice reachable.")
        #expect(StatsModel.WorstSpotDrill.gaveNoQuestion.explanation(drilling: voiceVII, doerRowName: .pronoun)
                == "This drill could not make a question.")
    }
}
