// What Home shows: the drill the Quick practice switch is on, which rows lead on, and the quotation.

import Foundation
import Observation
import SarfCore
import SarfQuiz

/// The last drill played, whether any answer is saved and the quotation, read again
/// each time Home is shown and after a quiz closes over it; the drill the Quick
/// practice switch is on; and each drill's words, found off the main thread, which
/// Start puts up as a quiz.
///
///     model.refresh()
///     model.lastDrill             .played(.mutall)
///     model.quickPracticeDrill    .mutall, until the student moves the switch
///     model.destinations          [.practice, .tables, .stats]
///     await model.start(.mutall)  // openQuiz(pool, .preset(.mutall))
///
/// Used by: the Home screen (makes one, once, in its state, and refreshes it),
/// AppModel.makeHomeModel, the welcome screen's model (for Sound verbs' Start),
/// HomeModelTests, HomeModelDrillTests.
@MainActor @Observable
final class HomeModel {
    /// The last drill played, as last read; nil until Home is first shown.
    private(set) var lastDrill: LastDrill?
    /// The drill the Quick practice switch is on, which its Start starts; nil until
    /// Home is first shown. The switch sets it.
    var quickPracticeDrill: DrillPreset?
    /// Whether any answer is saved, as last read; nil until Home is first shown.
    private(set) var savedAnswers: SavedAnswers?
    /// The quotation at the foot of Home, picked again each time Home is shown; nil
    /// until it first is.
    private(set) var quote: HomeQuote?
    /// Why a drill can't start. A drill missing here can, or will once its words
    /// are found.
    private(set) var cannotStart: [DrillPreset: CannotStartReason] = [:]

    @ObservationIgnored private let historyReads: HomeHistoryReads
    @ObservationIgnored private let lexicon: LexiconService
    @ObservationIgnored private let conjugation: ConjugationService
    /// A function and not a list, because a setting can change it while the app is open.
    @ObservationIgnored private let playableTypes: @MainActor () -> [VerbType]
    /// A function and not a value, because a setting can change it while the app is open.
    @ObservationIgnored private let offersStats: @MainActor () -> Bool
    @ObservationIgnored private let openQuiz: @MainActor (WordPool, SessionKind) -> QuizOpening
    @ObservationIgnored private let quotes: [HomeQuote]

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
    ///   - historyReads: the reads of saved history.
    ///   - lexicon, conjugation: what each drill's words are found in.
    ///   - playableTypes: the verb types a drill may draw from, as they are now.
    ///   - offersStats: whether the settings let the Stats page be reached, as they are now.
    ///   - openQuiz: puts a quiz drawn from a pool up over the tabs, and says what came of it.
    ///   - quotes: the quotations to pick from.
    init(historyReads: HomeHistoryReads, lexicon: LexiconService, conjugation: ConjugationService,
         playableTypes: @escaping @MainActor () -> [VerbType],
         offersStats: @escaping @MainActor () -> Bool,
         openQuiz: @escaping @MainActor (WordPool, SessionKind) -> QuizOpening,
         quotes: [HomeQuote]) {
        self.historyReads = historyReads
        self.lexicon = lexicon
        self.conjugation = conjugation
        self.playableTypes = playableTypes
        self.offersStats = offersStats
        self.openQuiz = openQuiz
        self.quotes = quotes
    }

    /// The rows under Quick practice, top to bottom. Build your own quiz and Look up
    /// a verb are always there; See my weak spots only while the Stats page is
    /// offered and at least one answer is saved.
    ///
    ///     a fresh install              [.practice, .tables]
    ///     one card answered            [.practice, .tables, .stats]
    ///
    /// Used by: the Home destinations section; HomeModelTests.
    var destinations: [HomeDestination] {
        HomeDestination.allCases.filter(isShown)
    }

    /// Whether a destination's row is on Home.
    ///
    /// Used by: destinations.
    private func isShown(_ destination: HomeDestination) -> Bool {
        switch destination {
        case .practice, .tables:
            return true
        case .stats:
            // The page's own gate: with it shut, the row would lead nowhere.
            guard offersStats() else { return false }
            switch savedAnswers {
            case .atLeastOne?: return true
            case .noneYet?:    return false
            // CHOICE: a count that could not be read shows no row. Home can't say there
            // is anything to see; More's row still opens the page.
            case .unread?:     return false
            // Not read yet: Home has not been shown.
            case nil:          return false
            }
        }
    }

    /// Reads the last drill and the saved answers again, picks a quotation, and
    /// starts finding the words of any drill whose plan has changed, as when a
    /// setting releases a verb type. The switch moves to the last drill only when
    /// that has changed, so a drill the student picked stays picked across tabs.
    ///
    /// Used by: the Home screen, each time it appears and when a quiz cover over
    /// it closes.
    func refresh() {
        let readDrill = readLastDrill()
        // The first read, or a drill played since the last one.
        if readDrill != lastDrill {
            quickPracticeDrill = readDrill.quickPracticeDrill
        }
        lastDrill = readDrill
        savedAnswers = readSavedAnswers()
        quote = quotes.randomElement()
        for drill in DrillPreset.allCases {
            _ = currentWalk(of: drill)
        }
    }

    /// Starts finding one drill's words, as refresh() does for each, so `cannotStart`
    /// says soon whether it can start, before its Start is tapped.
    ///
    /// Used by: the welcome screen's model, for Start my first drill; WelcomeModelTests.
    func findWords(of drill: DrillPreset) {
        _ = currentWalk(of: drill)
    }

    /// A drill's plan as it is now: five words to parse, from its verb types
    /// that are playable.
    ///
    ///     .salim    identify · madi, mudari · malum · raf · I · salim, mudaaf · fixed(5)
    ///
    /// Used by: currentWalk(of:); AppModelHomeTests, HomeModelDrillTests.
    func plan(of drill: DrillPreset) -> QuizPlan {
        drill.plan(playableTypes: playableTypes())
    }

    /// Puts the drill up as a quiz, once its words are found. A drill whose plan
    /// admits no word, or whose words give no question, starts nothing and says why.
    ///
    /// Used by: Quick practice's Start, for the drill the switch is on; the welcome
    /// screen's Start my first drill, for Sound verbs.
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
    // Mazīd fīhi's is the widest, 18,340 words in both voices; a Start tapped before it ends waits for it.
    /// Every word a plan admits, found off the main actor.
    ///
    /// Used by: currentWalk(of:).
    @concurrent
    private nonisolated static func walk(_ plan: QuizPlan, lexicon: LexiconService,
                                         conjugation: ConjugationService) async -> WordPool {
        WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
    }

    /// The last drill played: a drill, none yet, or a read that failed.
    ///
    /// Used by: refresh().
    private func readLastDrill() -> LastDrill {
        do {
            if let drill = try historyReads.lastDrillPreset() {
                return .played(drill)
            }
            return .noDrillYet
        } catch {
            return .unread
        }
    }

    /// Whether any answer is saved: at least one, none yet, or a read that failed.
    ///
    /// Used by: refresh().
    private func readSavedAnswers() -> SavedAnswers {
        do {
            return try historyReads.storedQuestionCount() > 0 ? .atLeastOne : .noneYet
        } catch {
            return .unread
        }
    }
}
