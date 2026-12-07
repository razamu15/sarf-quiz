// Home's model over an in-memory store: nothing read before Home is shown, the drill the switch starts on in each case of the last drill, the switch kept across refreshes until a new drill is played, and when the weak spots row shows.

import Foundation
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Home's model")
struct HomeModelTests {
    private let rig: HomeRig
    private var history: HandBuiltHistory { rig.history }
    /// The day every answer below is given.
    private let today = HomeRig.today

    init() throws {
        rig = try HomeRig()
    }

    private struct StoreFailure: Error {}

    private func reads() throws -> HomeHistoryReads {
        try rig.reads()
    }

    /// A model over these reads whose drills have no playable type, so no words are walked.
    private func model(_ reads: HomeHistoryReads, offersStats: Bool = true) -> HomeModel {
        rig.model(reads: reads, offersStats: { offersStats })
    }

    /// A drill of five parse cards, the doer row wrong on the first.
    private func saveDrill(_ drill: DrillPreset, at startedAt: Date) throws {
        try history.saveSession(.preset(drill), startedAt: startedAt, answers: [
            .parseCard(at: startedAt, wrong: [.doer]), .parseCard(at: startedAt + 20), .parseCard(at: startedAt + 40),
            .parseCard(at: startedAt + 60), .parseCard(at: startedAt + 80),
        ])
    }

    // MARK: Before Home is shown

    /// Nothing is read, the switch has no drill, and only the two rows that need no read show.
    @Test func nothingIsReadBeforeHomeIsShown() throws {
        let model = model(try reads())
        #expect(model.lastDrill == nil)
        #expect(model.quickPracticeDrill == nil)
        #expect(model.savedAnswers == nil)
        #expect(model.quote == nil)
        #expect(model.destinations == [.practice, .tables])
    }

    // MARK: Which drill the switch starts on

    /// An empty store: no drill yet, the switch on Sound verbs, no answers, two rows.
    @Test func anEmptyStoreStartsOnSoundVerbs() throws {
        let model = model(try reads())
        model.refresh()
        #expect(model.lastDrill == .noDrillYet)
        #expect(model.quickPracticeDrill == .salim)
        #expect(model.savedAnswers == .noneYet)
        #expect(model.destinations == [.practice, .tables])
        #expect(HomeQuote.bundled.prefix(2).contains(try #require(model.quote)))
    }

    /// After a Weak verbs drill the switch starts on Weak, and the weak spots row shows.
    @Test func aDrillPlayedPutsTheSwitchOnIt() throws {
        try saveDrill(.mutall, at: today)
        let model = model(try reads())
        model.refresh()
        #expect(model.lastDrill == .played(.mutall))
        #expect(model.quickPracticeDrill == .mutall)
        #expect(model.savedAnswers == .atLeastOne)
        #expect(model.destinations == [.practice, .tables, .stats])
    }

    /// The last drill unread: the switch on Sound verbs, the read's failure kept apart from no drill yet.
    @Test func anUnreadLastDrillStartsOnSoundVerbs() throws {
        try saveDrill(.mazeed, at: today)
        var reads = try reads()
        reads.lastDrillPreset = { throw StoreFailure() }
        let model = model(reads)
        model.refresh()
        #expect(model.lastDrill == .unread)
        #expect(model.quickPracticeDrill == .salim)
        #expect(model.savedAnswers == .atLeastOne)
    }

    @Test func eachLastDrillsSwitch() {
        #expect(HomeModel.LastDrill.played(.mazeed).quickPracticeDrill == .mazeed)
        #expect(HomeModel.LastDrill.noDrillYet.quickPracticeDrill == .salim)
        #expect(HomeModel.LastDrill.unread.quickPracticeDrill == .salim)
    }

    // MARK: The switch across refreshes

    /// A drill the student switched to stays switched to when Home is shown again.
    @Test func aPickedDrillSurvivesARefresh() throws {
        try saveDrill(.mutall, at: today)
        let model = model(try reads())
        model.refresh()
        model.quickPracticeDrill = .mazeed
        model.refresh()
        #expect(model.quickPracticeDrill == .mazeed)
    }

    /// A drill played since the last refresh moves the switch to it.
    @Test func aNewDrillPlayedMovesTheSwitch() throws {
        let model = model(try reads())
        model.refresh()
        model.quickPracticeDrill = .mazeed
        try saveDrill(.mutall, at: today)
        model.refresh()
        #expect(model.lastDrill == .played(.mutall))
        #expect(model.quickPracticeDrill == .mutall)
    }

    // MARK: The weak spots row

    /// Answers saved after Home was shown bring the row when it refreshes, as after a quiz cover closes.
    @Test func theRowComesWithTheFirstAnswer() throws {
        let model = model(try reads())
        model.refresh()
        #expect(!model.destinations.contains(.stats))
        try history.saveTally(.produce, correct: 1, wrong: 0, at: today)
        model.refresh()
        #expect(model.savedAnswers == .atLeastOne)
        #expect(model.destinations == [.practice, .tables, .stats])
    }

    /// With the Stats page not offered, the row is not there whatever is saved.
    @Test func noRowWhileStatsIsNotOffered() throws {
        try saveDrill(.mutall, at: today)
        let model = model(try reads(), offersStats: false)
        model.refresh()
        #expect(model.savedAnswers == .atLeastOne)
        #expect(model.destinations == [.practice, .tables])
    }

    /// The count of saved answers unread: no row, and the switch still follows the last drill.
    @Test func anUnreadCountShowsNoRow() throws {
        try saveDrill(.mutall, at: today)
        var reads = try reads()
        reads.storedQuestionCount = { throw StoreFailure() }
        let model = model(reads)
        model.refresh()
        #expect(model.savedAnswers == .unread)
        #expect(model.destinations == [.practice, .tables])
        #expect(model.quickPracticeDrill == .mutall)
    }
}
