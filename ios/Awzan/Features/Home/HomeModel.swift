// What Home shows: the numbers read from saved history, the drill in front, and the quotation.

import Foundation
import Observation
import SarfCore
import SarfQuiz

/// Home's numbers, its drill in front and its quotation, read again each time
/// Home is shown and after a quiz closes over it; and each drill's words,
/// found off the main thread, which a drill's Start puts up as a quiz.
///
///     model.refresh()
///     model.historyStats    .numbers(dayStreak: .read(5), questionsThisWeek: .read(86), …)
///     model.heroDrill       .lastPlayed(.mutall)
///     model.otherDrills     [.salim, .mazeed]
///     await model.start(.mutall)    // openQuiz(pool, .preset(.mutall))
///
/// Used by: the Home screen (makes one, once, in its state, and refreshes it),
/// AppModel.makeHomeModel, HomeModelTests, HomeModelDrillTests.
@MainActor @Observable
final class HomeModel {
    /// The stat strip's numbers as last read; nil until Home is first shown.
    private(set) var historyStats: HistoryStats?
    /// The drill in front as last read; nil until Home is first shown.
    private(set) var heroDrill: HeroDrill?
    /// The quotation under the drills, picked again each time Home is shown; nil
    /// until it first is.
    private(set) var quote: HomeQuote?
    /// Why a drill can't start. A drill missing here can, or will once its words
    /// are found.
    private(set) var cannotStart: [DrillPreset: CannotStartReason] = [:]

    @ObservationIgnored private let statsReads: HomeStatsReads
    @ObservationIgnored private let lexicon: LexiconService
    @ObservationIgnored private let conjugation: ConjugationService
    /// A function and not a list, because a setting can change it while the app is open.
    @ObservationIgnored private let playableTypes: @MainActor () -> [VerbType]
    @ObservationIgnored private let openQuiz: @MainActor (WordPool, SessionKind) -> QuizOpening
    @ObservationIgnored private let quotes: [HomeQuote]
    @ObservationIgnored private let now: () -> Date

    /// One drill's words being found, or found, for the plan they are of.
    private struct DrillWalk {
        let plan: QuizPlan
        let pool: Task<WordPool, Never>
    }

    /// Each drill's latest walk. A walk whose plan is no longer the drill's is replaced.
    @ObservationIgnored private var drillWalks: [DrillPreset: DrillWalk] = [:]
    /// Whether a Start is waiting for its words, so a second tap does nothing.
    @ObservationIgnored private var isStarting = false

    // CHOICE: the init reads and walks nothing. The Home screen makes a model each
    // time it is drawn and SwiftUI keeps only the first, so the work waits for refresh().
    /// - Parameters:
    ///   - statsReads: the reads of saved history.
    ///   - lexicon, conjugation: what each drill's words are found in.
    ///   - playableTypes: the verb types a drill may draw from, as they are now.
    ///   - openQuiz: puts a quiz drawn from a pool up over the tabs, and says what came of it.
    ///   - quotes: the quotations to pick from.
    ///   - now: the clock the day streak and this week are read by.
    init(statsReads: HomeStatsReads, lexicon: LexiconService, conjugation: ConjugationService,
         playableTypes: @escaping @MainActor () -> [VerbType],
         openQuiz: @escaping @MainActor (WordPool, SessionKind) -> QuizOpening,
         quotes: [HomeQuote], now: @escaping () -> Date) {
        self.statsReads = statsReads
        self.lexicon = lexicon
        self.conjugation = conjugation
        self.playableTypes = playableTypes
        self.openQuiz = openQuiz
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

    /// Reads the numbers and the last drill again, picks a quotation, and starts
    /// finding the words of any drill whose plan has changed, as when a setting
    /// releases a verb type.
    ///
    /// Used by: the Home screen, each time it appears and when a quiz cover over
    /// it closes.
    func refresh() {
        historyStats = readHistoryStats(asOf: now())
        heroDrill = readHeroDrill()
        quote = quotes.randomElement()
        for drill in DrillPreset.allCases {
            _ = currentWalk(of: drill)
        }
    }

    /// A drill's plan as it is now: five words to parse, from its verb types
    /// that are playable.
    ///
    ///     .salim    identify · madi, mudari · malum · raf · I · salim, mudaaf · fixed(5)
    ///
    /// Used by: the Home screen (the hero's pills), currentWalk(of:), HomeModelDrillTests.
    func plan(of drill: DrillPreset) -> QuizPlan {
        drill.plan(playableTypes: playableTypes())
    }

    /// Puts the drill up as a quiz, once its words are found. A drill whose plan
    /// admits no word, or whose words give no question, starts nothing and says why.
    ///
    /// Used by: the hero's Start and each list row's tap.
    func start(_ drill: DrillPreset) async {
        guard !isStarting else { return }
        isStarting = true
        defer { isStarting = false }
        let pool = await currentWalk(of: drill).value
        // The walk has already said why.
        guard pool.wordCount > 0 else { return }
        switch openQuiz(pool, .preset(drill)) {
        // A cover another tab put up while the walk ran: this Start is stale.
        case .opened, .anotherQuizShowing: break
        case .gaveNoQuestion:              cannotStart[drill] = .gaveNoQuestion
        }
    }

    /// The walk of the drill's words for its plan as it is now: the one under way
    /// or done, or a new one off the main thread. A walk that finds no word says so
    /// in `cannotStart`.
    ///
    /// Used by: refresh(), start(_:).
    private func currentWalk(of drill: DrillPreset) -> Task<WordPool, Never> {
        let plan = plan(of: drill)
        if let walk = drillWalks[drill], walk.plan == plan {
            return walk.pool
        }
        cannotStart[drill] = nil
        let lexicon = lexicon
        let conjugation = conjugation
        let pool = Task {
            let walked = await Self.walk(plan, lexicon: lexicon, conjugation: conjugation)
            // Only the latest walk says whether the drill can start.
            if walked.wordCount == 0, drillWalks[drill]?.plan == plan {
                cannotStart[drill] = .noWords
            }
            return walked
        }
        drillWalks[drill] = DrillWalk(plan: plan, pool: pool)
        return pool
    }

    // ACCEPTED TRADE-OFF: the three walks run at once when Home first appears.
    // Mazīd fīhi's is the widest, 11,312 words; a Start tapped before it ends waits for it.
    /// Every word a plan admits, found off the main actor.
    ///
    /// Used by: currentWalk(of:).
    @concurrent
    private nonisolated static func walk(_ plan: QuizPlan, lexicon: LexiconService,
                                         conjugation: ConjugationService) async -> WordPool {
        WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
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
            questionsThisWeek: HistoryRead { try statsReads.questionsThisWeek(now) },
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
