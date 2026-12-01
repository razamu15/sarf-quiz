// The debug Seed history lever: a batch of real sessions over the last weeks, written through the history service.

#if DEBUG
import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Seed history")
struct MoreDebugSeedHistoryTests {
    /// 2026-11-30 14:00:00 UTC.
    private let now = Date(timeIntervalSince1970: 1_796_047_200)
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    /// A store in memory, and a seeder writing to it through the history service.
    private func makeSeeder() throws -> (container: ModelContainer, history: HistoryService, seeder: DebugHistorySeeder) {
        let container = try HistoryContainer.inMemory()
        let history = HistoryService(context: container.mainContext)
        let lexicon = try LexiconService.load()
        let conjugation = try ConjugationService.load()
        let playable = lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false), conjugation: conjugation)
        let seeder = DebugHistorySeeder(lexicon: lexicon, conjugation: conjugation, history: history,
                                        playableTypes: { playable }, calendar: calendar)
        return (container, history, seeder)
    }

    /// One batch into a new store.
    private func seededStore(seed: UInt64 = 7) async throws
        -> (container: ModelContainer, history: HistoryService, summary: SeedSummary) {
        let (container, history, seeder) = try makeSeeder()
        let summary = try await seeder.seed(seed: seed, now: now, progress: { _, _ in })
        return (container, history, summary)
    }

    private func sessions(in container: ModelContainer) throws -> [SavedSession] {
        try ModelContext(container).fetch(FetchDescriptor<SavedSession>(sortBy: [SortDescriptor(\.startedAt)]))
    }

    private func verdicts(in container: ModelContainer) throws -> [SavedVerdict] {
        try ModelContext(container).fetch(FetchDescriptor<SavedVerdict>())
    }

    // MARK: What a batch writes

    /// Forty sessions, on many different days of the last 35, with gaps, and each of the last three days.
    @Test func aBatchSpreadsSessionsOverTheLastWeeksWithGaps() async throws {
        let (container, _, summary) = try await seededStore()
        let saved = try sessions(in: container)
        #expect(summary.sessions + summary.skippedSessions == 40)
        #expect(saved.count == summary.sessions)
        #expect(saved.count >= 36)

        let days = Set(saved.map { calendar.startOfDay(for: $0.startedAt) })
        let today = calendar.startOfDay(for: now)
        #expect(days.count >= 15 && days.count <= 28)
        for daysBack in 1...3 {
            let day = try #require(calendar.date(byAdding: .day, value: -daysBack, to: today))
            #expect(days.contains(day), "no session \(daysBack) days back")
        }
        let earliest = try #require(calendar.date(byAdding: .day, value: -35, to: today))
        #expect(saved.allSatisfy { $0.startedAt >= earliest })
        // Nothing is in the future, and every session ended after it began.
        #expect(saved.allSatisfy { ($0.endedAt ?? .distantFuture) <= now })
        #expect(saved.allSatisfy { $0.startedAt < ($0.endedAt ?? .distantPast) })
        // Some day in the span has none.
        let calendarDays = (0..<35).compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
        #expect(calendarDays.contains { !days.contains($0) })

        let stats = StatsService(context: container.mainContext, calendar: calendar)
        #expect(try stats.dayStreak(asOf: now) >= 3)
        #expect(try stats.storedQuestionCount() == summary.questions)
        #expect(summary.questions > 300)
    }

    /// The mix: every session kind, all four quiz types, both doer styles' rows, one endless session
    /// stopped at 30 answers, one quit at 2.
    @Test func aBatchMixesKindsQuizTypesAndDoerStyles() async throws {
        let (container, _, _) = try await seededStore()
        let saved = try sessions(in: container)
        let kinds = Set(saved.map(\.sessionKind))
        #expect(kinds == ["salim", "mutall", "mazeed", "custom", "endless", "replay", "drillTheMisses"])

        let rows = try verdicts(in: container)
        #expect(Set(rows.map(\.quizType)) == ["identify", "produce", "derived", "fromMeaning"])
        let categories = Set(rows.map(\.judgementCategory))
        #expect(categories.isSuperset(of: ["doer", "gender", "person", "number", "form", "tense", "mood", "voice"]))
        #expect(categories.isSuperset(of: ["produce", "fromMeaning", "derivedPick", "derivedKind", "derivedForm"]))

        let endless = try #require(saved.first { $0.sessionKind == "endless" })
        #expect(endless.savedAnswers.count == 30)
        #expect(saved.contains { $0.sessionKind == "custom" && $0.savedAnswers.count == 2 })
        #expect(saved.filter { ["salim", "mutall", "mazeed"].contains($0.sessionKind) }
            .allSatisfy { $0.savedAnswers.count == 5 })
    }

    /// Answers are right and wrong: about three right in four, with the voice row and Form VII worse.
    @Test func answersAreMixedAndWorseOnVoiceAndFormVII() async throws {
        let (container, _, _) = try await seededStore()
        let rows = try verdicts(in: container)
        func share(_ rows: [SavedVerdict]) -> Double {
            Double(rows.filter(\.isCorrect).count) / Double(rows.count)
        }
        let overall = share(rows)
        #expect(overall > 0.6 && overall < 0.88, "overall \(overall)")
        let voiceRows = rows.filter { $0.judgementCategory == "voice" }
        let formVIIRows = rows.filter { $0.form == "VII" }
        #expect(voiceRows.count >= 30)
        #expect(formVIIRows.count >= 30)
        #expect(share(voiceRows) < overall - 0.1, "voice \(share(voiceRows)) against \(overall)")
        #expect(share(formVIIRows) < overall - 0.1, "Form VII \(share(formVIIRows)) against \(overall)")
        // Some typed answers are wrong by one ḥaraka, so their word is as long as the right one.
        let typedWrong = try ModelContext(container).fetch(FetchDescriptor<SavedAnswer>()).compactMap { saved -> Answer? in
            guard case .readable(let answer) = saved.read(), !answer.isCorrect else { return nil }
            return answer.question.category == .produce ? answer : nil
        }
        #expect(!typedWrong.isEmpty)
        for answer in typedWrong {
            guard case .typed(let text, let divergeAt) = answer.given,
                  case .typed(let accepted) = answer.question.response else {
                Issue.record("a produce answer that isn't typed")
                continue
            }
            #expect(divergeAt != nil)
            #expect(text.unicodeScalars.count == accepted.unicodeScalars.count)
        }
    }

    /// Every saved answer reads back, so each was a real graded answer.
    @Test func everySavedAnswerReadsBack() async throws {
        let (container, _, _) = try await seededStore()
        let answers = try ModelContext(container).fetch(FetchDescriptor<SavedAnswer>())
        #expect(!answers.isEmpty)
        for answer in answers {
            if case .unreadable(let answeredAt) = answer.read() { Issue.record("unreadable answer at \(answeredAt)") }
        }
    }

    // MARK: Determinism

    private func fingerprint(of container: ModelContainer) throws -> [String] {
        try sessions(in: container).map { session in
            // Sorted keys, so two encodings of one answer are the same text.
            let encoder = JSONEncoder()
            encoder.outputFormatting = .sortedKeys
            let answers = session.savedAnswers.sorted { $0.answeredAt < $1.answeredAt }.map { saved in
                (try? encoder.encode(saved.read().answer)).map { String(decoding: $0, as: UTF8.self) } ?? "?"
            }
            return "\(session.sessionKind) \(session.startedAt.timeIntervalSince1970) "
                + "\(session.endedAt?.timeIntervalSince1970 ?? 0) \(answers.joined())"
        }
    }

    /// The same seed and moment write the same history; another seed does not.
    @Test func aFixedSeedGivesTheSameHistory() async throws {
        let first = try fingerprint(of: try await seededStore(seed: 7).container)
        let second = try fingerprint(of: try await seededStore(seed: 7).container)
        let other = try fingerprint(of: try await seededStore(seed: 8).container)
        #expect(!first.isEmpty)
        #expect(first == second)
        #expect(first != other)
    }

    /// A second tap adds a second batch.
    @Test func aSecondBatchAddsToTheFirst() async throws {
        let (container, _, seeder) = try makeSeeder()
        let one = try await seeder.seed(seed: 7, now: now, progress: { _, _ in })
        let two = try await seeder.seed(seed: 8, now: now, progress: { _, _ in })
        #expect(try sessions(in: container).count == one.sessions + two.sessions)
    }

    // MARK: Delete my history, and the writer

    /// Delete my history removes every session, answer and row a batch wrote.
    @Test func deleteMyHistoryRemovesTheWholeBatch() async throws {
        let (container, history, _) = try await seededStore()
        let stats = StatsService(context: container.mainContext, calendar: calendar)
        let moreHistory = MoreHistoryModel(countStoredQuestions: stats.storedQuestionCount,
                                           deleteAllHistory: history.deleteAllHistory)
        guard case .stored = moreHistory.storedHistory else {
            Issue.record("a batch left nothing stored")
            return
        }
        moreHistory.askToDelete()
        moreHistory.confirmDelete()
        #expect(moreHistory.storedHistory == .nothingStored)
        let fresh = ModelContext(container)
        #expect(try fresh.fetchCount(FetchDescriptor<SavedSession>()) == 0)
        #expect(try fresh.fetchCount(FetchDescriptor<SavedAnswer>()) == 0)
        #expect(try fresh.fetchCount(FetchDescriptor<SavedVerdict>()) == 0)
    }

    // MARK: The schedule and the row

    /// Just after midnight today has no room, so it has no sitting and the last three days still do.
    @Test func justAfterMidnightTodayHasNoSittingButYesterdayDoes() throws {
        let midnightPlus = calendar.startOfDay(for: now).addingTimeInterval(5 * 60)
        var random = SeededRandomSource(seed: 1)
        let schedule = try SeedSchedule.make(now: midnightPlus, calendar: calendar, using: &random)
        #expect(!schedule.days.contains { $0.daysBack == 0 })
        #expect([1, 2, 3].allSatisfy { daysBack in schedule.days.contains { $0.daysBack == daysBack } })
        #expect(schedule.days.flatMap(\.sittings).count == SeedScript.otherSittings.count + 1)
    }

    /// The row says where the batch is.
    @Test func theRowSaysWhereTheBatchIs() {
        #expect(SeedHistoryState.idle.subtitle.hasPrefix("Adds about 40 sessions"))
        #expect(SeedHistoryState.running(done: 12, of: 40).subtitle == "Adding sessions, 12 of 40")
        #expect(SeedHistoryState.finished(SeedSummary(sessions: 40, questions: 468, skippedSessions: 0)).subtitle
            == "Added 40 sessions and 468 questions. Each tap adds another batch.")
        #expect(SeedHistoryState.running(done: 1, of: 40).isRunning)
        #expect(!SeedHistoryState.idle.isRunning)
    }
}

private extension SavedAnswerReading {
    /// The answer, when it was readable.
    var answer: Answer? {
        switch self {
        case .readable(let answer): answer
        case .unreadable: nil
        }
    }
}
#endif
