// How the app makes the Practice tab's model: the first-open draft at the settings' length, the app's playable types, and the counter's recount.

import Foundation
import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards.
@MainActor
final class AppModelPracticeTests {
    private let storageName = "AppModelPracticeTests-\(UUID().uuidString)"
    private let settings: Settings

    init() throws {
        settings = Settings(defaults: try #require(UserDefaults(suiteName: storageName)))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    /// On first open the draft is the spec's, ten questions long by default,
    /// and it is already counted: 1,400 words.
    @Test func thePracticeTabOpensOnTheFirstOpenDraft() throws {
        let app = try AppModel.load(settings: settings)
        #expect(app.practice.draft == .firstOpen(length: .fixed(10)))
        #expect(app.practice.counted.plan == app.practice.draft.plan(playableTypes: app.playableTypes))
        #expect(app.practice.counted.questionCount == .words(1400))
    }

    /// The first-open length is the student's default quiz length.
    @Test(arguments: [(QuizLengthChoice.five, QuizPlan.Length.fixed(5)), (.twenty, .fixed(20)), (.endless, .endless)])
    func theFirstOpenLengthIsTheDefaultQuizLength(choice: QuizLengthChoice, length: QuizPlan.Length) throws {
        settings[.defaultQuizLength] = choice
        let app = try AppModel.load(settings: settings)
        #expect(app.practice.draft.length == length)
        #expect(app.practice.counted.plan.length == length)
    }

    /// The Practice model reads the app's playable types each time, so a
    /// content switch flipped in More reaches it.
    @Test func thePracticeTabReadsTheAppsPlayableTypes() throws {
        let app = try AppModel.load(settings: settings)
        #expect(app.practice.playableTypes() == app.playableTypes)
        #expect(!app.practice.playableTypes().contains { $0.group == .mahmuz })
        settings[.mahmuzVerbs] = true
        #expect(app.practice.playableTypes() == app.playableTypes)
        #expect(app.practice.playableTypes().contains { $0.group == .mahmuz })
    }

    /// A tap is recounted by the app's counter, and lands.
    @Test func aTapIsRecountedByTheAppsCounter() async throws {
        let app = try AppModel.load(settings: settings)
        app.practice.toggle(Voice.majhul)
        #expect(await HeldRecount.ended(app.practice.runningRecount))
        #expect(app.practice.counted.plan.voices == [.malum, .majhul])
        #expect(app.practice.counted.questionCount == .words(2548))
    }
}
