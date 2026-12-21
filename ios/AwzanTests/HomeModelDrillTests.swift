// Home's drills over the real lexicon: each Start opens its drill's own pool as that drill, a drill with no word or no question says why and opens nothing, a second tap waits, and a setting that changes the plan walks again.

import Foundation
import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Home's drills")
struct HomeModelDrillTests {
    private let rig: HomeRig

    init() throws {
        rig = try HomeRig()
    }

    /// Each quiz a model opened: the pool it drew from, and what started it.
    @MainActor
    private final class OpenedQuizzes {
        var opened: [(pool: WordPool, sessionKind: SessionKind)] = []
        /// What each open answers.
        var opening = QuizOpening.opened

        func open(_ pool: WordPool, _ sessionKind: SessionKind) -> QuizOpening {
            opened.append((pool, sessionKind))
            return opening
        }
    }

    /// The types a model may play, which a test changes partway through.
    ///
    /// Used by: aChangedPlanIsWalkedAgain.
    @MainActor
    private final class PlayableTypes {
        var types: [VerbType] = []
    }

    /// Each drill's Start opens a quiz drawn from that drill's own plan, as that drill.
    @Test(arguments: DrillPreset.allCases)
    func aStartOpensTheDrillsPool(_ drill: DrillPreset) async throws {
        let quizzes = OpenedQuizzes()
        let shipped = rig.shippedTypes
        let model = rig.model(reads: try rig.reads(), playableTypes: { shipped }, openQuiz: quizzes.open)
        model.refresh()
        await model.start(.drill(drill))
        try #require(quizzes.opened.count == 1)
        #expect(quizzes.opened[0].sessionKind == .preset(drill))
        #expect(quizzes.opened[0].pool.plan == drill.plan(playableTypes: shipped))
        #expect(quizzes.opened[0].pool.wordCount > 0)
        #expect(model.cannotStart[.drill(drill)] == nil)
    }

    /// A drill is five words to parse.
    @Test func aDrillsPlanIsFiveWordsToParse() throws {
        let shipped = rig.shippedTypes
        let model = rig.model(reads: try rig.reads(), playableTypes: { shipped })
        #expect(model.plan(of: .drill(.mutall))?.length == .fixed(5))
        #expect(model.plan(of: .drill(.mutall))?.quizType == .identify)
    }

    /// With no type playable, no drill has a word: Start opens nothing and says why.
    @Test func aDrillWithNoWordCannotStart() async throws {
        let model = rig.model(reads: try rig.reads())
        model.refresh()
        await model.start(.drill(.salim))
        #expect(model.cannotStart[.drill(.salim)] == .noWords)
    }

    /// Words that give no question: nothing goes up, and the drill says so.
    @Test func aStartThatGivesNoQuestionSaysSo() async throws {
        let quizzes = OpenedQuizzes()
        quizzes.opening = .gaveNoQuestion
        let shipped = rig.shippedTypes
        let model = rig.model(reads: try rig.reads(), playableTypes: { shipped }, openQuiz: quizzes.open)
        model.refresh()
        await model.start(.drill(.salim))
        #expect(quizzes.opened.count == 1)
        #expect(model.cannotStart[.drill(.salim)] == .gaveNoQuestion)
    }

    /// A Start whose words land after another tab's Start put a quiz up is stale: it
    /// does nothing, and the drill says nothing is wrong with it.
    @Test func aStartThatLandsUnderAnotherQuizDoesNothing() async throws {
        let quizzes = OpenedQuizzes()
        quizzes.opening = .anotherQuizShowing
        let shipped = rig.shippedTypes
        let model = rig.model(reads: try rig.reads(), playableTypes: { shipped }, openQuiz: quizzes.open)
        model.refresh()
        await model.start(.drill(.salim))
        #expect(quizzes.opened.count == 1)
        #expect(model.cannotStart[.drill(.salim)] == nil)
    }

    /// A tap while a Start waits for its words does nothing, so one quiz opens.
    @Test func aSecondTapWhileStartingDoesNothing() async throws {
        let quizzes = OpenedQuizzes()
        let shipped = rig.shippedTypes
        let model = rig.model(reads: try rig.reads(), playableTypes: { shipped }, openQuiz: quizzes.open)
        model.refresh()
        let first = Task { await model.start(.drill(.mazeed)) }
        let second = Task { await model.start(.drill(.salim)) }
        await first.value
        await second.value
        #expect(quizzes.opened.count == 1)
    }

    /// Releasing a verb type changes a drill's plan: the next refresh walks it again, and it can start.
    @Test func aChangedPlanIsWalkedAgain() async throws {
        let quizzes = OpenedQuizzes()
        let shipped = rig.shippedTypes
        let playable = PlayableTypes()
        let model = rig.model(reads: try rig.reads(), playableTypes: { playable.types }, openQuiz: quizzes.open)
        model.refresh()
        await model.start(.drill(.salim))
        #expect(model.cannotStart[.drill(.salim)] == .noWords)

        playable.types = shipped
        model.refresh()
        #expect(model.cannotStart[.drill(.salim)] == nil)
        await model.start(.drill(.salim))
        #expect(quizzes.opened.map(\.sessionKind) == [.preset(.salim)])
    }
}
