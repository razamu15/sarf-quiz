// Which Quick practice card Home shows for each coverage, and which quizzes each card can start.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Home's Quick practice card")
struct HomeQuickPracticeCardTests {
    private let shipped: [VerbType]
    private let rig: HomeRig

    init() throws {
        rig = try HomeRig()
        shipped = rig.shippedTypes
    }

    private func card(_ coverage: Coverage?) throws -> HomeQuickPracticeCard {
        let shipped = shipped
        return rig.model(reads: try rig.reads(), playableTypes: { shipped }, coverage: { coverage }).quickPracticeCard
    }

    private func coverage(_ tables: Set<CoveredTable>) -> Coverage {
        Coverage(tables: tables, verbs: .commonVerbs, forms: [.i])
    }

    @Test func aStudentNeverAskedHasTheThreeDrills() throws {
        #expect(try card(nil) == .threeDrills)
    }

    @Test func eachStartingPointsCard() throws {
        let beginner = Coverage.startingPoint(for: .beginner)
        let intermediate = Coverage.startingPoint(for: .intermediate)
        #expect(try card(beginner) == .oneTable(.past, of: beginner))
        #expect(try card(intermediate) == .severalTables([.past, .present, .mansubAndMajzum], of: intermediate))
        #expect(try card(.startingPoint(for: .advanced)) == .threeDrillsCoveringEverything)
    }

    /// The derived nouns are covered and not asked.
    @Test func theDerivedNounsAreNotNamed() throws {
        let one = coverage([.past, .derivedNouns])
        let several = coverage([.past, .command, .derivedNouns])
        let none = coverage([.derivedNouns])
        #expect(try card(one) == .oneTable(.past, of: one))
        #expect(try card(several) == .severalTables([.past, .command], of: several))
        #expect(try card(none) == .noTableToAsk(of: none))
    }

    /// Every table on the common verbs is not everything.
    @Test func everyTableIsNotEverything() throws {
        let everyTable = coverage(Set(CoveredTable.allCases))
        #expect(try card(everyTable)
            == .severalTables(CoveredTable.allCases.filter { $0 != .derivedNouns }, of: everyTable))
    }

    @Test func eachCardsQuizzes() {
        let beginner = Coverage.startingPoint(for: .beginner)
        let drills: [HomeQuickQuiz] = [.drill(.salim), .drill(.mutall), .drill(.mazeed)]
        #expect(HomeQuickPracticeCard.threeDrills.quizzes == drills)
        #expect(HomeQuickPracticeCard.threeDrillsCoveringEverything.quizzes == drills)
        #expect(HomeQuickPracticeCard.oneTable(.past, of: beginner).quizzes == [.coveredMix])
        #expect(HomeQuickPracticeCard.severalTables([.past, .present], of: beginner).quizzes == [.coveredMix])
        #expect(HomeQuickPracticeCard.noTableToAsk(of: beginner).quizzes.isEmpty)
    }
}
