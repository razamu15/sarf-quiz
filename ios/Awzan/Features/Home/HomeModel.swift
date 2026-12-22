// What Home shows: which Quick practice card, the drill its switch is on, which rows lead on, and the quotation.

import Foundation
import Observation
import SarfCore
import SarfQuiz

/// The last drill played, whether any answer is saved and the quotation, read again
/// each time Home is shown and after a quiz closes over it; which Quick practice card
/// shows, by what the student has covered; the drill its switch is on; and the words of
/// each quiz it can start, found off the main thread, which Start puts up.
///
///     model.refresh()
///     model.lastDrill             .played(.mutall)
///     model.quickPracticeDrill    .mutall, until the student moves the switch
///     model.destinations          [.practice, .tables, .stats]
///     model.quickPracticeCard     .threeDrills, or .oneTable(.past, of: …)
///     await model.start(.drill(.mutall))  // openQuiz(pool, .preset(.mutall))
///
/// Used by: the Home screen (makes one, once, in its state, and refreshes it),
/// AppModel.makeHomeModel; HomeModelTests, HomeModelDrillTests, HomeModelCoverageTests.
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
    /// Why a quick quiz can't start. One missing here can, or will once its words
    /// are found.
    private(set) var cannotStart: [HomeQuickQuiz: CannotStartReason] = [:]

    @ObservationIgnored private let historyReads: HomeHistoryReads
    @ObservationIgnored private let lexicon: LexiconService
    @ObservationIgnored private let conjugation: ConjugationService
    /// A function and not a list, because a setting can change it while the app is open.
    @ObservationIgnored private let playableTypes: @MainActor () -> [VerbType]
    /// What the student has covered, nil when they were never asked. A function, because it
    /// changes while the app is open.
    @ObservationIgnored private let coverage: @MainActor () -> Coverage?
    /// A function and not a value, because a setting can change it while the app is open.
    @ObservationIgnored private let offersStats: @MainActor () -> Bool
    @ObservationIgnored private let openQuiz: @MainActor (WordPool, SessionKind) -> QuizOpening
    @ObservationIgnored private let quotes: [HomeQuote]

    /// One quiz's words being found, or found, for the plan they are of.
    private struct QuickQuizWalk {
        let plan: QuizPlan
        let pool: Task<WordPool, Never>
    }

    /// Each quiz's latest walk. A walk whose plan is no longer the quiz's is replaced.
    @ObservationIgnored private var walks: [HomeQuickQuiz: QuickQuizWalk] = [:]
    /// Whether a Start is waiting for its words, so a second tap does nothing.
    @ObservationIgnored private var isStarting = false

    // CHOICE: the init reads and walks nothing. The Home screen makes a model each
    // time it is drawn and SwiftUI keeps only the first, so the work waits for refresh().
    /// - Parameters:
    ///   - historyReads: the reads of saved history.
    ///   - lexicon, conjugation: what each quiz's words are found in.
    ///   - playableTypes: the verb types a quiz may draw from, as they are now.
    ///   - coverage: what the student has covered, as it is now; nil when never asked.
    ///   - offersStats: whether the settings let the Stats page be reached, as they are now.
    ///   - openQuiz: puts a quiz drawn from a pool up over the tabs, and says what came of it.
    ///   - quotes: the quotations to pick from.
    init(historyReads: HomeHistoryReads, lexicon: LexiconService, conjugation: ConjugationService,
         playableTypes: @escaping @MainActor () -> [VerbType],
         coverage: @escaping @MainActor () -> Coverage?,
         offersStats: @escaping @MainActor () -> Bool,
         openQuiz: @escaping @MainActor (WordPool, SessionKind) -> QuizOpening,
         quotes: [HomeQuote]) {
        self.historyReads = historyReads
        self.lexicon = lexicon
        self.conjugation = conjugation
        self.playableTypes = playableTypes
        self.coverage = coverage
        self.offersStats = offersStats
        self.openQuiz = openQuiz
        self.quotes = quotes
    }

    /// The Quick practice card for what the student has covered now.
    ///
    /// Used by: the Home screen, findWords(); HomeQuickPracticeCardTests.
    var quickPracticeCard: HomeQuickPracticeCard {
        HomeQuickPracticeCard(coverage: coverage(), playableTypes: playableTypes())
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
    /// starts finding the words of any quiz whose plan has changed, as when a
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
        findWords()
    }

    /// Starts finding the words of each quiz the card can start, unless they are found or
    /// being found for the plan as it is now.
    ///
    /// Used by: refresh(); the Home screen, when what is covered changes over it.
    func findWords() {
        for quiz in quickPracticeCard.quizzes {
            _ = currentWalk(of: quiz)
        }
    }

    /// A quiz's plan as it is now: five words to parse, from the verb types that are
    /// playable. Nil for the mix of what is covered when the student was never asked.
    ///
    ///     .drill(.salim)   identify · madi, mudari · malum · raf · I · salim, mudaaf · fixed(5)
    ///     .coveredMix      identify · madi · malum · I · salim · commonVerbs · fixed(5)
    ///
    /// Used by: currentWalk(of:); AppModelHomeTests, HomeModelDrillTests, HomeModelCoverageTests.
    func plan(of quiz: HomeQuickQuiz) -> QuizPlan? {
        switch quiz {
        case .drill(let drill): drill.plan(playableTypes: playableTypes())
        case .coveredMix:       coverage()?.quickPracticePlan(playableTypes: playableTypes())
        }
    }

    /// Puts the quiz up, once its words are found. One whose plan admits no word, or
    /// whose words give no question, starts nothing and says why.
    ///
    /// Used by: Quick practice's Start, for the drill the switch is on or the mix of what
    /// is covered.
    func start(_ quiz: HomeQuickQuiz) async {
        guard !isStarting else { return }
        isStarting = true
        defer { isStarting = false }
        // No walk: a mix asked for with nothing ever covered, which no card offers.
        guard let pool = await currentWalk(of: quiz)?.value else { return }
        // The walk has already said why.
        guard pool.wordCount > 0 else { return }
        switch openQuiz(pool, quiz.sessionKind) {
        // A cover another tab put up while the walk ran: this Start is stale.
        case .opened, .anotherQuizShowing: break
        case .gaveNoQuestion:              cannotStart[quiz] = .gaveNoQuestion
        }
    }

    /// The walk of the quiz's words for its plan as it is now: the one under way
    /// or done, or a new one off the main thread. A walk that finds no word says so
    /// in `cannotStart`. Nil when the quiz has no plan.
    ///
    /// Used by: findWords(), start(_:).
    private func currentWalk(of quiz: HomeQuickQuiz) -> Task<WordPool, Never>? {
        guard let plan = plan(of: quiz) else { return nil }
        if let walk = walks[quiz], walk.plan == plan {
            return walk.pool
        }
        cannotStart[quiz] = nil
        let lexicon = lexicon
        let conjugation = conjugation
        let pool = Task {
            let walked = await Self.walk(plan, lexicon: lexicon, conjugation: conjugation)
            // Only the latest walk says whether the quiz can start.
            if walked.wordCount == 0, walks[quiz]?.plan == plan {
                cannotStart[quiz] = .noWords
            }
            return walked
        }
        walks[quiz] = QuickQuizWalk(plan: plan, pool: pool)
        return pool
    }

    // ACCEPTED TRADE-OFF: the three drills' walks run at once when Home first appears.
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
