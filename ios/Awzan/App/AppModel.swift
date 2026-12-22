// What the whole app shares: the verbs, the settings, saved history, the selected
// tab, what each tab has pushed, and each tab's own state.

import Foundation
import Observation
import SarfCore
import SarfQuiz
import SwiftData

/// Holds the one lexicon, the one conjugation service, the one `Settings` and
/// the one store of saved history, and answers which verb types can be drilled.
///
///     let model = try AppModel.load()
///     model.playableTypes        // sālim, muḍāʿaf, mithāl, ajwaf, nāqiṣ, until mahmūz is released
///
/// Used by: AwzanApp (makes it once), RootView and every screen's model.
@MainActor @Observable
final class AppModel {
    let settings: Settings
    let lexicon: LexiconService
    let conjugation: ConjugationService

    /// The one store of saved history, kept on this device only. Held for as
    /// long as the app runs, since the history service's context needs it.
    let historyContainer: ModelContainer

    // CHOICE: the app model holds the history service as well as its store, so
    // every run's recorder saves through the same one.
    /// The one writer of saved history. Each quiz run's recorder saves through it.
    let history: HistoryService

    /// Every number Home, Results and More read from saved history, counted from
    /// the same store's rows, in the phone's calendar.
    let stats: StatsService

    /// When the student last reset the mistakes and weak spots, kept on this device.
    /// Delete my history clears it.
    let weakSpotsReset: WeakSpotsReset

    /// What starts every quiz run: a new history recorder for each, the system's
    /// random source and clock. Each cover is handed it, for its replays.
    let quizRunStarter: QuizRunStarter

    /// The Tables tab's choices. They last as long as the app is open.
    let tables: TablesModel

    /// The Practice tab's draft and its count. They last as long as the app is
    /// open; the draft starts at the default quiz length of launch.
    let practice: PracticeModel

    /// The More tab's Your data: how much history is stored, and deleting it.
    /// It lasts as long as the app is open.
    let moreHistory: MoreHistoryModel

    /// The tab on screen, or the one a sideways swipe is settling on. The tab bar,
    /// the pager and the launch switch all go through it. It lasts as long as the
    /// app is open.
    var selectedTab: AppTab = .home

    /// What Home and More have pushed over their screens. A tab pages sideways
    /// only while it is at its root.
    let tabStacks: TabStacks

    /// The quiz cover over the tabs, or nil when none is up. `openQuiz` puts
    /// one up; the cover takes itself down, at Done or Quit.
    var quizCover: QuizCover?

    /// What the student has seen of the welcome screen and the quiz callouts, kept on
    /// this device.
    let guidesSeen: GuidesSeen

    /// The welcome screen over everything, or nil when it is not up. Up at launch until
    /// it has been left once; More's How it works puts it up again.
    var welcome: WelcomeVisit?

    /// The Practice tour over the tabs, or nil before the first visit to Practice.
    /// It stays once ended, with its ending.
    var practiceGuide: PracticeGuide?

    /// What the student has covered, kept on this device. Its `coverage` is nil until they
    /// have been asked.
    let coverage: CoverageStore

    /// The words that show what each table is, on every coverage screen.
    let coverageExamples: CoverageExamples

    /// The coverage questions over everything, or nil when they are not up. Up once the
    /// welcome has been left and until a coverage is saved; openCoverageList() puts the
    /// list up again.
    var coverageVisit: CoverageVisit?

    /// Whether the guides may show in this launch. Only a debug launch switch holds
    /// them back.
    private(set) var guidesInThisLaunch = GuidesInThisLaunch.shownUntilSeen

    private init(settings: Settings, lexicon: LexiconService, conjugation: ConjugationService,
                 practiceFirstCount: PracticeFirstCount,
                 historyContainer: ModelContainer, weakSpotsReset: WeakSpotsReset, guidesSeen: GuidesSeen,
                 coverage: CoverageStore) {
        self.settings = settings
        self.guidesSeen = guidesSeen
        welcome = WelcomeVisit.atLaunch(seen: guidesSeen.welcomeExit)
        coverageVisit = CoverageVisit.atLaunch(seen: guidesSeen.welcomeExit, coverage: coverage.coverage,
                                               inThisLaunch: .shownUntilSeen)
        self.lexicon = lexicon
        self.conjugation = conjugation
        self.coverage = coverage
        coverageExamples = CoverageExamples.make(lexicon: lexicon, conjugation: conjugation)
        self.historyContainer = historyContainer
        let history = HistoryService(context: historyContainer.mainContext)
        self.history = history
        let stats = StatsService(context: historyContainer.mainContext, calendar: .autoupdatingCurrent)
        self.stats = stats
        self.weakSpotsReset = weakSpotsReset
        let tabStacks = TabStacks(settings: settings)
        self.tabStacks = tabStacks
        quizRunStarter = QuizRunStarter(makeRecorder: { HistoryRecorder(history: history) },
                                        random: SystemRandomNumberGenerator(), now: Date.init)
        // The date the figures count from goes with the answers it dated, once they are gone.
        // Home's pushed Stats page is popped too: it is kept alive under the other tabs and would
        // go on showing the figures it read before.
        moreHistory = MoreHistoryModel(countStoredQuestions: stats.storedQuestionCount,
                                       deleteAllHistory: {
                                           try history.deleteAllHistory()
                                           weakSpotsReset.clear()
                                           tabStacks.popToRoot(.home)
                                       })
        tables = TablesModel(lexicon: lexicon, conjugation: conjugation,
                             comparesCharts: { settings[.compareCharts] }) {
            Self.playableTypes(settings: settings, lexicon: lexicon, conjugation: conjugation)
        }
        let counter = SetupCounter(lexicon: lexicon, conjugation: conjugation)
        practice = PracticeModel(
            draft: .firstOpen(length: settings[.defaultQuizLength].planLength),
            counter: counter,
            firstCount: practiceFirstCount,
            playableTypes: { Self.playableTypes(settings: settings, lexicon: lexicon, conjugation: conjugation) },
            doerQuestionChoice: { Self.doerQuestionChoice(settings: settings) },
            coverage: { coverage.coverage },
            recount: counter.recount)
    }

    // CHOICE: the store is a parameter, so a test can save without touching the
    // simulator's store. The default says it is never synced, though with no
    // iCloud entitlement it couldn't be. Its file is SwiftData's own default,
    // `default.store` in Application Support: a stored name, pinned by a test.
    // The weak spots' reset date and the guides' seen facts are kept in the app's
    // UserDefaults, unless a test hands in a store of its own.
    // CHOICE: the coverage is the other way round, in memory unless the app hands in the
    // device's, so no test or preview reads what a student on this simulator covered.
    /// Loads the `lexicon` named, then the conjugation service for it, from what
    /// is bundled, and opens the store of saved history that `historyStore`
    /// describes: the one on this device, unless a test hands in another, in
    /// memory or in a file of its own. Fails if the lexicon file is wrong, if the
    /// reference set's corpus was not made from it, or if the store can't be opened.
    ///
    /// The engines' reference set and a first Practice count made at once, unless
    /// told otherwise, so tests and previews keep the 166 roots their expectations
    /// were written against and a count to read straight away.
    ///
    /// On the main thread, before the first screen (a debug build, simulator): the
    /// imported lexicon decodes in about 80 ms; the reference set and its corpus in
    /// about 155 ms. The imported lexicon's first Practice count, 270 ms, is why the
    /// app makes that one off the main actor.
    /// Used by: AwzanApp (the imported lexicon, the first count off the main actor, the device's coverage),
    /// and the tests (with their own `Settings`, and some with a store of their own).
    static func load(
        lexicon bundledLexicon: BundledLexicon = .engineReferenceSet,
        practiceFirstCount: PracticeFirstCount = .atOnce,
        settings: Settings = Settings(),
        historyStore: ModelConfiguration = ModelConfiguration(cloudKitDatabase: .none),
        weakSpotsResetStore: any WeakSpotsResetStore = UserDefaults.standard,
        guidesSeenStore: any GuidesSeenStore = UserDefaults.standard,
        coverageStore: any CoverageStorage = CoverageStorageInMemory()
    ) throws -> AppModel {
        let lexicon = try LexiconService.load(bundledLexicon)
        let conjugation = try ConjugationService.load(for: bundledLexicon)
        // CHOICE: a store that can't be opened stops the startup, as a broken
        // lexicon does, rather than show no history.
        let historyContainer = try ModelContainer(for: Schema(versionedSchema: HistorySchemaV1.self),
                                                  configurations: historyStore)
        return AppModel(settings: settings, lexicon: lexicon, conjugation: conjugation,
                        practiceFirstCount: practiceFirstCount, historyContainer: historyContainer, weakSpotsReset: WeakSpotsReset(store: weakSpotsResetStore),
                        guidesSeen: GuidesSeen(store: guidesSeenStore),
                        coverage: CoverageStore(storage: coverageStore))
    }

    /// Keeps the welcome screen, the coverage questions and the quiz callouts off for this
    /// launch, saving nothing.
    ///
    /// Used by: AppRoot, when a debug launch switch opens the app for a screenshot;
    /// WelcomeVisitTests, CoverageVisitTests.
    func holdGuidesBack() {
        guidesInThisLaunch = .heldBack
        welcome = nil
        coverageVisit = nil
    }

    /// Puts a tab back as it is when first opened, after a second tap on it at its
    /// own screen. Only Tables has anything to put back: its empty search.
    ///
    /// Used by: RootView, for the pager's second tap; AppModelTests.
    func startOver(_ tab: AppTab) {
        switch tab {
        case .tables:                 tables.startOver()
        case .home, .practice, .more: break
        }
    }

    /// The verb types a student can drill: stocked in the lexicon, with an
    /// engine, and not held back by a setting. The quiz is handed this list and
    /// never sees the settings.
    ///
    /// Used by: Tables' search, Practice's setup, Home's drills, the stats
    /// segment's Drill these now.
    var playableTypes: [VerbType] {
        Self.playableTypes(settings: settings, lexicon: lexicon, conjugation: conjugation)
    }

    /// The one place the settings, the lexicon and the engines are put together.
    /// A static function so `init` can hand it to the screens' models before
    /// `self` exists.
    private static func playableTypes(
        settings: Settings, lexicon: LexiconService, conjugation: ConjugationService
    ) -> [VerbType] {
        lexicon.availableTypes(gate: ContentGate(from: settings), conjugation: conjugation)
    }
}
