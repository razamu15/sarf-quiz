// The app model holds the quiz cover on screen, and at launch there is none.

import Foundation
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
        #expect(app.quizCover == nil)
    }
}
