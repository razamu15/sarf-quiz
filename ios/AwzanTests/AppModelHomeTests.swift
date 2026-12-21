// Home as the app makes it: a fresh app starts on Sound verbs with two rows, a drill started from Home goes up on the cover as that drill and then puts the switch on it, and each row lands where it says.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards, and a store
/// of history in memory.
@MainActor
final class AppModelHomeTests {
    private let storageName = "AppModelHomeTests-\(UUID().uuidString)"
    private let app: AppModel

    init() throws {
        app = try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                                historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    /// Home's drills are five words each, whatever the default quiz length says.
    @Test(arguments: QuizLengthChoice.allCases)
    func homesDrillsKeepTheirOwnLength(_ choice: QuizLengthChoice) throws {
        let settings = Settings(defaults: try #require(UserDefaults(suiteName: storageName)))
        settings[.defaultQuizLength] = choice
        let app = try AppModel.load(settings: settings, historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
        let home = app.makeHomeModel()
        for drill in DrillPreset.allCases {
            #expect(home.plan(of: .drill(drill))?.length == .fixed(5), "\(drill)")
        }
    }

    @Test func aFreshAppStartsOnSoundVerbsWithTwoRows() {
        let home = app.makeHomeModel()
        home.refresh()
        #expect(home.lastDrill == .noDrillYet)
        #expect(home.quickPracticeDrill == .salim)
        #expect(home.destinations == [.practice, .tables])
    }

    /// Weak verbs' Start puts the cover up on its drill; one card answered and Quit, and Home
    /// reads that session: the switch on Weak, and, with the Stats page offered, the weak spots row.
    @Test func aDrillPlayedFromHomeShowsOnHome() async throws {
        let home = app.makeHomeModel()
        home.refresh()
        await home.start(.drill(.mutall))
        let cover = try #require(app.quizCover)
        #expect(cover.run.sessionKind == .preset(.mutall))
        #expect(cover.run.plan == DrillPreset.mutall.plan(playableTypes: app.playableTypes))

        let quiz = QuizModel(run: cover.run, doerRowName: .pronoun)
        guard case .parse(let rows) = quiz.answerArea else { Issue.record("not a parse card"); return }
        for row in rows {
            quiz.tapChip(try #require(row.chips.first).key, in: row.axis)
        }
        quiz.check()
        cover.quit()

        home.refresh()
        #expect(home.lastDrill == .played(.mutall))
        #expect(home.quickPracticeDrill == .mutall)
        #expect(home.savedAnswers == .atLeastOne)
        // The Stats page is offered on a fresh install; the row goes with it.
        #expect(home.destinations == [.practice, .tables, .stats])
        app.settings[.detailedStats] = false
        #expect(home.destinations == [.practice, .tables])
    }

    // MARK: Where each row lands

    /// Build your own quiz switches to Practice, as a tap on its tab does.
    @Test func buildYourOwnQuizLandsOnPractice() {
        app.go(to: .practice)
        #expect(app.selectedTab == .practice)
        #expect(app.tabStacks.isAtRoot(.home))
    }

    /// Look up a verb switches to Tables, as a tap on its tab does.
    @Test func lookUpAVerbLandsOnTables() {
        app.go(to: .tables)
        #expect(app.selectedTab == .tables)
        #expect(app.tabStacks.isAtRoot(.home))
    }

    /// See my weak spots pushes the Stats page over Home, on its Stats segment; Home stays the tab.
    @Test func seeMyWeakSpotsPushesStatsOverHome() {
        app.settings[.detailedStats] = true
        app.go(to: .stats)
        #expect(app.selectedTab == .home)
        #expect(app.tabStacks.home == .statsAndHistory)
        #expect(!app.tabStacks.isAtRoot(.home))
        #expect(app.tabStacks.homeShowsStatsAndHistory.wrappedValue)
        #expect(app.makeStatsAndHistoryModel().shownSegment == .stats)
    }
}
