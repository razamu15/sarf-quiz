// Writes a few weeks of quiz sessions into saved history by playing real runs, dated in the past. Only in a debug build.

#if DEBUG
import Foundation
import SarfCore
import SarfQuiz

/// What one batch wrote.
///
///     sessions 39 · questions 468 · skipped 1     a session whose pool gave no question is skipped
///
/// Used by: DebugHistorySeeder, the debug section's row, MoreDebugSeedHistoryTests.
struct SeedSummary: Equatable {
    let sessions: Int
    let questions: Int
    let skippedSessions: Int
}

/// A stand-in clock a seeded run reads its dates from, set to the simulated time
/// before each read.
///
/// Used by: DebugHistorySeeder.
final class SeedClock {
    var time: Date
    init(time: Date) { self.time = time }
}

/// Fills saved history with about 40 sessions over the last 35 days. Each is a
/// real quiz run: a plan, a pool, drawn questions, answers graded by the run,
/// saved through the history service, with the run's clock set to the past.
/// The same seed and moment give the same history.
///
///     try await seeder.seed(seed: 7, now: now, progress: { done, total in … })
///     →   SeedSummary(sessions: 40, questions: 468, skippedSessions: 0)
///
/// It runs on the main actor, since the history service does, and yields after
/// every answer so the screen stays live. The pools are walked off it.
///
/// Used by: the debug section's Seed history row (through MoreModel), MoreDebugSeedHistoryTests.
@MainActor
final class DebugHistorySeeder {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService
    private let history: HistoryService
    private let playableTypes: () -> [VerbType]
    private let calendar: Calendar

    init(lexicon: LexiconService, conjugation: ConjugationService, history: HistoryService,
         playableTypes: @escaping () -> [VerbType], calendar: Calendar) {
        self.lexicon = lexicon
        self.conjugation = conjugation
        self.history = history
        self.playableTypes = playableTypes
        self.calendar = calendar
    }

    /// Plays the whole script, oldest day first. Calls `progress` with how many
    /// sessions are done and how many there are, before each.
    ///
    /// Used by: the debug section's row; MoreDebugSeedHistoryTests.
    func seed(seed: UInt64, now: Date, progress: (_ done: Int, _ total: Int) -> Void) async throws -> SeedSummary {
        var scheduleRandom = SeededRandomSource(seed: seed)
        let schedule = try SeedSchedule.make(now: now, calendar: calendar, using: &scheduleRandom)
        let counter = SetupCounter(lexicon: lexicon, conjugation: conjugation)
        let total = SeedScript.sessionCount
        var pools: [QuizPlan: WordPool] = [:]
        var sessionNumber = 0
        var summary = SeedSummary(sessions: 0, questions: 0, skippedSessions: 0)

        for day in schedule.days {
            var cursor = day.firstSittingBegins
            for sitting in day.sittings {
                var previousRun: QuizRun?
                for session in sitting.sessions {
                    progress(sessionNumber, total)
                    sessionNumber += 1
                    let sessionSeed = seed ^ (UInt64(sessionNumber) << 20)
                    let run = try await play(session, number: sessionNumber, begins: cursor, daysBack: day.daysBack,
                                             seed: sessionSeed, after: previousRun, pools: &pools, counter: counter)
                    previousRun = run
                    guard let run, let endedAt = run.endedAt else {
                        summary = SeedSummary(sessions: summary.sessions, questions: summary.questions,
                                              skippedSessions: summary.skippedSessions + 1)
                        continue
                    }
                    summary = SeedSummary(sessions: summary.sessions + 1,
                                          questions: summary.questions + run.answers.count,
                                          skippedSessions: summary.skippedSessions)
                    // The next session follows a minute or two on; the next sitting, some time after.
                    cursor = endedAt.addingTimeInterval(TimeInterval(Int.random(in: 60..<180, using: &scheduleRandom)))
                    await Task.yield()
                }
                cursor = cursor.addingTimeInterval(TimeInterval(Int.random(in: 30..<90, using: &scheduleRandom) * 60))
            }
        }
        progress(sessionNumber, total)
        return summary
    }

    /// Starts one session at `begins`, answers every question it asks until its
    /// ending, and ends it. Nil when the setup gives no question, or a follow-up has
    /// nothing before it to follow.
    ///
    /// Used by: seed(seed:now:progress:).
    private func play(_ session: SeedSession, number: Int, begins: Date, daysBack: Int, seed: UInt64,
                      after previousRun: QuizRun?, pools: inout [QuizPlan: WordPool],
                      counter: SetupCounter) async throws -> QuizRun? {
        let clock = SeedClock(time: begins)
        let starter = QuizRunStarter(makeRecorder: { [history] in HistoryRecorder(history: history) },
                                     random: SeededRandomSource(seed: seed), now: { clock.time })
        let run: QuizRun
        let ending: SeedEnding
        switch session {
        case .drill(let preset, let doerQuestionStyle):
            let plan = preset.plan(playableTypes: playableTypes())
            guard let pool = try await pool(for: plan, doerQuestionStyle: doerQuestionStyle, pools: &pools, counter: counter),
                  let started = starter.start(drawingFrom: pool, as: .preset(preset),
                                              doerQuestionStyle: doerQuestionStyle)
            else { return nil }
            run = started
            ending = .playedToTheEnd
        case .custom(let choices, let doerQuestionStyle, let customEnding):
            let plan = choices.plan(playableTypes: playableTypes())
            let sessionKind: SessionKind
            switch (plan.length, customEnding) {
            case (.fixed, _): sessionKind = .custom
            case (.endless, .stoppedAfter): sessionKind = .endless
            case (.endless, .playedToTheEnd): throw SeedError.endingDoesNotMatchLength(sessionNumber: number)
            }
            guard let pool = try await pool(for: plan, doerQuestionStyle: doerQuestionStyle, pools: &pools, counter: counter),
                  let started = starter.start(drawingFrom: pool, as: sessionKind, doerQuestionStyle: doerQuestionStyle)
            else { return nil }
            run = started
            ending = customEnding
        case .sameSetupAgain:
            guard let previousRun,
                  let started = starter.start(drawingFrom: previousRun.pool, as: .replay,
                                              doerQuestionStyle: previousRun.doerQuestionStyle)
            else { return nil }
            run = started
            ending = .playedToTheEnd
        case .drillTheMisses:
            let misses = previousRun?.answers.filter { !$0.isCorrect }.map(\.question) ?? []
            guard let previousRun, !misses.isEmpty else { return nil }
            run = QuizRun.start(asking: Array(misses.prefix(5)), from: previousRun.pool,
                                doerQuestionStyle: previousRun.doerQuestionStyle,
                                recorder: HistoryRecorder(history: history), now: { clock.time })
            ending = .playedToTheEnd
        }

        var answerer = SeedAnswerer(random: SeededRandomSource(seed: seed ^ 0xA55E), daysBack: daysBack)
        var time = begins
        while true {
            answerer.answerCurrentQuestion(of: run)
            time.addTimeInterval(answerer.secondsToAnswer(run.currentQuestion))
            clock.time = time
            run.check()
            // The student reads the verdict before going on.
            time.addTimeInterval(4)
            if case .stoppedAfter(let answers) = ending, run.answers.count >= answers { break }
            if !run.hasNext { break }
            run.advance()
            await Task.yield()
        }
        clock.time = time
        run.end(.finished)
        return run
    }

    /// The pool a plan admits, walked off the main actor the first time and kept
    /// for the rest of the batch. Nil when the setup gives no question.
    ///
    /// Used by: play(_:number:begins:daysBack:seed:after:pools:counter:), for a drill and a custom session.
    private func pool(for plan: QuizPlan, doerQuestionStyle: DoerQuestionStyle, pools: inout [QuizPlan: WordPool],
                      counter: SetupCounter) async throws -> WordPool? {
        if let pool = pools[plan] { return pool }
        // The seeded run is handed its style as it is; the count only walks the pool.
        let choice: DoerQuestionChoice
        switch doerQuestionStyle {
        case .pronoun:            choice = .pronoun
        case .genderPersonNumber: choice = .genderPersonNumber
        }
        let counted = try await counter.recount(plan, doerQuestionChoice: choice)
        if counted.isEmpty { return nil }
        pools[plan] = counted.pool
        return counted.pool
    }
}
#endif
