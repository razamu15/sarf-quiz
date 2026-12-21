// When the coverage questions show: after the welcome, at launch for someone updating, never once a coverage is saved or on a screenshot launch; and where Start and Done leave the student.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards, a store of history in
/// memory, and the guides' facts and the coverage in memory.
@MainActor
final class CoverageVisitTests {
    private let storageName = "CoverageVisitTests-\(UUID().uuidString)"
    private let guides = GuidesSeenStoreInMemory()
    private let storage = CoverageStorageInMemory()

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    /// A launch on this test's device: a second call is a relaunch.
    private func launch() throws -> AppModel {
        try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                          historyStore: ModelConfiguration(isStoredInMemoryOnly: true), guidesSeenStore: guides,
                          coverageStore: storage)
    }

    @Test func theRuleAtLaunch() {
        func visit(_ exit: WelcomeExit?, _ coverage: Coverage?, _ guides: GuidesInThisLaunch) -> CoverageVisit? {
            CoverageVisit.atLaunch(seen: exit, coverage: coverage, inThisLaunch: guides)
        }
        let covered = Coverage.startingPoint(for: .beginner)
        #expect(visit(nil, nil, .shownUntilSeen) == nil)
        #expect(visit(.started, nil, .shownUntilSeen) == .firstLaunch)
        #expect(visit(.lookedAroundFirst, nil, .shownUntilSeen) == .firstLaunch)
        #expect(visit(.started, covered, .shownUntilSeen) == nil)
        #expect(visit(.started, nil, .heldBack) == nil)
    }

    /// Welcome, question, list, Home; then a relaunch straight to Home.
    @Test func aFreshInstallIsAskedOnceAfterTheWelcome() throws {
        let app = try launch()
        #expect(app.welcome == .firstLaunch)
        #expect(app.coverageVisit == nil)
        app.makeWelcomeModel().start()
        #expect(app.welcome == nil)
        #expect(app.coverageVisit == .firstLaunch)

        let questions = app.makeStartingPointModel(for: .firstLaunch)
        questions.pick(.intermediate)
        questions.continueToList()
        #expect(app.coverage.coverage == nil)
        app.selectedTab = .more
        app.tabStacks.home = .statsAndHistory
        questions.finish()
        #expect(app.coverageVisit == nil)
        #expect(app.selectedTab == .home)
        #expect(app.tabStacks.isAtRoot(.home))

        let again = try launch()
        #expect(again.welcome == nil)
        #expect(again.coverageVisit == nil)
        #expect(again.coverage.coverage == .startingPoint(for: .intermediate))
        #expect(again.coverage.startingLevel == .intermediate)
    }

    /// Someone updating left the welcome on an older version; so has someone who quit at the question.
    @Test func aStudentPastTheWelcomeIsAskedAtLaunch() throws {
        guides.setStoredName(WelcomeExit.started.rawValue, forKey: GuidesSeen.welcomeKey)
        #expect(try launch().welcome == nil)
        #expect(try launch().coverageVisit == .firstLaunch)
    }

    /// How it works, once a coverage is saved, goes back to Home as before.
    @Test func theWelcomeOpenedAgainAsksNothing() throws {
        let app = try launch()
        app.coverage.set(.startingPoint(for: .beginner), startingLevel: .beginner)
        app.openWelcome()
        app.leaveWelcome()
        #expect(app.coverageVisit == nil)
        #expect(app.selectedTab == .home)
    }

    @Test func aScreenshotLaunchHoldsThemBackAndSavesNothing() throws {
        guides.setStoredName(WelcomeExit.started.rawValue, forKey: GuidesSeen.welcomeKey)
        let app = try launch()
        AppRoot(startup: .success(app)).holdGuidesBack(environment: ["AWZAN_TAB": "home"])
        #expect(app.coverageVisit == nil)
        #expect(storage.texts.isEmpty)
        app.openWelcome()
        app.leaveWelcome()
        #expect(app.coverageVisit == nil)
        #expect(try launch().coverageVisit == .firstLaunch)
    }

    /// A launch that names a coverage is past the questions.
    @Test func aLaunchSwitchThatNamesACoverageIsNotAsked() throws {
        guides.setStoredName(WelcomeExit.started.rawValue, forKey: GuidesSeen.welcomeKey)
        let app = try launch()
        LaunchCoverage.seed(app, environment: ["AWZAN_COVERAGE": "none"])
        #expect(app.coverageVisit == .firstLaunch)
        LaunchCoverage.seed(app, environment: ["AWZAN_COVERAGE": "beginner"])
        #expect(app.coverageVisit == nil)
    }

    /// Done saves the change, keeps the level and leaves the student where they were.
    @Test func doneGoesBackToTheScreenItWasOpenedFrom() throws {
        let app = try launch()
        app.coverage.set(.startingPoint(for: .beginner), startingLevel: .beginner)
        app.selectedTab = .more
        app.openCoverageList()
        #expect(app.coverageVisit == .fromApp)
        let questions = app.makeStartingPointModel(for: .fromApp)
        questions.change { $0.toggle(CoverageListChart.command) }
        questions.finish()
        #expect(app.coverageVisit == nil)
        #expect(app.selectedTab == .more)
        #expect(app.coverage.coverage?.tables == [.past, .command])
        #expect(app.coverage.startingLevel == .beginner)
    }

    #if DEBUG
    /// The debug row forgets the guides and the coverage, so the next launch starts over.
    @Test func theDebugRowForgetsBoth() throws {
        let app = try launch()
        app.leaveWelcome()
        app.saveStartingPoint(.startingPoint(for: .advanced), level: .advanced)
        let forget = try #require(app.more.forgetGuidesAndCoverage)
        forget()
        #expect(app.guidesSeen.welcomeExit == nil)
        #expect(app.coverage.coverage == nil)
        #expect(storage.texts.isEmpty)
        #expect(try launch().welcome == .firstLaunch)
    }
    #endif
}
