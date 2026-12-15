// The history recorder hooked to a quiz run: each answer saved as it is given, a session with none never saved, the two replays saved as theirs, and a failed save that leaves the run going on.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// 21:30:00 UTC on 4 Nov 2026, when every run's clock starts.
private let nineThirty = Date(timeIntervalSince1970: 1_793_827_800)

/// A clock that reads a minute later each time it is read, from `nineThirty`. A
/// run reads it as it starts, at each check and as it ends, so every date differs
/// and two runs on one clock come one after the other.
///
/// Used by: HistoryRecorderTests.
private func minuteClock() -> () -> Date {
    var reads = 0.0
    return {
        defer { reads += 1 }
        return nineThirty.addingTimeInterval(reads * 60)
    }
}

/// Answers the parse card on screen: every row right, or the first row wrong
/// and the rest right.
///
///     right: true     form I · tense present · … · doer [she, you (m)]   ✓
///     right: false    form X · tense present · … · doer [she, you (m)]   ✕
///
/// Used by: HistoryRecorderTests.
@MainActor
private func answerCard(of run: QuizRun, right: Bool) throws {
    guard case .parse(let rows) = run.currentQuestion.response else {
        Issue.record("a Practice run of Break down the word asked a \(run.currentQuestion.category) question")
        return
    }
    for (index, row) in rows.enumerated() {
        if index == 0 && !right {
            let wrong = try #require(row.options.first { !$0.isCorrect }, "the \(row.axis) row has no wrong chip")
            run.pick(wrong.key, in: row.axis)
        } else {
            for key in row.correctKeys { run.pick(key, in: row.axis) }
        }
    }
    run.check()
}

/// Each verdict of an answer as `category ✓` or `category ✕`, sorted: a saved row
/// has no order of its own.
///
/// Used by: HistoryRecorderTests.
private func verdictLines(of answer: Answer) -> [String] {
    answer.verdicts.map { "\($0.category.rawValue) \($0.isCorrect ? "✓" : "✕")" }.sorted()
}

/// Each row saved for an answer as `category ✓` or `category ✕`, sorted.
///
/// Used by: HistoryRecorderTests.
private func verdictLines(of savedAnswer: SavedAnswer) -> [String] {
    savedAnswer.savedVerdicts.map { "\($0.judgementCategory) \($0.isCorrect ? "✓" : "✕")" }.sorted()
}

@MainActor
@Suite("The history recorder")
struct HistoryRecorderTests {
    private let container: ModelContainer
    private let history: HistoryService
    private let now = minuteClock()

    /// The words of a Practice setup: Break down the word, ten questions, over sound
    /// verbs in Forms I and X, both voices.
    private let pool: WordPool

    init() throws {
        container = try HistoryContainer.inMemory()
        history = HistoryService(context: container.mainContext)
        pool = WordPool(plan: HistoryContainer.practicePlan(), lexicon: try LexiconService.load(),
                        conjugation: try ConjugationService.load())
    }

    /// A run drawn from `pool` with a seeded source and this suite's clock, telling
    /// a recorder of its own that saves through `history`.
    ///
    /// Used by: the tests below.
    private func drawnRun(_ sessionKind: SessionKind, from pool: WordPool, seed: UInt64,
                          history: HistoryService) throws -> QuizRun {
        try #require(QuizRun.start(drawingFrom: pool, as: sessionKind, recorder: HistoryRecorder(history: history),
                                   random: SeededRandomSource(seed: seed), now: now))
    }

    /// Answers every card of a set-length run, right and wrong by turns from the first, then ends it.
    ///
    /// Used by: the tests below.
    private func playToTheEnd(_ run: QuizRun) throws {
        while true {
            try answerCard(of: run, right: run.answers.count.isMultiple(of: 2))
            guard run.hasNext else { break }
            run.advance()
        }
        run.end(.finished)
    }

    /// How many sessions, answers and rows `container` holds, in that order, read
    /// through a context of its own, as the app would read them after a relaunch.
    ///
    /// Used by: the tests below.
    private func savedCounts(in container: ModelContainer) throws -> [Int] {
        let fresh = ModelContext(container)
        return [try fresh.fetchCount(FetchDescriptor<SavedSession>()),
                try fresh.fetchCount(FetchDescriptor<SavedAnswer>()),
                try fresh.fetchCount(FetchDescriptor<SavedVerdict>())]
    }

    /// Every saved session, in the order they started, read through a context of its own.
    ///
    /// Used by: the tests below.
    private func savedSessions() throws -> [SavedSession] {
        try ModelContext(container).fetch(FetchDescriptor<SavedSession>(sortBy: [SortDescriptor(\.startedAt)]))
    }

    /// A saved session's answers read back, in the order they were given.
    ///
    /// Used by: the tests below.
    private func answersReadBack(from session: SavedSession) -> [Answer] {
        session.savedAnswers.sorted { $0.answeredAt < $1.answeredAt }.compactMap { savedAnswer in
            switch savedAnswer.read() {
            case .readable(let answer):
                return answer
            case .unreadable(let answeredAt):
                Issue.record("the answer saved at \(answeredAt) didn't read back")
                return nil
            }
        }
    }

    // MARK: A run played through

    /// Each answer is saved the moment it is checked, with its rows; a run that is never ended keeps them,
    /// with no end.
    @Test func eachAnswerIsSavedAsItIsGiven() throws {
        let run = try drawnRun(.custom, from: pool, seed: 1, history: history)
        #expect(try savedCounts(in: container) == [0, 0, 0])

        try answerCard(of: run, right: true)
        let firstRows = run.answers[0].verdicts.count
        #expect(try savedCounts(in: container) == [1, 1, firstRows])

        run.advance()
        try answerCard(of: run, right: false)
        #expect(try savedCounts(in: container) == [1, 2, firstRows + run.answers[1].verdicts.count])

        // Never ended, as when the app is killed mid-run.
        let session = try #require(try savedSessions().first)
        #expect(session.endedAt == nil)
        #expect(answersReadBack(from: session) == run.answers)
    }

    /// A seeded Practice run of ten, played to the end, saves its session, each of its ten answers whole,
    /// and each answer's rows with their verdicts.
    @Test func aSeededRunSavesItsSessionEveryAnswerAndItsRows() throws {
        let run = try drawnRun(.custom, from: pool, seed: 1, history: history)
        try playToTheEnd(run)
        #expect(run.questions.count == 10)
        #expect(run.score.correct == 5)
        #expect(run.score.answered == 10)

        let sessions = try savedSessions()
        #expect(sessions.count == 1)
        let session = try #require(sessions.first)
        #expect(session.sessionKind == "custom")
        #expect(session.startedAt == nineThirty)
        #expect(session.endedAt == nineThirty.addingTimeInterval(11 * 60))
        #expect(try QuizPlan.restore(from: session.plan, playableTypes: VerbType.allCases).plan == run.plan)

        #expect(answersReadBack(from: session) == run.answers)
        let savedAnswers = session.savedAnswers.sorted { $0.answeredAt < $1.answeredAt }
        #expect(savedAnswers.map(verdictLines(of:)) == run.answers.map(verdictLines(of:)))
        let rowCount = run.answers.map(\.verdicts.count).reduce(0, +)
        // Four rows a card: marfūʿ is the plan's one mood, so no card asks the mood row.
        #expect(rowCount == 40)
        #expect(try savedCounts(in: container) == [1, 10, rowCount])
    }

    /// A run ended before its first answer saves nothing: no session, no answer, no row.
    @Test func aRunEndedWithNoAnswersSavesNothing() throws {
        let run = try drawnRun(.custom, from: pool, seed: 1, history: history)
        run.end(.finished)
        #expect(run.endedAt != nil)
        #expect(try savedCounts(in: container) == [0, 0, 0])
    }

    // MARK: The two replays

    /// Same setup again is saved as replay, with the plan of the run it repeats, as a session of its own.
    @Test func sameSetupAgainIsSavedAsReplay() throws {
        let first = try drawnRun(.custom, from: pool, seed: 1, history: history)
        try answerCard(of: first, right: true)
        first.advance()
        try answerCard(of: first, right: false)
        first.end(.finished)

        let replay = try drawnRun(.replay, from: first.pool, seed: 2, history: history)
        try answerCard(of: replay, right: true)
        replay.end(.finished)

        let sessions = try savedSessions()
        #expect(sessions.map(\.sessionKind) == ["custom", "replay"])
        #expect(sessions.map(\.savedAnswers.count) == [2, 1])
        let replayed = try #require(sessions.last)
        #expect(try QuizPlan.restore(from: replayed.plan, playableTypes: VerbType.allCases).plan == first.plan)
        #expect(answersReadBack(from: replayed) == replay.answers)
    }

    /// Drill these again is saved as drillTheMisses, with the plan of the run whose misses it asks, and
    /// saves each miss asked again.
    @Test func drillTheseAgainIsSavedAsDrillTheMisses() throws {
        let first = try drawnRun(.custom, from: pool, seed: 1, history: history)
        try answerCard(of: first, right: false)
        first.advance()
        try answerCard(of: first, right: true)
        first.advance()
        try answerCard(of: first, right: false)
        first.end(.finished)
        let misses = first.answers.filter { !$0.isCorrect }.map(\.question)
        #expect(misses.count == 2)

        let drill = QuizRun.start(asking: misses, from: first.pool, recorder: HistoryRecorder(history: history),
                                  now: now)
        try answerCard(of: drill, right: true)
        drill.advance()
        try answerCard(of: drill, right: true)
        drill.end(.finished)

        let sessions = try savedSessions()
        #expect(sessions.map(\.sessionKind) == ["custom", "drillTheMisses"])
        #expect(sessions.map(\.savedAnswers.count) == [3, 2])
        let drilled = try #require(sessions.last)
        #expect(try QuizPlan.restore(from: drilled.plan, playableTypes: VerbType.allCases).plan == first.plan)
        #expect(answersReadBack(from: drilled).map(\.question) == misses)
    }

    // MARK: A save that fails

    /// In a store that refuses every save, a run is still played to its end: every answer is graded and
    /// kept on the run, and it ends. Nothing is saved, and nothing is rolled back: the service's context
    /// still holds all of it, its session's end included, for a later save to try again.
    @Test func aSaveThatFailsLeavesTheRunGoingOn() throws {
        let readOnly = try ReadOnlyHistory.make()
        let context = readOnly.container.mainContext
        let run = try drawnRun(.custom, from: pool, seed: 1, history: HistoryService(context: context))
        try playToTheEnd(run)

        #expect(run.answers.count == 10)
        #expect(run.score.correct == 5)
        #expect(run.score.answered == 10)
        #expect(run.endedAt == nineThirty.addingTimeInterval(11 * 60))
        #expect(try savedCounts(in: readOnly.container) == [0, 0, 0])
        // Nothing rolled back: the session, its ten answers and their forty rows wait in the context.
        #expect(context.insertedModelsArray.count == 1 + 10 + 40)
        // The session's end was set after the failed answers, so it waits there too.
        #expect(context.insertedModelsArray.compactMap { $0 as? SavedSession }.map(\.endedAt) == [run.endedAt])
        try readOnly.remove()
    }
}
