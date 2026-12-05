// The History screens over a seeded store: every session the debug seeder writes opens, and every one of its answers shows, as a list row and as its own screen.

#if DEBUG
import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import SwiftUI
import Testing
@testable import Awzan

@MainActor
@Suite("History over a seeded store")
struct HistorySmokeTests {
    /// 2026-11-30 14:00:00 UTC, the seeder tests' own moment.
    private let now = Date(timeIntervalSince1970: 1_796_047_200)

    /// Forty real sessions written by the seeder: each opens, reads every page of
    /// its questions, and every answer builds its question screen, Full table
    /// peek, tips and diff without a stop. Each session's questions are drawn as a
    /// list, and one question of each kind is drawn whole.
    @Test func everySeededSessionOpensAndEveryAnswerShows() async throws {
        let container = try HistoryContainer.inMemory()
        let (lexicon, conjugation) = try HistoryRig.bundled.get()
        let playable = lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false), conjugation: conjugation)
        let utc = try LocalClock.calendar(LocalClock.utc)
        let seeder = DebugHistorySeeder(lexicon: lexicon, conjugation: conjugation,
                                        history: HistoryService(context: container.mainContext),
                                        playableTypes: { playable }, calendar: utc)
        let seeded = try await seeder.seed(seed: 7, now: now, progress: { _, _ in })

        let rig = HistoryRig(browser: HistoryBrowser(context: container.mainContext), calendar: utc, now: now,
                             playableTypes: playable, fullTables: HistoryFullTables(lexicon: lexicon, conjugation: conjugation, labelling: ParadigmGridLabelling(personLabels: .right, language: .arabicOverEnglish, genderMark: .text)))
        let list = rig.listModel()
        list.reload()
        while case .sessions(_, .mayFollow) = list.content { list.readOlder() }
        guard case .sessions(let days, .endOfHistory) = list.content else {
            Issue.record("the seeded list did not read to its end: \(list.content)")
            return
        }
        let rows = days.flatMap(\.rows)
        #expect(rows.count == seeded.sessions)

        var answersShown = 0
        var drawnWhole: Set<String> = []
        for row in rows {
            let session = list.makeSessionModel(row.sessionID)
            session.open()
            guard case .read = session.opening else {
                Issue.record("a seeded session didn't open: \(session.opening)")
                continue
            }
            while session.laterQuestions == .mayFollow { session.readLaterQuestions() }
            #expect(session.laterQuestions == .endOfSession)
            answersShown += session.questions.count
            for question in session.questions {
                guard case .readable(let readable) = question else {
                    Issue.record("a seeded answer was unreadable")
                    continue
                }
                let model = session.questionModel(for: readable.question)
                if case .drawable(let chart) = model.fullTable { _ = rig.fullTables.peek(chart) }
                let kind = "\(readable.question.answer.question.category) \(model.isCorrect)"
                if drawnWhole.insert(kind).inserted {
                    let screen = try RenderedView(HistoryQuestionContent(model: model) { _ in }
                        .frame(width: 390).background(Midad.ground))
                    let drewWords = screen.contains(Midad.ink)
                    #expect(drewWords, "the \(kind) question drew no words")
                }
            }
            _ = try RenderedView(HistoryQuestionListSection(questions: session.questions) { _ in }
                .frame(width: 390).background(Midad.ground))
            await session.wordsFound()
            #expect(session.sameSetupAgain.isEnabled, "a seeded session's setup has words now")
        }
        #expect(answersShown == seeded.questions)
    }
}
#endif
