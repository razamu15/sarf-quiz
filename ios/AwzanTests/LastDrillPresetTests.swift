// Home's last drill: the drill of the latest session a Home drill started, whatever was played since.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("The last drill")
struct LastDrillPresetTests {
    private let start = HistoryContainer.answeredAt

    /// Saves a session of one parse card for each kind, the n-th started n hours after `start`.
    ///
    /// Used by: the tests below.
    private func history(_ kinds: [SessionKind]) throws -> HandBuiltHistory {
        let history = try HandBuiltHistory()
        for (hours, kind) in kinds.enumerated() {
            let startedAt = start + Double(hours) * 3600
            try history.saveSession(kind, startedAt: startedAt, answers: [.parseCard(at: startedAt)])
        }
        return history
    }

    /// The last drill, read with any calendar: it compares instants, not days.
    ///
    /// Used by: the tests below.
    private func lastDrill(_ history: HandBuiltHistory) throws -> DrillPreset? {
        try history.stats(try LocalClock.calendar(LocalClock.utc)).lastDrillPreset()
    }

    /// Before any drill there is none: Home's switch starts on Sound verbs.
    @Test func noHistoryIsNoDrill() throws {
        #expect(try lastDrill(try HandBuiltHistory()) == nil)
    }

    @Test func onlyPracticeIsNoDrill() throws {
        #expect(try lastDrill(try history([.custom, .endless, .replay, .drillTheMisses, .drillTheWeakSpot])) == nil)
    }

    /// The latest by when it started, not by when it was saved.
    @Test func theLatestDrillByItsStart() throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.preset(.mazeed), startedAt: start + 7200, answers: [.parseCard(at: start + 7200)])
        try history.saveSession(.preset(.salim), startedAt: start + 3600, answers: [.parseCard(at: start + 3600)])
        try history.saveSession(.preset(.mutall), startedAt: start, answers: [.parseCard(at: start)])
        #expect(try lastDrill(history) == .mazeed)
    }

    /// Practice, a replay, a drill of the misses and a drill of the weak spot after a drill leave the drill as
    /// the last one.
    @Test func sessionsThatAreNotDrillsAreSkipped() throws {
        let history = try history([.preset(.mutall), .preset(.salim), .custom, .endless, .replay, .drillTheMisses,
                                   .drillTheWeakSpot])
        #expect(try lastDrill(history) == .salim)
    }

    /// A kind this version can't read, saved last, is not a drill.
    @Test func aKindThisVersionCantReadIsNotADrill() throws {
        let history = try history([.preset(.mutall), .custom])
        let later = try #require(try history.context.fetch(FetchDescriptor<SavedSession>()).first { $0.sessionKind == "custom" })
        later.sessionKind = "classic"
        try history.context.save()
        #expect(try lastDrill(history) == .mutall)
    }

    /// Each of the three drills is found.
    @Test(arguments: DrillPreset.allCases)
    func everyDrillIsFound(_ drill: DrillPreset) throws {
        #expect(try lastDrill(try history([.custom, .preset(drill), .replay])) == drill)
    }
}
