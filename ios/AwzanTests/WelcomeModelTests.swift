// The welcome screen's example (يَكْتُبُونَ, its parse card labels, the quiz's own tip) and its two buttons: the Sound verbs drill as Home starts it, and Home.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards, a store of history
/// in memory, and the guides' facts in memory.
@MainActor
final class WelcomeModelTests {
    private let storageName = "WelcomeModelTests-\(UUID().uuidString)"
    private let app: AppModel

    init() throws {
        app = try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                                historyStore: ModelConfiguration(isStoredInMemoryOnly: true),
                                guidesSeenStore: GuidesSeenStoreInMemory())
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    @Test func theExampleIsYaktubunaWithTheQuizsOwnLabelsAndTip() {
        let example = app.makeWelcomeModel().example
        #expect(example.word == "يَكْتُبُونَ")
        #expect(example.factLabels == ["present", "marfūʿ", "they (m, 3+)"])
        #expect(example.tip == QuizCopy.tipLine(IntroductionExample.yaktubuna.irabTip))
        #expect(example.tip.rule == "The nūn at the end means marfūʿ. Manṣūb and majzūm both drop it.")
        #expect(example.tip.arabicExample == ["يَكْتُبُونَ", "لَنْ يَكْتُبُوا"])
    }

    /// Start my first drill puts the Sound verbs drill up, as Home's Start does, and takes the
    /// welcome down onto Home, saved as left.
    @Test func startMyFirstDrillOpensSoundVerbs() async throws {
        let welcome = app.makeWelcomeModel()
        welcome.appear()
        await welcome.startFirstDrill()
        let run = try #require(app.quizCover?.run)
        #expect(run.sessionKind == .preset(.salim))
        #expect(run.plan == DrillPreset.salim.plan(playableTypes: app.playableTypes))
        #expect(run.plan.quizType == .identify)
        #expect(welcome.cannotStartFirstDrill == nil)
        #expect(app.welcome == nil)
        #expect(app.selectedTab == .home)
        #expect(app.guidesSeen.welcomeExit == .startedFirstDrill)
    }

    @Test func lookAroundFirstLandsOnHome() {
        app.selectedTab = .tables
        app.makeWelcomeModel().lookAroundFirst()
        #expect(app.welcome == nil)
        #expect(app.selectedTab == .home)
        #expect(app.quizCover == nil)
        #expect(app.guidesSeen.welcomeExit == .lookedAroundFirst)
    }

    /// A drill with no words to draw: Start is off with Home's reason, and the welcome stays up.
    @Test func aDrillThatCantStartSaysWhyAndStaysUp() async {
        let drills = HomeModel(historyReads: HomeHistoryReads(stats: app.stats), lexicon: app.lexicon,
                               conjugation: app.conjugation, playableTypes: { [] }, offersStats: { false },
                               openQuiz: { self.app.openQuiz(drawingFrom: $0, as: $1) }, quotes: [])
        let welcome = WelcomeModel(example: app.makeWelcomeModel().example, drills: drills, lookAround: {})
        welcome.appear()
        await welcome.startFirstDrill()
        #expect(welcome.cannotStartFirstDrill == .noWords)
        #expect(app.quizCover == nil)
        #expect(app.welcome == .firstLaunch)
        #expect(app.guidesSeen.welcomeExit == nil)
    }
}
