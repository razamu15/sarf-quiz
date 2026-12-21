// Home's mix of what is covered, over the real lexicon: Start opens its own pool as that mix, a changed coverage is walked again, and a mix with no word says why.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Home's mix of what is covered")
struct HomeModelCoverageTests {
    private let rig: HomeRig
    private let covered = CoverageStore(storage: CoverageStorageInMemory())
    private let quizzes = OpenedQuizzes()

    init() throws {
        rig = try HomeRig()
    }

    @MainActor
    private final class OpenedQuizzes {
        var opened: [(pool: WordPool, sessionKind: SessionKind)] = []

        func open(_ pool: WordPool, _ sessionKind: SessionKind) -> QuizOpening {
            opened.append((pool, sessionKind))
            return .opened
        }
    }

    private func model() throws -> HomeModel {
        let shipped = rig.shippedTypes
        let covered = covered
        return rig.model(reads: try rig.reads(), playableTypes: { shipped }, coverage: { covered.coverage },
                         openQuiz: quizzes.open)
    }

    /// Start plays the coverage's own five words to parse, saved as the mix.
    @Test(arguments: [StudentLevel.beginner, .intermediate])
    func startPlaysWhatIsCovered(_ level: StudentLevel) async throws {
        let coverage = Coverage.startingPoint(for: level)
        covered.set(coverage)
        let model = try model()
        model.refresh()
        await model.start(.coveredMix)
        try #require(quizzes.opened.count == 1)
        #expect(quizzes.opened[0].sessionKind == .coveredMix)
        #expect(quizzes.opened[0].pool.plan == coverage.quickPracticePlan(playableTypes: rig.shippedTypes))
        #expect(quizzes.opened[0].pool.wordCount > 0)
        #expect(model.cannotStart[.coveredMix] == nil)
    }

    /// A table added while Home is up is in the next Start.
    @Test func aTableAddedIsWalkedAgain() async throws {
        covered.set(.startingPoint(for: .beginner))
        let model = try model()
        model.refresh()
        await model.start(.coveredMix)
        covered.update { $0.cover(.present) }
        model.findWords()
        await model.start(.coveredMix)
        #expect(quizzes.opened.map(\.pool.plan.tenses) == [[.madi], [.madi, .mudari]])
    }

    /// A coverage with no form has no word, until it has one again.
    @Test func aMixWithNoWordSaysSoUntilItHasOne() async throws {
        covered.set(Coverage(tables: [.past], verbs: .verbTypes([.salim]), forms: []))
        let model = try model()
        model.refresh()
        await model.start(.coveredMix)
        #expect(quizzes.opened.isEmpty)
        #expect(model.cannotStart[.coveredMix] == .noWords)
        covered.update { $0.cover(.i) }
        model.findWords()
        #expect(model.cannotStart[.coveredMix] == nil)
    }

    @Test func aStudentNeverAskedHasNoMix() async throws {
        let model = try model()
        model.refresh()
        #expect(model.plan(of: .coveredMix) == nil)
        await model.start(.coveredMix)
        #expect(quizzes.opened.isEmpty)
    }

    /// The app's own Home reads the app's coverage and puts the mix up on the cover.
    @Test func theAppsHomeStartsTheMix() async throws {
        let app = try AppModel.load(historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
        app.coverage.set(.startingPoint(for: .beginner))
        let home = app.makeHomeModel()
        home.refresh()
        #expect(home.quickPracticeCard == .oneTable(.past, of: .startingPoint(for: .beginner)))
        await home.start(.coveredMix)
        #expect(app.quizCover?.run.sessionKind == .coveredMix)
    }
}
