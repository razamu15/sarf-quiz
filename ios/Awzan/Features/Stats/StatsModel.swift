// What the stats segment shows: one read of saved history, worked out off the main thread, how many mistake cards show, resetting weak spots, and Drill these now.

import Foundation
import Observation
import SarfCore
import SarfQuiz

/// The stats segment's numbers, read again each time it appears and when a quiz
/// over it closes; whether every mistake card shows; the reset of the mistakes and weak spots; and the
/// weakest spot's drill, its words found off the main thread, which Drill these now
/// puts up as a quiz.
///
///     await model.reload()
///     model.load               .read(figures): 41 quizzes · 934 questions · …
///     model.showAllMistakes()  every mistake card, not only the first three
///     await model.drillTheWorstSpot(installedKeyboardLanguages: ["ar"])   openWeakSpotDrill(pool, voice · VII)
///
/// Used by: StatsSegment, AppModel.makeStatsModel, StatsModelTests,
/// StatsModelDrillTests, StatsSnapshotTimingTests.
@MainActor @Observable
final class StatsModel {
    /// The segment's numbers as last read.
    private(set) var load: Load = .loading
    /// Drill these now; nil while there is no weak spot.
    private(set) var worstSpotDrill: WorstSpotDrill?
    /// Whether the question before a reset is on screen.
    private(set) var isAskingToResetWeakSpots = false
    /// Whether Show all was tapped under the mistake cards. A reload keeps it.
    private(set) var showsAllMistakes = false

    @ObservationIgnored private let readHistory: @MainActor () async throws -> StatsSnapshot
    @ObservationIgnored private let weakSpotsReset: WeakSpotsReset
    @ObservationIgnored private let lexicon: LexiconService
    @ObservationIgnored private let conjugation: ConjugationService
    /// A function and not a list, because a setting can change it while the app is open.
    @ObservationIgnored private let playableTypes: @MainActor () -> [VerbType]
    @ObservationIgnored private let openWeakSpotDrill: @MainActor (WordPool, JudgementCategoryInForm) -> QuizOpening
    @ObservationIgnored private let quizIsShowing: @MainActor () -> Bool
    /// A function and not a word, because the setting can change while the app is open.
    let doerRowName: @MainActor () -> DoerRowName
    @ObservationIgnored private let now: () -> Date

    /// The read the figures came from, kept to count the weak spots again after a reset.
    @ObservationIgnored private var snapshot: StatsSnapshot?
    /// The latest load. An earlier one that lands after it is dropped.
    @ObservationIgnored private var loadNumber = 0
    /// The weakest spot's words being found, or found.
    @ObservationIgnored private var worstSpotWalk: (spot: JudgementCategoryInForm, drill: Task<WeakSpotDrill, Never>)?

    // MARK: The segment's numbers, as data

    /// The fewest answers a judgement category needs in one form to be a weak spot.
    nonisolated static let weakSpotMinimumAnswers = 10
    /// How many weak spots are listed.
    nonisolated static let weakSpotCount = 3
    // CHOICE: three cards before Show all, as the reviewed mockup has them: the rest
    // are a tap away, so the map stays near the top.
    /// How many mistake cards show before Show all.
    nonisolated static let mistakeCardsShownFirst = 3
    /// How many mistakes Show all lists at most.
    nonisolated static let mistakeCount = 12

    // CHOICE: the init reads nothing; the segment calls reload() each time it appears.
    /// - Parameters:
    ///   - readHistory: reads one snapshot of history, off the main actor.
    ///   - weakSpotsReset: the date weak spots count from.
    ///   - lexicon, conjugation: what the weakest spot's words are found in.
    ///   - playableTypes: the verb types a drill may draw from, as they are now.
    ///   - openWeakSpotDrill: puts the weakest spot's drill up over the tabs.
    ///   - quizIsShowing: whether a quiz cover is up now.
    ///   - doerRowName: the word on the doer's row, as the setting says now.
    ///   - now: the clock a reset is dated by.
    init(readHistory: @escaping @MainActor () async throws -> StatsSnapshot,
         weakSpotsReset: WeakSpotsReset, lexicon: LexiconService, conjugation: ConjugationService,
         playableTypes: @escaping @MainActor () -> [VerbType],
         openWeakSpotDrill: @escaping @MainActor (WordPool, JudgementCategoryInForm) -> QuizOpening,
         quizIsShowing: @escaping @MainActor () -> Bool, doerRowName: @escaping @MainActor () -> DoerRowName,
         now: @escaping () -> Date) {
        self.readHistory = readHistory
        self.weakSpotsReset = weakSpotsReset
        self.lexicon = lexicon
        self.conjugation = conjugation
        self.playableTypes = playableTypes
        self.openWeakSpotDrill = openWeakSpotDrill
        self.quizIsShowing = quizIsShowing
        self.doerRowName = doerRowName
        self.now = now
    }

    /// Whether a quiz cover is up, read so the segment can read history again once it closes.
    ///
    /// Used by: StatsSegment.
    var isQuizShowing: Bool { quizIsShowing() }

    /// Reads history again, off the main actor, and works out every number from
    /// it. While it runs the segment says so and shows no earlier number.
    ///
    /// Used by: StatsSegment, each time it appears and when a quiz over it closes.
    func reload() async {
        loadNumber += 1
        let number = loadNumber
        load = .loading
        snapshot = nil
        setWorstSpotWalk(nil)
        let countFrom = weakSpotsReset.countFrom
        let read: StatsSnapshot
        do {
            read = try await readHistory()
        } catch {
            guard number == loadNumber else { return }
            load = .failed
            return
        }
        guard !read.verdictRows.isEmpty else {
            guard number == loadNumber else { return }
            load = .noHistory
            return
        }
        let figures = await Self.figures(from: read, countedFrom: countFrom)
        // A later reload has started: its numbers are the ones to show.
        guard number == loadNumber else { return }
        snapshot = read
        load = .read(figures)
        prepareTheWorstSpot(of: figures)
    }

    /// Show all under the mistake cards: every mistake on record shows as a card.
    ///
    /// Used by: the mistakes section.
    func showAllMistakes() {
        showsAllMistakes = true
    }

    // MARK: Resetting the mistakes and weak spots

    // FUTURE FIX, reset names: askToReset…, cancelReset… and confirmResetWeakSpots still say
    // weak spots, though the reset now clears the common mistakes too. Rename them with
    // `isAskingToResetWeakSpots` in one commit.

    /// The reset button's tap: asks first.
    ///
    /// Used by: the weak spots section.
    func askToResetWeakSpots() {
        isAskingToResetWeakSpots = true
    }

    /// Cancel, or the question going away unanswered.
    ///
    /// Used by: StatsSegment's confirmation.
    func cancelResetWeakSpots() {
        isAskingToResetWeakSpots = false
    }

    // CHOICE: the figures are counted again from the snapshot already read, on the
    // main thread: after a reset only answers given from now on count, so the pass
    // compares dates and tallies next to nothing.
    /// Reset: the common mistakes, weak spots, map and pronoun chart count only
    /// answers given from now on. No answer is deleted, and the totals do not change.
    ///
    /// Used by: StatsSegment's confirmation.
    func confirmResetWeakSpots() {
        isAskingToResetWeakSpots = false
        let resetAt = now()
        weakSpotsReset.reset(at: resetAt)
        guard let snapshot, case .read(let figures) = load else { return }
        let counted = figures.counting(from: resetAt, in: snapshot)
        load = .read(counted)
        prepareTheWorstSpot(of: counted)
    }

    // MARK: Drill these now

    /// The line under Drill these now: why it is off, else which spot it drills.
    /// Nil while there is no weak spot.
    ///
    /// Used by: the weak spots section.
    var drillLine: String? {
        guard let worstSpotDrill, case .read(let figures) = load,
              let spot = figures.weakSpots.rows.first?.judgementCategoryInForm else { return nil }
        let doerRowName = doerRowName()
        return worstSpotDrill.explanation(drilling: spot, doerRowName: doerRowName)
            ?? StatsWording.drillsTheWeakest(spot, doerRowName: doerRowName)
    }

    /// Puts the weakest spot's drill up as a quiz, once its words are found. A
    /// Write the word drill on a phone with no Arabic keyboard starts nothing and
    /// answers so. A spot its words can't ask, or whose words give no question,
    /// starts nothing and says why. A second tap while it starts does nothing.
    ///
    ///     voice · VII, Break down the word     openWeakSpotDrill(pool, voice · VII)   showedItself
    ///     produce · II, no Arabic keyboard     nothing opened                         needsArabicKeyboard
    ///
    /// Used by: the weak spots section's Drill these now, through StatsSegment.
    @discardableResult
    func drillTheWorstSpot(installedKeyboardLanguages: [String]) async -> DrillTheseNowOutcome {
        guard worstSpotDrill == .canStart, let walk = worstSpotWalk else { return .showedItself }
        worstSpotDrill = .starting
        let drill = await walk.drill.value
        // A reload or a reset has found another spot since.
        guard worstSpotWalk?.drill == walk.drill else { return .showedItself }
        switch drill {
        case .cannotDrill(let reason):
            worstSpotDrill = .cannotDrill(reason)
        case .ready(let pool):
            if pool.plan.quizType.needsArabicKeyboard(installedKeyboardLanguages: installedKeyboardLanguages) {
                worstSpotDrill = .canStart
                return .needsArabicKeyboard
            }
            switch openWeakSpotDrill(pool, walk.spot) {
            // A cover another tab put up while the words were found: this tap is stale.
            case .opened, .anotherQuizShowing: worstSpotDrill = .canStart
            case .gaveNoQuestion:              worstSpotDrill = .gaveNoQuestion
            }
        }
        return .showedItself
    }

    // CHOICE, the forms a Form spot is drilled beside: the forms the student mixed
    // up with the spot's form on that same row, either way round, read from the
    // mistakes on record. Answering VIII for Form VII words, or VII for Form VIII
    // words, drills VII beside VIII. With no such mistake on record the spot can't
    // be drilled yet. Only the Form row and Which form it is from are answered with
    // forms, so for any other spot this is empty, and its drill reads none.
    /// The forms to drill beside the spot's.
    ///
    ///     form · VII, mistakes: picked {VIII} wanted {VII}, picked {VII} wanted {X}   →   {VIII, X}
    ///     voice · VII                                                                  →   {}
    ///
    /// Used by: prepareTheWorstSpot(of:); StatsModelDrillTests.
    nonisolated static func formsPlayed(beside spot: JudgementCategoryInForm, mistakes: ConfusionPairs) -> Set<VerbForm> {
        var forms: Set<VerbForm> = []
        for pairCount in mistakes.pairCounts {
            guard case .keys(let category, let picked, let wanted) = pairCount.confusionPair,
                  category == spot.judgementCategory else { continue }
            let pickedForms = Set(picked.compactMap(Self.form(of:)))
            let wantedForms = Set(wanted.compactMap(Self.form(of:)))
            if wantedForms.contains(spot.form) { forms.formUnion(pickedForms) }
            if pickedForms.contains(spot.form) { forms.formUnion(wantedForms) }
        }
        forms.remove(spot.form)
        return forms
    }

    /// The form a key names; nil for a key of any other kind.
    ///
    /// Used by: formsPlayed(beside:mistakes:).
    private nonisolated static func form(of key: OptionKey) -> VerbForm? {
        guard case .form(let form) = key else { return nil }
        return form
    }

    /// Starts finding the weakest spot's words, off the main thread, so its button
    /// can say why it is off before it is tapped. No weak spot, no drill.
    ///
    /// Used by: reload(), confirmResetWeakSpots().
    private func prepareTheWorstSpot(of figures: Figures) {
        guard let worst = figures.weakSpots.rows.first else {
            setWorstSpotWalk(nil)
            return
        }
        let spot = worst.judgementCategoryInForm
        let formsPlayed = Self.formsPlayed(beside: spot, mistakes: figures.mistakes)
        let playableTypes = playableTypes()
        let lexicon = lexicon
        let conjugation = conjugation
        let drill = Task {
            await Self.drill(spot, playableTypes: playableTypes, formsPlayed: formsPlayed,
                             lexicon: lexicon, conjugation: conjugation)
        }
        setWorstSpotWalk((spot, drill))
        Task {
            // Only the latest walk turns the button off, and not while a tap is starting it.
            if case .cannotDrill(let reason) = await drill.value, worstSpotWalk?.drill == drill,
               worstSpotDrill == .canStart {
                worstSpotDrill = .cannotDrill(reason)
            }
        }
    }

    /// Replaces the weakest spot's walk, and its button with it.
    ///
    /// Used by: reload(), prepareTheWorstSpot(of:).
    private func setWorstSpotWalk(_ walk: (spot: JudgementCategoryInForm, drill: Task<WeakSpotDrill, Never>)?) {
        worstSpotWalk = walk
        worstSpotDrill = walk == nil ? nil : .canStart
    }

    /// Every number of the segment, worked out off the main actor.
    ///
    /// Used by: reload().
    @concurrent
    private nonisolated static func figures(from snapshot: StatsSnapshot, countedFrom: Date?) async -> Figures {
        Figures(snapshot: snapshot, countedFrom: countedFrom)
    }

    /// The spot's drill with its words found, off the main actor.
    ///
    /// Used by: prepareTheWorstSpot(of:).
    @concurrent
    private nonisolated static func drill(_ spot: JudgementCategoryInForm, playableTypes: [VerbType],
                                          formsPlayed: Set<VerbForm>, lexicon: LexiconService,
                                          conjugation: ConjugationService) async -> WeakSpotDrill {
        spot.drill(playableTypes: playableTypes, formsPlayed: formsPlayed, lexicon: lexicon, conjugation: conjugation)
    }
}
