// AWZAN_QUIZ opens a quiz of the quiz type it names over the first-open verbs; without it, no quiz is up.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards, and a store
/// of history in memory.
@MainActor
final class AppRootLaunchQuizTests {
    private let storageName = "AppRootLaunchQuizTests-\(UUID().uuidString)"

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    private func loadApp() throws -> AppModel {
        try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                          historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    /// What a screenshot script does: AWZAN_QUIZ=produce opens Write the word over Practice's
    /// first-open plan, at the default length, as a custom session.
    @Test func theNamedQuizIsOpenedAtLaunch() throws {
        let app = try loadApp()
        AppRoot(startup: .success(app)).openLaunchQuiz(environment: ["AWZAN_QUIZ": "produce"])
        let run = try #require(app.quizCover?.run)
        #expect(run.plan.quizType == .produce)
        #expect(run.plan.forms == [.i, .ii, .x])
        #expect(run.sessionKind == .custom)
        #expect(run.total == 10)
    }

    @Test func withoutTheSwitchNoQuizIsUp() throws {
        let app = try loadApp()
        AppRoot(startup: .success(app)).openLaunchQuiz(environment: ["AWZAN_TAB": "more"])
        #expect(app.quizCover == nil)
    }
}
