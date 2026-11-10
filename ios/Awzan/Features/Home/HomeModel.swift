// What Home shows: the numbers read from saved history, the drill in front, and the quotation.

import Foundation
import Observation
import SarfCore
import SarfQuiz

/// Home's numbers, its drill in front and its quotation, read again each time
/// Home is shown and after a quiz closes over it. Nothing is read until then.
///
///     model.refresh()
///     model.historyStats    .numbers(dayStreak: .read(5), answersThisWeek: .read(86), …)
///     model.heroDrill       .lastPlayed(.mutall)
///     model.otherDrills     [.salim, .mazeed]
///
/// Used by: the Home screen (makes one, once, in its state, and refreshes it),
/// AppModel.makeHomeModel, HomeModelTests.
@MainActor @Observable
final class HomeModel {
    /// The stat strip's numbers as last read; nil until Home is first shown.
    private(set) var historyStats: HistoryStats?
    /// The drill in front as last read; nil until Home is first shown.
    private(set) var heroDrill: HeroDrill?
    /// The quotation under the drills, picked again each time Home is shown; nil
    /// until it first is.
    private(set) var quote: HomeQuote?

    @ObservationIgnored private let statsReads: HomeStatsReads
    @ObservationIgnored private let quotes: [HomeQuote]
    @ObservationIgnored private let now: () -> Date

    // CHOICE: the init reads nothing. The Home screen makes a model each time it
    // is drawn and SwiftUI keeps only the first, so the reads wait for refresh().
    /// - Parameters:
    ///   - statsReads: the reads of saved history.
    ///   - quotes: the quotations to pick from.
    ///   - now: the clock the day streak and this week are read by.
    init(statsReads: HomeStatsReads, quotes: [HomeQuote], now: @escaping () -> Date) {
        self.statsReads = statsReads
        self.quotes = quotes
        self.now = now
    }

    /// The fewest answers a question needs before Home names it the weakest: below
    /// it, a percentage is noise.
    ///
    /// Used by: refresh(), through readHistoryStats(asOf:).
    static let weakestMinimumAnswers = 20

    /// The two drills under the one in front, in the drills' order; empty until
    /// Home is first shown.
    ///
    /// Used by: the Home drill list section.
    var otherDrills: [DrillPreset] {
        guard let heroDrill else { return [] }
        return DrillPreset.allCases.filter { $0 != heroDrill.drillPreset }
    }

    /// Reads the numbers and the last drill again, and picks a quotation.
    ///
    /// Used by: the Home screen, each time it appears and when a quiz cover over
    /// it closes.
    func refresh() {
        historyStats = readHistoryStats(asOf: now())
        heroDrill = readHeroDrill()
        quote = quotes.randomElement()
    }

    /// The stat strip's numbers. "No drills yet" only when the accuracy read
    /// found no answer.
    ///
    /// Used by: refresh().
    private func readHistoryStats(asOf now: Date) -> HistoryStats {
        let accuracy: HistoryRead<Accuracy>
        switch HistoryRead(catching: { try statsReads.overallAccuracy() }) {
        case .read(nil):          return .noHistory
        case .read(let found?):   accuracy = .read(found)
        case .failed:             accuracy = .failed
        }
        // ACCEPTED TRADE-OFF: one accuracy over every quiz type, so recognising a
        // word and writing one are mixed; telling them apart is the detailed stats screen's.
        return .numbers(
            dayStreak: HistoryRead { try statsReads.dayStreak(now) },
            answersThisWeek: HistoryRead { try statsReads.answersThisWeek(now) },
            accuracy: accuracy,
            weakest: HistoryRead { try statsReads.weakestCategory(Self.weakestMinimumAnswers) })
    }

    /// The drill in front: the last one played, else Sound verbs.
    ///
    /// Used by: refresh().
    private func readHeroDrill() -> HeroDrill {
        switch HistoryRead(catching: { try statsReads.lastDrillPreset() }) {
        case .read(let drill?):   return .lastPlayed(drill)
        case .read(nil):          return .noDrillYet
        case .failed:             return .lastDrillUnread
        }
    }
}
