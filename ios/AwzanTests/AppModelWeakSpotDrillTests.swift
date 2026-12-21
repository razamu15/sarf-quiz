// A weak spot's drill as the app opens it: saved as a weak spot drill, the doer asked as its spot needs, and the stats model's drill reaching the cover.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards, a store of
/// history in memory, and a reset date kept in memory.
@MainActor
final class AppModelWeakSpotDrillTests {
    private let storageName = "AppModelWeakSpotDrillTests-\(UUID().uuidString)"
    private let settings: Settings
    private let app: AppModel
    private let arabicKeyboard = ["en-US", "ar"]

    init() throws {
        settings = Settings(defaults: try #require(UserDefaults(suiteName: storageName)))
        app = try AppModel.load(settings: settings, historyStore: ModelConfiguration(isStoredInMemoryOnly: true),
                                weakSpotsResetStore: WeakSpotsResetStoreInMemory())
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    private func spot(_ category: JudgementCategory, _ form: VerbForm) -> JudgementCategoryInForm {
        JudgementCategoryInForm(judgementCategory: category, form: form)
    }

    /// The spot's pool, its words found, or the test fails.
    private func pool(_ spot: JudgementCategoryInForm) throws -> WordPool {
        guard case .ready(let pool) = spot.drill(playableTypes: app.playableTypes, formsPlayed: [],
                                                 lexicon: app.lexicon, conjugation: app.conjugation) else {
            Issue.record("\(spot) gave no drill")
            throw CocoaError(.featureUnsupported)
        }
        return pool
    }

    // MARK: The doer style follows the spot

    /// A pool of the first-open setup (form, tense and the doer: three rows) and one with
    /// only the māḍī ticked (form and the doer: two rows), counted as Practice counts them.
    private func pools() throws -> (threeRows: WordPool, twoRows: WordPool) {
        let counter = SetupCounter(lexicon: app.lexicon, conjugation: app.conjugation)
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        let three = counter.count(draft.plan(playableTypes: app.playableTypes, covered: nil), doerQuestionChoice: .pronoun).pool
        draft.toggle(Tense.mudari)
        let two = counter.count(draft.plan(playableTypes: app.playableTypes, covered: nil), doerQuestionChoice: .pronoun).pool
        return (three, two)
    }

    /// Gender, Person and Number are asked by the split card alone; the doer row by
    /// the pronoun card alone; every other row follows the choice, resolved from its pool.
    @Test func theDoerStyleFollowsTheSpot() throws {
        let pools = try pools()
        for choice in DoerQuestionChoice.allCases {
            settings[.doerQuestionStyle] = choice
            for pool in [pools.threeRows, pools.twoRows] {
                for category in JudgementCategory.allCases {
                    let expected: DoerQuestionStyle
                    switch category {
                    case .gender, .person, .number: expected = .genderPersonNumber
                    case .doer:                     expected = .pronoun
                    default:                        expected = choice.resolved(for: pool)
                    }
                    #expect(AppModel.doerQuestionStyle(settings: settings, drilling: spot(category, .i), pool: pool) == expected,
                            "\(category) under \(choice)")
                }
                #expect(AppModel.doerQuestionStyle(settings: settings, drilling: nil, pool: pool) == choice.resolved(for: pool))
            }
        }
    }

    /// Auto reads the pool: three rows ask the pronoun, two split, for a spot that
    /// follows the choice and for no spot at all.
    @Test func autoResolvesFromTheSpotsPool() throws {
        let pools = try pools()
        settings[.doerQuestionStyle] = .decidedBySetup
        #expect(AppModel.doerQuestionStyle(settings: settings, drilling: spot(.tense, .i), pool: pools.threeRows) == .pronoun)
        #expect(AppModel.doerQuestionStyle(settings: settings, drilling: spot(.tense, .i), pool: pools.twoRows) == .genderPersonNumber)
        #expect(AppModel.doerQuestionStyle(settings: settings, drilling: nil, pool: pools.twoRows) == .genderPersonNumber)
        #expect(AppModel.doerQuestionStyle(settings: settings, drilling: spot(.doer, .i), pool: pools.twoRows) == .pronoun)
        #expect(AppModel.doerQuestionStyle(settings: settings, drilling: spot(.gender, .i), pool: pools.threeRows) == .genderPersonNumber)
    }

    /// A quiz opened from a pool holds the style the setting's choice resolves to for it.
    @Test func aQuizOpensWithTheStyleItsPoolResolves() throws {
        let pools = try pools()
        settings[.doerQuestionStyle] = .decidedBySetup
        #expect(app.openQuiz(drawingFrom: pools.twoRows, as: .custom) == .opened)
        #expect(try #require(app.quizCover).run.doerQuestionStyle == .genderPersonNumber)
    }

    /// A Gender spot's drill asks the doer split, though the setting says pronoun,
    /// and is saved as a weak spot's drill.
    @Test func aGenderSpotOpensWithTheDoerSplit() throws {
        settings[.doerQuestionStyle] = .pronoun
        let gender = spot(.gender, .i)
        #expect(app.openWeakSpotDrill(drawingFrom: try pool(gender), drilling: gender) == .opened)
        let cover = try #require(app.quizCover)
        #expect(cover.run.sessionKind == .drillTheWeakSpot)
        #expect(cover.run.doerQuestionStyle == .genderPersonNumber)
    }

    /// A doer spot's drill asks by pronoun, though the setting says split.
    @Test func aDoerSpotOpensWithThePronounCard() throws {
        settings[.doerQuestionStyle] = .genderPersonNumber
        let doer = spot(.doer, .i)
        #expect(app.openWeakSpotDrill(drawingFrom: try pool(doer), drilling: doer) == .opened)
        #expect(try #require(app.quizCover).run.doerQuestionStyle == .pronoun)
    }

    /// Any other spot asks the doer as the setting says.
    @Test func aTenseSpotFollowsTheSetting() throws {
        settings[.doerQuestionStyle] = .genderPersonNumber
        let tense = spot(.tense, .i)
        #expect(app.openWeakSpotDrill(drawingFrom: try pool(tense), drilling: tense) == .opened)
        #expect(try #require(app.quizCover).run.doerQuestionStyle == .genderPersonNumber)
    }

    /// With a cover already up the drill opens nothing.
    @Test func aDrillOverAnotherQuizOpensNothing() throws {
        let tense = spot(.tense, .i)
        #expect(app.openWeakSpotDrill(drawingFrom: try pool(tense), drilling: tense) == .opened)
        let first = try #require(app.quizCover)
        #expect(app.openWeakSpotDrill(drawingFrom: try pool(tense), drilling: tense) == .anotherQuizShowing)
        #expect(app.quizCover === first)
    }

    // MARK: Through the stats model

    /// Ten doer rows answered wrong on Form I, played through the app's own writer,
    /// with the setting on the split card: the stats model's Drill these now puts the
    /// drill up over the tabs, asking by pronoun.
    @Test func theStatsModelsDrillReachesTheCover() async throws {
        settings[.doerQuestionStyle] = .genderPersonNumber
        let answers = try (0..<10).map { index in
            try SampleAnswers.parseAnswer(wrong: [.doer], at: HistoryContainer.answeredAt + Double(index))
        }
        let session = try app.history.openSession(.custom, plan: HistoryContainer.practicePlan(),
                                                  startedAt: HistoryContainer.answeredAt)
        for answer in answers {
            try app.history.record(answer, in: session)
        }
        let stats = app.makeStatsModel()
        await stats.reload()
        guard case .read(let figures) = stats.load else {
            Issue.record("no figures: \(stats.load)")
            return
        }
        #expect(figures.weakSpots.rows.first?.judgementCategoryInForm == JudgementCategoryInForm(judgementCategory: .doer, form: .i))
        await stats.drillTheWorstSpot(installedKeyboardLanguages: arabicKeyboard)
        let cover = try #require(app.quizCover)
        #expect(cover.run.sessionKind == .drillTheWeakSpot)
        #expect(cover.run.doerQuestionStyle == .pronoun)
        #expect(stats.isQuizShowing)
    }
}
