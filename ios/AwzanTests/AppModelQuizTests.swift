// The app model holds the quiz cover on screen, at launch there is none, other files set it, a change to it is seen, and a tab opens one with a pool and a kind.

import Foundation
import Observation
import SarfQuiz
import Synchronization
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

    /// RootView's binding and each cover's close set quizCover from outside AppModel's file, so its setter
    /// is as open as the field. A private setter stops this building.
    @Test func quizCoverIsSetFromOtherFiles() {
        app.quizCover = nil
    }

    /// RootView puts the cover up when quizCover changes, so a change is seen by whoever read it. A field
    /// the model doesn't watch fails this.
    @Test func aChangeToTheCoverIsSeenByWhoeverReadIt() {
        let changed = Mutex(false)
        withObservationTracking {
            _ = app.quizCover
        } onChange: {
            changed.withLock { $0 = true }
        }
        // Nil to nil, because a test here can't make a run until the starts are written.
        app.quizCover = nil
        #expect(changed.withLock { $0 })
    }

    /// openQuiz by name and type. The closure is made and never called, because the body stops until it
    /// is written. Practice's Start and Home's drills call it, so a changed label stops this building.
    @Test func aTabOpensAQuizWithAPoolAndAKind() {
        let _: @MainActor (AppModel, WordPool, SessionKind) -> Bool = { $0.openQuiz(drawingFrom: $1, as: $2) }
    }
}
