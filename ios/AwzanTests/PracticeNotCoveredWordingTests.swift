// The closed line's words: named when three names or fewer say it, counted otherwise, and no line when a card leaves nothing out.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct PracticeNotCoveredWordingTests {
    let rig: PracticeRig
    private let beginner = Coverage.startingPoint(for: .beginner)
    private let intermediate = Coverage.startingPoint(for: .intermediate)
    private let everyTable = Set(CoveredTable.allCases)
    private let everyForm = Set(VerbForm.offeredForms)

    init() throws { rig = try PracticeRig() }

    private func detail(_ card: PracticeCard, _ coverage: Coverage) throws -> String? {
        PracticeNotCoveredWording.detail(of: card, partial: try #require(rig.partial(coverage)))
    }

    @Test func theStartingPoints() throws {
        #expect(try detail(.verbs, beginner) == "more verbs, 8 forms")
        #expect(try detail(.charts, beginner) == "6 tables")
        #expect(try detail(.verbs, intermediate) == "3 kinds of verb, 8 forms")
        #expect(try detail(.charts, intermediate) == "the command, the passive, derived nouns")
        #expect(try detail(.quizType, beginner) == nil)
    }

    @Test func tablesAreNamedUpToThreeAndCountedPastThat() throws {
        // Four names, five tables: the two passives are one name.
        #expect(try detail(.charts, intermediate.changed { $0.uncover(.mansubAndMajzum) }) == "5 tables")
        #expect(try detail(.charts, intermediate.changed { $0.cover(.passivePast) })
            == "the command, the present passive, derived nouns")
    }

    @Test func verbsAndFormsAreNamedWhenFew() throws {
        let twoGroups = Coverage(tables: everyTable, verbs: .verbTypes([.salim, .mudaaf, .mithalWaw, .mithalYa]),
                                 forms: everyForm.subtracting([.x]))
        #expect(try detail(.verbs, twoGroups) == "hollow verbs, defective verbs, Form X")
        let manyForms = twoGroups.changed { $0.cover(.ajwaf); $0.uncover(.ii); $0.uncover(.iii); $0.uncover(.iv) }
        #expect(try detail(.verbs, manyForms) == "1 kind of verb, 4 forms")
    }

    /// Every verb and form covered: the verbs card has no line, and the charts card still has its own.
    @Test func aCardThatLeavesNothingOutHasNoLine() throws {
        let noCommand = Coverage.startingPoint(for: .advanced).changed { $0.uncover(.command) }
        #expect(try detail(.verbs, noCommand) == nil)
        #expect(try detail(.charts, noCommand) == "the command")
    }
}
