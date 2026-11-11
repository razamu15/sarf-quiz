// The history writer in an in-memory store: a session is saved with its first answer, each answer at once with a row per verdict, and Delete my history removes everything.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("The history writer")
struct HistoryServiceTests {
    private let container: ModelContainer
    private let history: HistoryService
    private let answeredAt = HistoryContainer.answeredAt

    init() throws {
        container = try HistoryContainer.inMemory()
        history = HistoryService(context: container.mainContext)
    }

    /// How many sessions, answers and rows are saved, in that order, read through a
    /// context of its own, as the app would read them after a relaunch.
    ///
    /// Used by: every test below.
    private func savedCounts() throws -> [Int] {
        let fresh = ModelContext(container)
        return [try fresh.fetchCount(FetchDescriptor<SavedSession>()),
                try fresh.fetchCount(FetchDescriptor<SavedAnswer>()),
                try fresh.fetchCount(FetchDescriptor<SavedVerdict>())]
    }

    /// Every saved row, read through a context of its own.
    ///
    /// Used by: the row tests below.
    private func savedVerdicts() throws -> [SavedVerdict] {
        try ModelContext(container).fetch(FetchDescriptor<SavedVerdict>())
    }

    // MARK: Opening

    /// A session that has only been opened is not saved, and keeps what started it and its plan.
    @Test func anOpenedSessionIsNotSavedYet() throws {
        let plan = HistoryContainer.soundVerbsPlan()
        let session = try history.openSession(.preset(.salim), plan: plan, startedAt: answeredAt)

        #expect(try savedCounts() == [0, 0, 0])
        #expect(session.sessionKind == "salim")
        #expect(session.startedAt == answeredAt)
        #expect(session.endedAt == nil)
        let restored = try QuizPlan.restore(from: session.plan, playableTypes: VerbType.allCases)
        #expect(restored.plan == plan)
        #expect(restored.dropped.isEmpty)
    }

    // MARK: Recording

    /// The first answer saves the session with it: one session, one answer, a row per parse row.
    @Test func theFirstAnswerSavesTheSessionWithIt() throws {
        let session = try history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
        try history.record(try SampleAnswers.parseAnswer(at: answeredAt), in: session)

        #expect(try savedCounts() == [1, 1, 5])
        let saved = try #require(try ModelContext(container).fetch(FetchDescriptor<SavedSession>()).first)
        #expect(saved.sessionKind == "custom")
        #expect(saved.savedAnswers.count == 1)
        #expect(saved.savedAnswers.first?.answeredAt == answeredAt)
        #expect(saved.savedAnswers.first?.savedVerdicts.count == 5)
    }

    /// smoke.mjs: one parse card writes one history row per axis.
    @Test func oneParseCardWritesOneRowPerAxis() throws {
        let session = try history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
        try history.record(try SampleAnswers.parseAnswer(at: answeredAt), in: session)
        #expect(try savedVerdicts().count == ParseAxis.allCases.count)
    }

    /// smoke.mjs: each row is filed under its own axis, not under the card. A row
    /// has no place of its own, so they are compared in case order; the card's order is
    /// in the saved answer.
    @Test func eachRowIsFiledUnderItsOwnAxis() throws {
        let session = try history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
        try history.record(try SampleAnswers.parseAnswer(at: answeredAt), in: session)
        let categories = try savedVerdicts().map(\.judgementCategory)
        #expect(categories.sorted() == ["doer", "form", "mood", "tense", "voice"])
        #expect(!categories.contains(QuestionCategory.parse.rawValue))
    }

    /// smoke.mjs: each row carries its own correctness, not the card's verdict.
    @Test func eachRowCarriesItsOwnVerdict() throws {
        let session = try history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
        try history.record(try SampleAnswers.parseAnswer(wrong: [.doer], at: answeredAt), in: session)
        let verdicts = try savedVerdicts()
        #expect(verdicts.filter(\.isCorrect).count == ParseAxis.allCases.count - 1)
        #expect(verdicts.filter { !$0.isCorrect }.map(\.judgementCategory) == ["doer"])
    }

    /// smoke.mjs: every row still carries the word's columns the stats group by.
    @Test func everyRowCarriesTheWordsColumns() throws {
        let session = try history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
        try history.record(try SampleAnswers.parseAnswer(at: answeredAt), in: session)
        let verdicts = try savedVerdicts()
        #expect(verdicts.count == ParseAxis.allCases.count)
        for verdict in verdicts {
            #expect(verdict.rootKey == "نصر")
            #expect(verdict.quizType == "identify")
            #expect([verdict.form, verdict.verbType, verdict.bab, verdict.tense, verdict.voice, verdict.mood,
                     verdict.slot] == ["I", "salim", "au", "mudari", "malum", "raf", "3fs"])
            #expect(verdict.derivedNounType == nil)
            #expect(verdict.answeredAt == answeredAt)
        }
    }

    /// A question judged as a whole is one row, filed under its own category, with the answer's verdict.
    @Test func aWholeQuestionIsOneRow() throws {
        let session = try history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
        try history.record(try SampleAnswers.whichNounAnswer(isCorrect: false, at: answeredAt), in: session)

        let verdicts = try savedVerdicts()
        #expect(verdicts.count == 1)
        let verdict = try #require(verdicts.first)
        #expect(verdict.judgementCategory == "derivedKind")
        #expect(verdict.isCorrect == false)
        #expect(verdict.quizType == "derived")
        #expect(verdict.derivedNounType == "ismMaful")
        #expect(verdict.form == "X")
        #expect(verdict.bab == nil)
        #expect(verdict.slot == nil)
    }

    /// A written word is one row, under produce, right when the answer is.
    @Test func aWrittenWordIsOneRow() throws {
        let session = try history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
        try history.record(try SampleAnswers.produceAnswer(isCorrect: true, at: answeredAt), in: session)

        let verdicts = try savedVerdicts()
        #expect(verdicts.count == 1)
        let verdict = try #require(verdicts.first)
        #expect(verdict.judgementCategory == "produce")
        #expect(verdict.isCorrect == true)
        #expect(verdict.quizType == "produce")
        #expect(verdict.mood == "nasb")
        #expect(verdict.slot == "3ms")
    }

    /// Later answers join the same session, each with its own rows.
    @Test func laterAnswersJoinTheSameSession() throws {
        let session = try history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
        try history.record(try SampleAnswers.parseAnswer(at: answeredAt), in: session)
        try history.record(try SampleAnswers.produceAnswer(isCorrect: false, at: answeredAt + 30), in: session)
        try history.record(try SampleAnswers.whichNounAnswer(isCorrect: true, at: answeredAt + 60), in: session)

        #expect(try savedCounts() == [1, 3, 7])
        #expect(session.savedAnswers.map { $0.savedVerdicts.count }.sorted() == [1, 1, 5])
    }

    /// The saved bytes are the whole answer, and read back as it was given.
    @Test func theAnswerIsSavedWhole() throws {
        let answer = try SampleAnswers.parseAnswer(at: answeredAt)
        let session = try history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
        try history.record(answer, in: session)

        let saved = try #require(try ModelContext(container).fetch(FetchDescriptor<SavedAnswer>()).first)
        #expect(try JSONDecoder().decode(Answer.self, from: saved.answer) == answer)
    }

    // MARK: Closing

    /// Closing a session that has answers keeps when it ended.
    @Test func closingASessionKeepsWhenItEnded() throws {
        let session = try history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
        try history.record(try SampleAnswers.parseAnswer(at: answeredAt), in: session)
        try history.closeSession(session, endedAt: answeredAt + 600)

        let saved = try #require(try ModelContext(container).fetch(FetchDescriptor<SavedSession>()).first)
        #expect(saved.endedAt == answeredAt + 600)
    }

    /// A session the app was closed in keeps its answers, and no end.
    @Test func aSessionNeverClosedKeepsItsAnswers() throws {
        let session = try history.openSession(.endless, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
        try history.record(try SampleAnswers.parseAnswer(at: answeredAt), in: session)
        try history.record(try SampleAnswers.parseAnswer(wrong: [], at: answeredAt + 30), in: session)

        #expect(try savedCounts() == [1, 2, 10])
        let saved = try #require(try ModelContext(container).fetch(FetchDescriptor<SavedSession>()).first)
        #expect(saved.endedAt == nil)
    }

    /// A session closed before any answer is not kept.
    @Test func aSessionWithNoAnswersIsNotKept() throws {
        let session = try history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
        try history.closeSession(session, endedAt: answeredAt + 600)

        #expect(try savedCounts() == [0, 0, 0])
        #expect(session.endedAt == nil)
    }

    // MARK: Deleting

    /// Delete my history removes every session, answer and row, even a row that lost its answer.
    @Test func deletingHistoryRemovesEveryRecord() throws {
        for kind in [SessionKind.preset(.salim), .custom] {
            let session = try history.openSession(kind, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
            try history.record(try SampleAnswers.parseAnswer(at: answeredAt), in: session)
            try history.record(try SampleAnswers.produceAnswer(isCorrect: true, at: answeredAt), in: session)
        }
        let strayRow = SavedVerdict(wordSpec: try HistoryContainer.presentActiveShe(), quizType: .identify,
                                    judgementCategory: .form, isCorrect: true, answeredAt: answeredAt)
        container.mainContext.insert(strayRow)
        try container.mainContext.save()
        #expect(try savedCounts() == [2, 4, 13])

        try history.deleteAllHistory()
        #expect(try savedCounts() == [0, 0, 0])
    }

    /// Delete my history removes an answer that lost its session, which no session's cascade reaches.
    @Test func deletingHistoryRemovesAnAnswerWithNoSession() throws {
        let session = try history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
        try history.record(try SampleAnswers.parseAnswer(at: answeredAt), in: session)
        let strayAnswer = SavedAnswer(answer: try JSONEncoder().encode(try SampleAnswers.parseAnswer(at: answeredAt)),
                                      answeredAt: answeredAt)
        container.mainContext.insert(strayAnswer)
        try container.mainContext.save()
        #expect(try savedCounts() == [1, 2, 5])

        try history.deleteAllHistory()
        #expect(try savedCounts() == [0, 0, 0])
    }

    /// A delete whose save fails changes nothing: the service's context still counts
    /// every record, so no read after it says the history is gone. The store is
    /// written, then opened again with saving turned off, so the delete's save throws.
    @Test func aFailedDeleteIsUndoneInItsContext() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "HistoryServiceTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "history.store")
        let schema = Schema(versionedSchema: HistorySchemaV1.self)
        do {
            let writable = try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema, url: url))
            let writer = HistoryService(context: writable.mainContext)
            let session = try writer.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
            try writer.record(try SampleAnswers.parseAnswer(at: answeredAt), in: session)
        }
        let readOnly = try ModelContainer(
            for: schema, configurations: ModelConfiguration(schema: schema, url: url, allowsSave: false))
        let context = readOnly.mainContext
        let counts = { [try context.fetchCount(FetchDescriptor<SavedSession>()),
                        try context.fetchCount(FetchDescriptor<SavedAnswer>()),
                        try context.fetchCount(FetchDescriptor<SavedVerdict>())] }
        let before = try counts()
        #expect(before[1] == 1)

        #expect(throws: (any Error).self) { try HistoryService(context: context).deleteAllHistory() }
        let after = try counts()
        #expect(after == before)
    }

    /// After a delete, the next session is saved as the first one was.
    @Test func historyIsKeptAgainAfterADelete() throws {
        let first = try history.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: answeredAt)
        try history.record(try SampleAnswers.parseAnswer(at: answeredAt), in: first)
        try history.deleteAllHistory()

        let next = try history.openSession(.replay, plan: HistoryContainer.practicePlan(), startedAt: answeredAt + 60)
        try history.record(try SampleAnswers.parseAnswer(at: answeredAt + 90), in: next)
        #expect(try savedCounts() == [1, 1, 5])
    }
}

