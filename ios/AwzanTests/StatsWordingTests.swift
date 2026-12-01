// The stats segment's words: the most common mistakes, the lines left-out answers get, why Drill these now is off, and the scope's segments.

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
                         questionsRead: Int = 1) throws -> StatsModel.Figures {
        let snapshot = StatsSnapshot(verdictRows: [], questionCount: 0, sessionStarts: [],
                                     latestMistakes: ConfusionPairs(pairCounts: mistakes, unreadableQuestionCount: unreadable),
                                     mistakeQuestionsRead: questionsRead, calendar: try LocalClock.calendar(LocalClock.utc),
                                     readAt: now)
        return StatsModel.Figures(snapshot: snapshot, weakSpotsCountFrom: nil, lexicon: try LexiconService.load())
    }

    private func made(_ pair: ConfusionPair, _ count: Int) -> ConfusionPairCount {
        ConfusionPairCount(confusionPair: pair, count: count, lastMadeAt: now)
    }

    // MARK: The most common mistakes

    /// Each answer is named as a miss sentence names it: a voice by its name, a
    /// tense with its translation, a set of pronouns in the glossary's order.
    @Test func aMistakeSaysWhatWasPickedAndWhatItWas() throws {
        let lines = try figures(mistakes: [
            made(.keys(category: .voice, picked: [.voice(.malum)], wanted: [.voice(.majhul)]), 9),
            made(.keys(category: .doer, picked: [.pronounSlot(.p3fs)],
                       wanted: [.pronounSlot(.p2ms), .pronounSlot(.p3fs)]), 4),
            made(.keys(category: .tense, picked: [.tense(.mudari)], wanted: [.tense(.madi)]), 3),
        ]).mistakeLines
        #expect(lines.map(\.phrases) == [
            [.plain("Voice: picked "), .term("maʿrūf"), .plain(", was "), .term("majhūl")],
            [.plain("Doer: picked "), .term("she"), .plain(", was "), .term("she"), .plain(" and "), .term("you (m)")],
            [.plain("Tense: picked "), .term("present (muḍāriʿ)"), .plain(", was "), .term("past (māḍī)")],
        ])
        #expect(lines.map(\.count) == ["9×", "4×", "3×"])
    }

    /// A typed mistake shows both words in the Arabic face.
    @Test func aTypedMistakeShowsBothWords() throws {
        let lines = try figures(mistakes: [
            made(.typed(category: .produce, text: "يَنْصُرُ", acceptedWord: "يَنْصُرَ"), 2),
        ]).mistakeLines
        #expect(lines.map(\.phrases) == [[.plain("Write: wrote "), .word("يَنْصُرُ"), .plain(", was "), .word("يَنْصُرَ")]])
    }

    /// Three picks are listed with commas, then "and".
    @Test func aSetOfThreeIsListedAsASentenceListsThem() throws {
        let lines = try figures(mistakes: [
            made(.keys(category: .mood, picked: [.irabState(.raf), .irabState(.mabni), .irabState(.nasb)],
                       wanted: [.irabState(.jazm)]), 1),
        ]).mistakeLines
        #expect(lines.first?.phrases == [
            .plain("Iʿrāb: picked "), .term("marfūʿ"), .plain(", "), .term("manṣūb"), .plain(" and "),
            .term("mabnī — no iʿrāb"), .plain(", was "), .term("majzūm"),
        ])
    }

    /// Five at most, most often first, as the read ordered them.
    @Test func atMostFiveMistakesAreListed() throws {
        let mistakes = Tense.allCases.flatMap { picked in
            Tense.allCases.filter { $0 != picked }.map { wanted in
                made(.keys(category: .tense, picked: [.tense(picked)], wanted: [.tense(wanted)]), 1)
            }
        }
        #expect(mistakes.count == 6)
        #expect(try figures(mistakes: mistakes).mistakeLines.count == 5)
    }

    @Test func noMistakeIsALineOfWords() throws {
        let figures = try figures(mistakes: [])
        #expect(figures.mistakeLines.isEmpty)
        #expect(figures.mistakesEmptyLine == "No mistakes on record yet.")
        #expect(figures.mistakesUnreadableLine == nil)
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
        #expect(StatsWording.weakSpotLabel(JudgementCategoryInForm(judgementCategory: .mood, form: .ii)) == "Iʿrāb · Form II")
        #expect(StatsWording.rightOutOf(Accuracy(correct: 12, answered: 31)) == "12 of 31 right")
    }

    /// One segment per quiz type, by the glossary's short name and read out by its full one, and no "All".
    @Test func theScopeHasOneSegmentPerQuizType() {
        let segments = StatsModel.Figures.scopeSegments
        #expect(segments.map(\.value) == QuizType.allCases)
        #expect(segments.map(\.english) == ["Parse", "Write", "Derived", "Meaning"])
        #expect(segments.map(\.spokenName) == ["Parse the word", "Write the word", "Derived nouns", "Match the meaning"])
    }

    @Test func eachGroupHasItsHeading() {
        #expect(BreakdownDimension.allCases.map(StatsModel.Figures.heading) == [
            "By question", "By form", "By verb type", "By voice", "By tense", "By iʿrāb", "By pronoun", "By bāb",
            "Weakest verbs",
        ])
    }

    @Test func aWeekIsNamedByTheDayItStarts() throws {
        let calendar = try LocalClock.calendar(LocalClock.utc)
        let firstOfNovember = try LocalClock.time(LocalClock.utc, 11, 1, 0, 0)
        #expect(StatsWording.weekLabel(firstOfNovember, namesMonth: true, calendar: calendar) == "1 Nov")
        #expect(StatsWording.weekLabel(firstOfNovember, namesMonth: false, calendar: calendar) == "1")
    }

    /// Eight weeks name the month under the first bar and where a month starts.
    @Test func theWeekBarsNameEachMonthOnce() async throws {
        let history = try HandBuiltHistory()
        let now = HistoryContainer.answeredAt
        try history.saveSession(.custom, startedAt: now, answers: [.one(.produce, true, at: now)])
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        guard case .bars(let weeks, _) = try rig.figures().weekPanel else {
            Issue.record("no week bars")
            return
        }
        // Weeks from Sunday, read on Wednesday 4 Nov 2026: 13 Sep, 20, 27, 4 Oct, 11, 18, 25, 1 Nov.
        #expect(weeks.map { $0.label.contains(" ") } == [true, false, false, true, false, false, false, true])
        #expect(weeks.map(\.label).dropFirst() == ["20", "27", "4 Oct", "11", "18", "25", "1 Nov"])
    }

    // MARK: Why Drill these now is off

    @Test func eachReasonADrillIsOffIsWorded() {
        let formVII = JudgementCategoryInForm(judgementCategory: .form, form: .vii)
        let voiceVII = JudgementCategoryInForm(judgementCategory: .voice, form: .vii)
        let tenseIX = JudgementCategoryInForm(judgementCategory: .tense, form: .ix)
        #expect(StatsModel.WorstSpotDrill.canStart.explanation(drilling: voiceVII) == nil)
        #expect(StatsModel.WorstSpotDrill.starting.explanation(drilling: voiceVII) == nil)
        #expect(StatsModel.WorstSpotDrill.cannotDrill(.needsAnotherForm).explanation(drilling: formVII)
                == "No other form has been mixed up with Form VII yet, so it can't be drilled yet.")
        #expect(StatsModel.WorstSpotDrill.cannotDrill(.noWordInForm).explanation(drilling: tenseIX)
                == "None of the verbs you can drill are in Form IX.")
        let retired = RetiredRule(judgementCategory: .voice, reason: .fewerThanTwoAnswers("only one voice reachable"))
        #expect(StatsModel.WorstSpotDrill.cannotDrill(.categoryRetired(retired)).explanation(drilling: voiceVII)
                == "Voice can't be drilled in Form VII: only one voice reachable.")
        #expect(StatsModel.WorstSpotDrill.gaveNoQuestion.explanation(drilling: voiceVII)
                == "This drill could not make a question.")
    }
}
