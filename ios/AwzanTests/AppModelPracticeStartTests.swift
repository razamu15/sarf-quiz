// Practice's Start through the app model's openQuiz, as the screen calls it: the cover goes up on a run saved as custom, or endless for the ∞ length.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards, and a store
/// of history in memory.
@MainActor
final class AppModelPracticeStartTests {
    private let storageName = "AppModelPracticeStartTests-\(UUID().uuidString)"
    private let app: AppModel

    init() throws {
        app = try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                                historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    /// The run on the cover, or nil when no quiz is showing.
    ///
    /// Used by: the tests below.
    private var runShowing: QuizRun? {
        guard case .quiz(let run) = app.quizCover?.page else { return nil }
        return run
    }

    @Test func startPutsTheCoverUpOnACustomRun() async throws {
        #expect(await app.practice.start(installedKeyboardLanguages: ["en-US"], openQuiz: app.openQuiz) == .started)
        let run = try #require(runShowing)
        #expect(run.sessionKind == .custom)
        #expect(run.pool.plan == app.practice.counted?.plan)
    }

    /// The run starter takes an endless plan only as an endless session.
    @Test func anEndlessStartPutsTheCoverUpOnAnEndlessRun() async throws {
        app.practice.choose(QuizPlan.Length.endless)
        #expect(await app.practice.start(installedKeyboardLanguages: ["en-US"], openQuiz: app.openQuiz) == .started)
        let run = try #require(runShowing)
        #expect(run.sessionKind == .endless)
        #expect(run.pool.plan.length == .endless)
    }
}
