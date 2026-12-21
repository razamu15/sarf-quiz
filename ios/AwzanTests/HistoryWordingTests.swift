// How History words a session: its title by kind, its score, its day and time, how long it ran, its setup and what the setup lost.

import Foundation
import SarfCore
// DroppedChoice's init is SarfQuiz's own: a restore makes it.
@testable import SarfQuiz
import Testing
@testable import Awzan

@Suite("History's words")
struct HistoryWordingTests {
    /// Every kind is named as Results' setup label names it; a kind this version
    /// doesn't have is named as unknown, never as the nearest one.
    @Test func eachKindIsNamedAndAnUnknownOneIsNotGuessed() {
        #expect(HistoryWording.title(of: .known(.preset(.salim))) == "Sound verbs")
        #expect(HistoryWording.title(of: .known(.preset(.mazeed))) == DrillPreset.mazeed.term.english)
        #expect(HistoryWording.title(of: .known(.coveredMix)) == "What you’ve covered")
        #expect(HistoryWording.title(of: .known(.custom)) == "Custom setup")
        #expect(HistoryWording.title(of: .known(.endless)) == "Endless")
        #expect(HistoryWording.title(of: .known(.replay)) == "Same setup again")
        #expect(HistoryWording.title(of: .known(.drillTheMisses)) == "Your misses again")
        #expect(HistoryWording.title(of: .known(.drillTheWeakSpot)) == "Weak spot drill")
        #expect(HistoryWording.title(of: .unknown(rawValue: "classic")) == HistoryCopy.unknownSessionKind)
    }

    /// The score counts questions; the quiz type is the glossary's, or says it can't be read.
    @Test func aScoreAndAQuizType() {
        #expect(HistoryWording.score(QuizScore(correct: 4, answered: 5)) == "4 of 5")
        #expect(HistoryWording.quizTypeLabel(.success(.identify)) == "Break down the word")
        #expect(HistoryWording.quizTypeLabel(.failure(.unreadable)) == HistoryCopy.quizTypeUnreadable)
        #expect(HistoryWording.quizTypeLabel(.failure(.unknownQuizType("guess"))) == HistoryCopy.quizTypeUnreadable)
    }

    /// Days are read in the list's calendar: 23:30 in New York is the day before,
    /// though it is already the 4th in UTC.
    @Test func aDayIsTheLocalDay() throws {
        let newYork = try LocalClock.calendar(LocalClock.newYork)
        let now = try LocalClock.time(LocalClock.newYork, 11, 4, 12, 0)
        #expect(HistoryWording.dayHeading(try LocalClock.time(LocalClock.newYork, 11, 4, 0, 30), now: now,
                                          calendar: newYork) == "Today")
        #expect(HistoryWording.dayHeading(try LocalClock.time(LocalClock.newYork, 11, 3, 23, 30), now: now,
                                          calendar: newYork) == "Yesterday")
        #expect(HistoryWording.dayHeading(try LocalClock.time(LocalClock.newYork, 10, 30, 9, 0), now: now,
                                          calendar: newYork) == "Friday 30 October")
        let lastYear = try #require(newYork.date(from: DateComponents(year: 2025, month: 12, day: 31, hour: 9)))
        #expect(HistoryWording.dayHeading(lastYear, now: now, calendar: newYork) == "Wednesday 31 December 2025")
        #expect(HistoryWording.time(try LocalClock.time(LocalClock.newYork, 11, 3, 23, 30), calendar: newYork) == "23:30")
        #expect(HistoryWording.time(try LocalClock.time(LocalClock.newYork, 11, 4, 9, 5), calendar: newYork) == "09:05")
    }

    /// A duration only when the session has an end, and never a negative one.
    @Test func aDurationOnlyWithAnEnd() {
        let start = HistoryContainer.answeredAt
        #expect(HistoryWording.duration(from: start, to: nil) == nil)
        #expect(HistoryWording.duration(from: start, to: start + 40) == "under a minute")
        #expect(HistoryWording.duration(from: start, to: start + 260) == "4 min")
        #expect(HistoryWording.duration(from: start, to: start + 65 * 60) == "1 h 5 min")
        #expect(HistoryWording.duration(from: start, to: start + 120 * 60) == "2 h")
        #expect(HistoryWording.duration(from: start, to: start - 60) == nil)
    }

    /// Every axis of the plan in its glossary name; Iʿrāb only with the muḍāriʿ;
    /// verb types by their group.
    @Test func aSetupOnOneLine() {
        #expect(HistoryWording.setupLine(of: HistoryContainer.soundVerbsPlan())
                == "Break down the word · māḍī, muḍāriʿ · maʿrūf · marfūʿ · Form I · Sound, Doubled · 5 questions")
        let command = QuizPlan(quizType: .produce, tenses: [.amr], voices: [.malum], moods: [.raf],
                               forms: [.ii, .x], verbTypes: [.ajwafWaw, .ajwafYa], derivedNounTypes: Set(DerivedNounType.allCases), length: .endless)
        #expect(HistoryWording.setupLine(of: command) == "Write the word · amr · maʿrūf · Forms II, X · Hollow · endless")
    }

    /// A Derived nouns plan keeps its tenses, voices and moods, but they choose no
    /// word, so the line leaves them out.
    @Test func aDerivedNounsSetupShowsOnlyWhatChoosesItsWords() {
        let derived = QuizPlan(quizType: .derived, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                               forms: [.i, .v, .vi], verbTypes: [.ajwafWaw, .naqisYa], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        #expect(HistoryWording.setupLine(of: derived) == "Derived nouns · Forms I, V, VI · Hollow, Defective · 10 questions")
    }

    /// What a restore left out, each named once: a verb type held back by its
    /// group, any other by its saved name.
    @Test func whatTheSetupLost() {
        #expect(HistoryWording.leftOutLine([]) == nil)
        #expect(HistoryWording.leftOutLine([DroppedChoice(axis: .verbType, value: "salim")])
                == "Left out now: Sound verbs.")
        #expect(HistoryWording.leftOutLine([
            DroppedChoice(axis: .verbType, value: "naqis_mixed"),
            DroppedChoice(axis: .form, value: "xi"),
            DroppedChoice(axis: .verbType, value: "naqis_mixed"),
        ]) == "Left out now: verb type “naqis_mixed”, form “xi”.")
    }
}
