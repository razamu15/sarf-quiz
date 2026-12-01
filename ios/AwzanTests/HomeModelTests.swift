// Home's model over an in-memory store: nothing read before Home is shown, "No drills yet" with no history, the numbers and the last drill after a session, and a failed read leaving only its own figure out.

import Foundation
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Home's model")
struct HomeModelTests {
    private let rig: HomeRig
    private var history: HandBuiltHistory { rig.history }
    /// The day every answer below is given, and the models' clock.
    private let today = HomeRig.today

    init() throws {
        rig = try HomeRig()
    }

    private struct StoreFailure: Error {}

    private func reads() throws -> HomeStatsReads {
        try rig.reads()
    }

    /// A model over these reads whose drills have no playable type, so no words are walked.
    private func model(_ reads: HomeStatsReads) -> HomeModel {
        rig.model(reads: reads)
    }

    /// A Weak verbs drill of five parse cards, the doer row wrong on the first.
    private func saveWeakVerbsDrill() throws {
        try history.saveSession(.preset(.mutall), startedAt: today, answers: [
            .parseCard(at: today, wrong: [.doer]), .parseCard(at: today + 20), .parseCard(at: today + 40),
            .parseCard(at: today + 60), .parseCard(at: today + 80),
        ])
    }

    // MARK: Before and without history

    @Test func nothingIsReadBeforeHomeIsShown() throws {
        let model = model(try reads())
        #expect(model.historyStats == nil)
        #expect(model.heroDrill == nil)
        #expect(model.quote == nil)
        #expect(model.otherDrills.isEmpty)
    }

    /// An empty store: No drills yet, Sound verbs in front, the other two under it.
    @Test func anEmptyStoreHasNoDrillsYet() throws {
        let model = model(try reads())
        model.refresh()
        #expect(model.historyStats == .noHistory)
        #expect(model.heroDrill == .noDrillYet)
        #expect(model.heroDrill?.drillPreset == .salim)
        #expect(model.otherDrills == [.mutall, .mazeed])
        #expect(HomeQuote.bundled.prefix(2).contains(try #require(model.quote)))
    }

    // MARK: After a session

    /// Five cards of five rows: one day, 5 questions this week over 25 rows, 24 right, no question at 20 answers yet.
    @Test func aSessionShowsItsNumbersAndPutsItsDrillInFront() throws {
        try saveWeakVerbsDrill()
        let model = model(try reads())
        model.refresh()
        #expect(model.historyStats == .numbers(dayStreak: .read(1), questionsThisWeek: .read(5),
                                               accuracy: .read(Accuracy(correct: 24, answered: 25)),
                                               weakest: .read(nil)))
        #expect(model.heroDrill == .lastPlayed(.mutall))
        #expect(model.otherDrills == [.salim, .mazeed])
    }

    /// Answers saved after Home was shown appear when it refreshes, as after a quiz cover closes.
    @Test func refreshReadsAgain() throws {
        let model = model(try reads())
        model.refresh()
        try saveWeakVerbsDrill()
        #expect(model.historyStats == .noHistory)
        model.refresh()
        #expect(model.heroDrill == .lastPlayed(.mutall))
        #expect(model.historyStats == .numbers(dayStreak: .read(1), questionsThisWeek: .read(5),
                                               accuracy: .read(Accuracy(correct: 24, answered: 25)),
                                               weakest: .read(nil)))
    }

    /// Write the word is named at its 20th answer, not its 19th; the drill's rows have five each.
    @Test func theWeakestQuestionNeedsTwentyAnswers() throws {
        try saveWeakVerbsDrill()
        try history.saveTally(.produce, correct: 11, wrong: 8, at: today)
        let model = model(try reads())
        model.refresh()
        #expect(model.historyStats == .numbers(dayStreak: .read(1), questionsThisWeek: .read(24),
                                               accuracy: .read(Accuracy(correct: 35, answered: 44)),
                                               weakest: .read(nil)))
        try history.saveTally(.produce, correct: 1, wrong: 0, at: today)
        model.refresh()
        let produce = CategoryAccuracy(judgementCategory: .produce, accuracy: Accuracy(correct: 12, answered: 20))
        #expect(model.historyStats == .numbers(dayStreak: .read(1), questionsThisWeek: .read(25),
                                               accuracy: .read(Accuracy(correct: 36, answered: 45)),
                                               weakest: .read(produce)))
    }

    // MARK: A failed read

    /// The streak's read fails: only the streak is left out, never shown as 0.
    @Test func aFailedReadLeavesOnlyItsFigureOut() throws {
        try saveWeakVerbsDrill()
        var reads = try reads()
        reads.dayStreak = { _ in throw StoreFailure() }
        let model = model(reads)
        model.refresh()
        #expect(model.historyStats == .numbers(dayStreak: .failed, questionsThisWeek: .read(5),
                                               accuracy: .read(Accuracy(correct: 24, answered: 25)),
                                               weakest: .read(nil)))
        #expect(model.heroDrill == .lastPlayed(.mutall))
    }

    /// With the accuracy unread, an empty store can't say "No drills yet": the numbers show, accuracy left out.
    @Test func aFailedAccuracyIsNotNoHistory() throws {
        var reads = try reads()
        reads.overallAccuracy = { throw StoreFailure() }
        let model = model(reads)
        model.refresh()
        #expect(model.historyStats == .numbers(dayStreak: .read(0), questionsThisWeek: .read(0),
                                               accuracy: .failed, weakest: .read(nil)))
    }

    /// Every read fails: three figures and the weakest left out, and Sound verbs in front, claiming no first run.
    @Test func everyReadFailing() throws {
        try saveWeakVerbsDrill()
        var reads = try reads()
        reads.dayStreak = { _ in throw StoreFailure() }
        reads.questionsThisWeek = { _ in throw StoreFailure() }
        reads.overallAccuracy = { throw StoreFailure() }
        reads.weakestCategory = { _ in throw StoreFailure() }
        reads.lastDrillPreset = { throw StoreFailure() }
        let model = model(reads)
        model.refresh()
        #expect(model.historyStats == .numbers(dayStreak: .failed, questionsThisWeek: .failed,
                                               accuracy: .failed, weakest: .failed))
        #expect(model.heroDrill == .lastDrillUnread)
        #expect(model.heroDrill?.drillPreset == .salim)
    }
}
