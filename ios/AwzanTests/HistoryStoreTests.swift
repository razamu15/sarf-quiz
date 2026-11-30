// The three saved records in a store: a parse card's five rows share one answer, a raw-value column can be queried, and deleting cascades.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Saved history in a store")
struct HistoryStoreTests {
    /// The bytes stand in for an encoded `Answer`: the records never read them.
    ///
    /// Used by: saveOneParseCard, aParseCardIsOneAnswerAndFiveRows.
    private let answerBytes = Data(#"{"an":"encoded answer"}"#.utf8)

    /// One Practice session holding one parse card of تَنْصُرُ: one saved answer, and a
    /// verdict row per axis, the doer row wrong.
    ///
    /// Used by: every test below.
    private func saveOneParseCard(in context: ModelContext) throws -> SavedSession {
        let session = SavedSession(sessionKind: .custom,
                                   plan: try JSONEncoder().encode(HistoryContainer.practicePlan()),
                                   startedAt: HistoryContainer.answeredAt)
        context.insert(session)
        let answer = SavedAnswer(answer: answerBytes, answeredAt: HistoryContainer.answeredAt)
        context.insert(answer)
        session.savedAnswers.append(answer)
        let spec = try HistoryContainer.presentActiveShe()
        for axis in ParseAxisRule.all.map(\.axis) {
            let verdict = SavedVerdict(wordSpec: spec, quizType: .identify, judgementCategory: JudgementCategory(axis),
                                       isCorrect: axis != .doer, answeredAt: HistoryContainer.answeredAt)
            context.insert(verdict)
            answer.savedVerdicts.append(verdict)
        }
        try context.save()
        return session
    }

    /// One parse card with five axes writes five rows, all pointing at one saved answer.
    @Test func aParseCardIsOneAnswerAndFiveRows() throws {
        let container = try HistoryContainer.inMemory()
        let context = container.mainContext
        let session = try saveOneParseCard(in: context)

        let answers = try context.fetch(FetchDescriptor<SavedAnswer>())
        #expect(answers.count == 1)
        let answer = try #require(answers.first)
        #expect(answer.answer == answerBytes)
        #expect(answer.answeredAt == HistoryContainer.answeredAt)
        #expect(answer.savedSession?.persistentModelID == session.persistentModelID)

        let verdicts = try context.fetch(FetchDescriptor<SavedVerdict>())
        #expect(Set(verdicts.map(\.judgementCategory)) == ["form", "tense", "mood", "voice", "doer"])
        #expect(verdicts.allSatisfy { $0.savedAnswer?.persistentModelID == answer.persistentModelID })
    }

    /// Every column a stat filters by is a plain string a predicate can compare.
    @Test func aColumnIsQueriedByItsRawValue() throws {
        let container = try HistoryContainer.inMemory()
        let context = container.mainContext
        _ = try saveOneParseCard(in: context)
        context.insert(SavedSession(sessionKind: .preset(.salim),
                                    plan: try JSONEncoder().encode(HistoryContainer.soundVerbsPlan()),
                                    startedAt: HistoryContainer.answeredAt))
        try context.save()

        let doer = JudgementCategory.doer.rawValue
        let wrongDoerRows = FetchDescriptor<SavedVerdict>(
            predicate: #Predicate { $0.judgementCategory == doer && !$0.isCorrect })
        #expect(try context.fetchCount(wrongDoerRows) == 1)

        let present = Tense.mudari.rawValue
        let presentRows = FetchDescriptor<SavedVerdict>(predicate: #Predicate { $0.tense == present })
        #expect(try context.fetchCount(presentRows) == 5)

        let drills = DrillPreset.allCases.map(\.rawValue)
        let drillSessions = FetchDescriptor<SavedSession>(predicate: #Predicate { drills.contains($0.sessionKind) })
        #expect(try context.fetch(drillSessions).map(\.sessionKind) == ["salim"])
    }

    /// Deleting a session deletes its answer and all five rows, and nothing of another session.
    @Test func deletingASessionDeletesItsAnswersAndEveryRow() throws {
        let container = try HistoryContainer.inMemory()
        let context = container.mainContext
        let deleted = try saveOneParseCard(in: context)
        _ = try saveOneParseCard(in: context)

        context.delete(deleted)
        try context.save()

        #expect(try context.fetchCount(FetchDescriptor<SavedSession>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<SavedAnswer>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<SavedVerdict>()) == 5)
    }

    /// Deleting an answer deletes its rows and leaves its session.
    @Test func deletingAnAnswerDeletesItsRowsOnly() throws {
        let container = try HistoryContainer.inMemory()
        let context = container.mainContext
        let session = try saveOneParseCard(in: context)

        context.delete(try #require(session.savedAnswers.first))
        try context.save()

        #expect(try context.fetchCount(FetchDescriptor<SavedSession>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<SavedAnswer>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<SavedVerdict>()) == 0)
    }
}
