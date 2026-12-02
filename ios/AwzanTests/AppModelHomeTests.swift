// Home as the app makes it: a fresh app has no drills yet, and a drill started from Home goes up on the cover as that drill, then shows on Home once the cover closes.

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
            #expect(home.plan(of: drill).length == .fixed(5), "\(drill)")
        }
    }

    @Test func aFreshAppHasNoDrillsYet() {
        let home = app.makeHomeModel()
        home.refresh()
        #expect(home.historyStats == .noHistory)
        #expect(home.heroDrill == .noDrillYet)
    }

    /// Weak verbs' Start puts the cover up on its drill; one card answered and Quit, and Home reads that session.
    @Test func aDrillPlayedFromHomeShowsOnHome() async throws {
        let home = app.makeHomeModel()
        home.refresh()
        await home.start(.mutall)
        let cover = try #require(app.quizCover)
        #expect(cover.run.sessionKind == .preset(.mutall))
        #expect(cover.run.plan == DrillPreset.mutall.plan(playableTypes: app.playableTypes))

        let quiz = QuizModel(run: cover.run)
        guard case .parse(let rows) = quiz.answerArea else { Issue.record("not a parse card"); return }
        for row in rows {
            quiz.tapChip(try #require(row.chips.first).key, in: row.axis)
        }
        quiz.check()
        cover.quit()

        home.refresh()
        #expect(home.heroDrill == .lastPlayed(.mutall))
        guard case .numbers(let dayStreak, let questionsThisWeek, .read, .read(nil)) = home.historyStats else {
            Issue.record("not the numbers of one card: \(String(describing: home.historyStats))")
            return
        }
        #expect(dayStreak == .read(1))
        #expect(questionsThisWeek == .read(1))
    }
}
