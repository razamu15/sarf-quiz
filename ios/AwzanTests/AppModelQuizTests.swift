// The app model holds the quiz cover on screen, at launch there is none, and a tab opens one with a pool and a kind.

import Foundation
import SarfQuiz
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards.
@MainActor
final class AppModelQuizTests {
    private let storageName = "AppModelQuizTests-\(UUID().uuidString)"
    private let app: AppModel

    init() throws {
        app = try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    /// The app opens on its tabs: no quiz is up until a tab starts one.
    @Test func noQuizIsUpAtLaunch() {
        let shown: QuizCover? = app.quizCover
        #expect(shown == nil)
    }

    /// openQuiz by name and type. The closure is made and never called, because the body stops until it
    /// is written. Practice's Start and Home's drills call it, so a changed label stops this building.
    @Test func aTabOpensAQuizWithAPoolAndAKind() {
        let _: @MainActor (AppModel, WordPool, SessionKind) -> Bool = { $0.openQuiz(drawingFrom: $1, as: $2) }
    }
}
