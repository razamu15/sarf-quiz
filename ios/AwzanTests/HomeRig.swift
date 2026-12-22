// Home models over a hand-built history and the real lexicon and service, for the Home model tests.

import Foundation
import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

/// A history built by hand in memory, the real lexicon and service, and Home
/// models over them.
///
///     let rig = try HomeRig()
///     let model = rig.model(reads: try rig.reads())                       // no drill has a type
///     let model = rig.model(reads: …, playableTypes: rig.shippedTypes)    // as the app ships
///
/// Used by: HomeModelTests, HomeModelDrillTests, HomeModelCoverageTests, HomeQuickPracticeCardTests,
/// HomeCoveredWordingTests.
@MainActor
struct HomeRig {
    let history: HandBuiltHistory
    let lexicon: LexiconService
    let conjugation: ConjugationService

    /// 4 Nov 2026, 21:31 in UTC: the day the tests answer on.
    static let today = HistoryContainer.answeredAt

    init() throws {
        history = try HandBuiltHistory()
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The stats service's reads over the history, with days read in UTC.
    ///
    /// Used by: every Home model test.
    func reads() throws -> HomeHistoryReads {
        HomeHistoryReads(stats: history.stats(try LocalClock.calendar(LocalClock.utc)))
    }

    /// The types the app plays as it ships: sālim to nāqiṣ, mahmūz and lafīf held back.
    ///
    /// Used by: HomeModelDrillTests.
    var shippedTypes: [VerbType] {
        lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false), conjugation: conjugation)
    }

    /// A model over these reads, picking from the first two bundled quotations.
    ///
    /// - Parameters:
    ///   - playableTypes: read each time it is asked. With none, as by default,
    ///     every drill's words are found at once and there are none.
    ///   - coverage: what the student has covered; by default they were never asked.
    ///   - offersStats: whether the Stats page can be reached; by default it can.
    ///   - openQuiz: by default, a quiz opened fails the test.
    ///
    /// Used by: every Home model test.
    func model(
        reads: HomeHistoryReads,
        playableTypes: @escaping @MainActor () -> [VerbType] = { [] },
        coverage: @escaping @MainActor () -> Coverage? = { nil },
        offersStats: @escaping @MainActor () -> Bool = { true },
        openQuiz: @escaping @MainActor (WordPool, SessionKind) -> QuizOpening = { _, sessionKind in
            Issue.record("a quiz was opened as \(sessionKind)")
            return .gaveNoQuestion
        }
    ) -> HomeModel {
        HomeModel(historyReads: reads, lexicon: lexicon, conjugation: conjugation,
                  playableTypes: playableTypes, coverage: coverage, offersStats: offersStats, openQuiz: openQuiz,
                  quotes: Array(HomeQuote.bundled.prefix(2)))
    }
}
