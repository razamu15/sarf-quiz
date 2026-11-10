// A tab opens a quiz through the app model: a pool that gives nothing puts nothing up, and a run that does goes up on the cover, saving each answer to history.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards, and a store
/// of history in memory.
@MainActor
final class AppModelOpenQuizTests {
    private let storageName = "AppModelOpenQuizTests-\(UUID().uuidString)"
    private let app: AppModel

    init() throws {
        app = try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                                historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    /// A plan of no verb types walks to a pool with no words: the start gives nothing, openQuiz answers
    /// false, and no cover goes up.
    @Test func aPoolThatGivesNothingPutsNothingUp() {
        let plan = QuizPlan(quizType: .produce, tenses: [.madi], voices: [.malum], moods: [.raf],
                            forms: [.i], verbTypes: [], length: .fixed(5))
        let pool = WordPool(plan: plan, lexicon: app.lexicon, conjugation: app.conjugation)
        #expect(!app.openQuiz(drawingFrom: pool, as: .custom))
        #expect(app.quizCover == nil)
    }

    /// Practice's Start: the counted pool, as custom. The cover is up on the run's first question.
    @Test func aPoolWithWordsPutsTheCoverUpOnItsQuiz() throws {
        #expect(app.openQuiz(drawingFrom: app.practice.counted.pool, as: .custom))
        let cover = try #require(app.quizCover)
        guard case .quiz(let run) = cover.page else { Issue.record("the quiz is not showing"); return }
        #expect(run.sessionKind == .custom)
        #expect(run.currentIndex == 0)
        #expect(run.answers.isEmpty)
    }

    /// The run's recorder saves through the app's history: a parse card answered, then ✕ and Quit, takes
    /// the cover down and leaves a row per judged axis this week.
    @Test func anAnswerIsSavedAndQuitTakesTheCoverDown() throws {
        #expect(app.openQuiz(drawingFrom: app.practice.counted.pool, as: .custom))
        let cover = try #require(app.quizCover)
        let model = QuizModel(run: cover.run)
        guard case .parse(let rows) = model.answerArea else { Issue.record("not a parse card"); return }
        for row in rows {
            model.tapChip(try #require(row.chips.first).key, in: row.axis)
        }
        model.check()
        cover.quit()

        #expect(app.quizCover == nil)
        #expect(try app.stats.answersThisWeek(asOf: .now) == rows.count)
    }
}
