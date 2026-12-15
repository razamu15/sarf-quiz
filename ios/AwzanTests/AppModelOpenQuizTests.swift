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

    /// A plan of no verb types walks to a pool with no words: the start gives nothing, openQuiz says
    /// so, and no cover goes up.
    @Test func aPoolThatGivesNothingPutsNothingUp() {
        let plan = QuizPlan(quizType: .produce, tenses: [.madi], voices: [.malum], moods: [.raf],
                            forms: [.i], verbTypes: [], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(5))
        let pool = WordPool(plan: plan, lexicon: app.lexicon, conjugation: app.conjugation)
        #expect(app.openQuiz(drawingFrom: pool, as: .custom) == .gaveNoQuestion)
        #expect(app.quizCover == nil)
    }

    /// Practice's Start: the counted pool, as custom. The cover is up on the run's first question.
    @Test func aPoolWithWordsPutsTheCoverUpOnItsQuiz() throws {
        let counted = try #require(app.practice.counted)
        #expect(app.openQuiz(drawingFrom: counted.pool, as: .custom) == .opened)
        let cover = try #require(app.quizCover)
        guard case .quiz(let run) = cover.page else { Issue.record("the quiz is not showing"); return }
        #expect(run.sessionKind == .custom)
        #expect(run.currentIndex == 0)
        #expect(run.answers.isEmpty)
    }

    /// A Start that lands while another tab's quiz is up is stale: nothing new starts, and the
    /// cover up stays on its own run.
    @Test func aSecondOpenWhileACoverIsUpDoesNothing() throws {
        let counted = try #require(app.practice.counted)
        #expect(app.openQuiz(drawingFrom: counted.pool, as: .custom) == .opened)
        let cover = try #require(app.quizCover)
        #expect(app.openQuiz(drawingFrom: counted.pool, as: .preset(.salim)) == .anotherQuizShowing)
        #expect(app.quizCover === cover)
        #expect(cover.run.sessionKind == .custom)
    }

    /// The run's recorder saves through the app's history: a parse card answered, then ✕ and Quit, takes
    /// the cover down and leaves one question stored, with a row per judged axis.
    @Test func anAnswerIsSavedAndQuitShowsResults() throws {
        let counted = try #require(app.practice.counted)
        #expect(app.openQuiz(drawingFrom: counted.pool, as: .custom) == .opened)
        let cover = try #require(app.quizCover)
        let model = QuizModel(run: cover.run, doerRowName: .pronoun)
        guard case .parse(let rows) = model.answerArea else { Issue.record("not a parse card"); return }
        for row in rows {
            model.tapChip(try #require(row.chips.first).key, in: row.axis)
        }
        model.check()
        cover.quit()

        guard case .results(let run) = cover.page else { Issue.record("Results is not showing"); return }
        #expect(run.ending == .quit)
        cover.close()
        #expect(app.quizCover == nil)
        #expect(try app.stats.storedQuestionCount() == 1)
        #expect(try app.stats.overallAccuracy()?.answered == rows.count)
    }
}
