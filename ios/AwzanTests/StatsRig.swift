// A stats model over a test's history in memory, with what it read and what it opened written down.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// What a stats model under test did: how many times it read history, and each
/// weak spot drill it opened.
///
/// Used by: StatsRig, the stats model tests.
@MainActor
final class StatsRigLog {
    var reads = 0
    var opened: [(pool: WordPool, spot: JudgementCategoryInForm)] = []
    /// What the next opening answers.
    var opening: QuizOpening = .opened
    /// Whether a quiz cover is up, as the model asks.
    var quizIsShowing = false
}

/// A stats model reading a history in memory in UTC, at a fixed moment, with the
/// bundled verbs and every type playable but mahmūz and lafīf. Keep the history
/// in a local while the model reads it: the store goes with it.
///
///     let history = try HandBuiltHistory()
///     let rig = try StatsRig(container: history.container)
///     await rig.model.reload()
///
/// Used by: StatsModelTests, StatsModelDrillTests.
@MainActor
struct StatsRig {
    /// 2026-11-04 21:31:07 UTC, the moment every hand-built answer is given at.
    static let now = HistoryContainer.answeredAt

    let model: StatsModel
    let log: StatsRigLog
    let reset: WeakSpotsReset
    let lexicon: LexiconService
    let conjugation: ConjugationService

    /// - Parameter failingRead: when true, every read of history throws.
    init(container: ModelContainer, now: Date = StatsRig.now, failingRead: Bool = false) throws {
        let calendar = try LocalClock.calendar(LocalClock.utc)
        let log = StatsRigLog()
        let reset = WeakSpotsReset(store: WeakSpotsResetStoreInMemory())
        let lexicon = try LexiconService.load()
        let conjugation = try ConjugationService.load()
        let playable = lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false), conjugation: conjugation)
        model = StatsModel(
            readHistory: { readAt in
                log.reads += 1
                if failingRead { throw CocoaError(.fileReadCorruptFile) }
                return try await StatsSnapshot.read(from: container, calendar: calendar, readAt: readAt)
            },
            weakSpotsReset: reset, lexicon: lexicon, conjugation: conjugation,
            playableTypes: { playable },
            openWeakSpotDrill: { pool, spot in
                log.opened.append((pool, spot))
                return log.opening
            },
            quizIsShowing: { log.quizIsShowing }, doerRowName: { .pronoun }, now: { now })
        self.log = log
        self.reset = reset
        self.lexicon = lexicon
        self.conjugation = conjugation
    }

    /// The figures the model last read, or the test fails.
    ///
    /// Used by: the stats model tests.
    func figures() throws -> StatsModel.Figures {
        guard case .read(let figures) = model.load else {
            Issue.record("the model read no figures: \(model.load)")
            throw CocoaError(.featureUnsupported)
        }
        return figures
    }
}
