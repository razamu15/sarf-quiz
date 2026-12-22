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

    /// On first open the draft is the spec's, fifteen questions long by default,
    /// and it is already counted: 1,400 words.
    @Test func thePracticeTabOpensOnTheFirstOpenDraft() throws {
        let app = try AppModel.load(settings: settings)
        #expect(app.practice.draft == .firstOpen(length: .fixed(15)))
        #expect(app.practice.counted?.plan == app.practice.draft.plan(playableTypes: app.playableTypes, covered: nil))
        #expect(app.practice.counted?.questionCount == .words(1400))
    }

    /// The first-open length is the student's default quiz length.
    @Test(arguments: [(QuizLengthChoice.five, QuizPlan.Length.fixed(5)), (.fifteen, .fixed(15)), (.endless, .endless)])
    func theFirstOpenLengthIsTheDefaultQuizLength(choice: QuizLengthChoice, length: QuizPlan.Length) throws {
        settings[.defaultQuizLength] = choice
        let app = try AppModel.load(settings: settings)
        #expect(app.practice.draft.length == length)
        #expect(app.practice.counted?.plan.length == length)
    }

    /// A default of 10 or 20 saved before those stopped being choices opens Practice
    /// at the new default, 15.
    @Test(arguments: ["ten", "twenty"])
    func aSavedLengthThatIsNoLongerAChoiceOpensAtFifteen(stored: String) throws {
        let storage = try #require(UserDefaults(suiteName: storageName))
        storage.set(["defaultQuizLength": stored], forKey: "settings.v1")
        let app = try AppModel.load(settings: Settings(defaults: storage))
        #expect(app.practice.draft.length == .fixed(15))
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
        #expect(app.practice.counted?.plan.voices == [.malum, .majhul])
        #expect(app.practice.counted?.questionCount == .words(2548))
    }

    /// The choice the Practice model counts with is the setting, read through the app's one
    /// accessor, and the count's style is the one the next quiz opens with.
    @Test func thePracticeTabCountsWithTheDoerStyleTheNextQuizUses() throws {
        let app = try AppModel.load(settings: settings)
        #expect(app.practice.doerQuestionChoice() == AppModel.doerQuestionChoice(settings: settings))
        #expect(app.practice.doerQuestionChoice() == .decidedBySetup)
        let counted = try #require(app.practice.counted)
        #expect(counted.doerQuestionStyle == AppModel.doerQuestionStyle(settings: settings, drilling: nil, pool: counted.pool))
        settings[.doerQuestionStyle] = .genderPersonNumber
        #expect(app.practice.doerQuestionChoice() == .genderPersonNumber)
        #expect(AppModel.doerQuestionStyle(settings: settings, drilling: nil, pool: counted.pool) == .genderPersonNumber)
    }

    /// The setting set before launch: the first count already ticks Gender, Person
    /// and Number, not the doer.
    @Test func withTheSplitStyleOnTheFirstCountTicksGenderPersonAndNumber() throws {
        settings[.doerQuestionStyle] = .genderPersonNumber
        let app = try AppModel.load(settings: settings)
        #expect(app.practice.counted?.relevance.liveCategories == [.form, .tense, .gender, .person, .number])
        #expect(app.practice.counted?.questionCount == .words(1400))
    }

    /// The setting changed while the app is open: the count shown still ticks the doer
    /// until the Practice tab appears, then it is recounted with the new rows.
    @Test func aStyleChangedInMoreReachesTheBarWhenPracticeAppears() async throws {
        let app = try AppModel.load(settings: settings)
        #expect(app.practice.counted?.relevance.liveCategories == [.form, .tense, .doer])
        settings[.doerQuestionStyle] = .genderPersonNumber
        #expect(app.practice.counted?.relevance.liveCategories == [.form, .tense, .doer])
        app.practice.recountIfOutOfDate()
        #expect(await HeldRecount.ended(app.practice.runningRecount))
        #expect(app.practice.counted?.relevance.liveCategories == [.form, .tense, .gender, .person, .number])
    }
}
