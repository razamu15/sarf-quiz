// What the sheet of what is not covered yet lists for each starting point, and what each Add leaves.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct NotCoveredYetModelTests {
    /// The types the app plays as it ships: mahmūz and lafīf held back.
    private let shipped: [VerbType] = [.salim, .mudaaf, .mithalWaw, .mithalYa, .ajwafWaw, .ajwafYa, .naqisWaw, .naqisYa]
    private let formsAfterI: [NotCoveredYetItem] = [.form(.ii), .form(.iii), .form(.iv), .form(.v), .form(.vi),
                                                     .form(.vii), .form(.viii), .form(.x)]

    private func model(_ topic: NotCoveredYetTopic, _ coverage: Coverage,
                       playableTypes: [VerbType]? = nil) -> NotCoveredYetModel {
        let store = CoverageStore(storage: CoverageStorageInMemory())
        store.set(coverage)
        return NotCoveredYetModel(topic: topic, store: store, playableTypes: playableTypes ?? shipped)
    }

    @Test func theTablesInTeachingOrder() {
        #expect(model(.tables, .startingPoint(for: .beginner)).items == [
            .table(.present), .table(.mansubAndMajzum), .table(.command), .table(.passivePast),
            .table(.passivePresent), .table(.derivedNouns),
        ])
        #expect(model(.tables, .startingPoint(for: .intermediate)).items == [
            .table(.command), .table(.passivePast), .table(.passivePresent), .table(.derivedNouns),
        ])
    }

    @Test func theVerbsThenTheForms() {
        #expect(model(.verbs, .startingPoint(for: .beginner)).items
            == [.allSoundVerbs, .verbTypeGroup(.mudaaf), .verbTypeGroup(.mithal), .verbTypeGroup(.ajwaf),
                .verbTypeGroup(.naqis)] + formsAfterI)
        #expect(model(.verbs, .startingPoint(for: .intermediate)).items
            == [.verbTypeGroup(.mithal), .verbTypeGroup(.ajwaf), .verbTypeGroup(.naqis)] + formsAfterI)
    }

    /// A kind is offered only once it can be played.
    @Test func aHeldBackKindIsListedOnceItsGateOpens() {
        let everyType = model(.verbs, .startingPoint(for: .intermediate), playableTypes: VerbType.allCases)
        #expect(everyType.items.contains(.verbTypeGroup(.lafif)))
        #expect(everyType.items.contains(.verbTypeGroup(.mahmuz)))
    }

    /// Sound verbs unticked on the whole list are the kind itself, not a step from the common ones.
    @Test func soundVerbsAreAKindOffTheCommonOnes() {
        let coverage = Coverage(tables: [.past], verbs: .verbTypes([.mudaaf]), forms: [.i])
        #expect(model(.verbs, coverage).next == .verbTypeGroup(.salim))
    }

    /// Each Add saves, takes its card away, and moves the next one up, to the last.
    @Test func addingEachTableInTurnLeavesNothing() throws {
        let model = model(.tables, .startingPoint(for: .beginner))
        for table in CoveredTable.allCases.dropFirst() {
            #expect(model.next == .table(table))
            model.add(.table(table))
            #expect(model.store.coverage?.tables.contains(table) == true)
        }
        #expect(model.next == nil)
        #expect(model.rest.isEmpty)
    }

    /// A second tap straight after an Add lands on the next card, and is not taken.
    @Test func twoQuickTapsAddOne() {
        let first = ContinuousClock.now
        #expect(NotCoveredYetModel.takesAdd(at: first, after: nil))
        #expect(!NotCoveredYetModel.takesAdd(at: first + .milliseconds(300), after: first))
        #expect(NotCoveredYetModel.takesAdd(at: first + NotCoveredYetModel.pauseBetweenAdds, after: first))
    }

    @Test func theLastTableHasNoneAfterIt() {
        let coverage = Coverage(tables: Set(CoveredTable.allCases).subtracting([.derivedNouns]),
                                verbs: .commonVerbs, forms: [.i])
        let model = model(.tables, coverage)
        #expect(model.next == .table(.derivedNouns))
        #expect(model.rest.isEmpty)
    }

    @Test func oneFromTheMiddleCanBeAddedFirst() {
        let model = model(.tables, .startingPoint(for: .beginner))
        model.add(.table(.command))
        #expect(model.items == [.table(.present), .table(.mansubAndMajzum), .table(.passivePast),
                                .table(.passivePresent), .table(.derivedNouns)])
    }

    @Test func allSoundVerbsLeavesTheCommonOnes() {
        let model = model(.verbs, .startingPoint(for: .beginner))
        model.add(.allSoundVerbs)
        #expect(model.store.coverage?.verbs == .verbTypes([.salim]))
        #expect(model.next == .verbTypeGroup(.mudaaf))
    }

    /// Hollow is both its engine types, and brings every sound verb with it.
    @Test func aKindLeavesTheCommonOnes() {
        let model = model(.verbs, .startingPoint(for: .beginner))
        model.add(.verbTypeGroup(.ajwaf))
        #expect(model.store.coverage?.verbs == .verbTypes([.salim, .ajwafWaw, .ajwafYa]))
        #expect(model.items == [.verbTypeGroup(.mudaaf), .verbTypeGroup(.mithal), .verbTypeGroup(.naqis)] + formsAfterI)
    }

    @Test func aFormLeavesTheCommonOnes() {
        let model = model(.verbs, .startingPoint(for: .beginner))
        model.add(.form(.ii))
        #expect(model.store.coverage?.verbs == .verbTypes([.salim]))
        #expect(model.store.coverage?.forms == [.i, .ii])
        #expect(model.next == .verbTypeGroup(.mudaaf))
        #expect(!model.items.contains(.form(.ii)))
    }

    @Test func anAdvancedStudentHasNothingToAdd() {
        #expect(model(.tables, .startingPoint(for: .advanced)).items.isEmpty)
        #expect(model(.verbs, .startingPoint(for: .advanced)).items.isEmpty)
    }
}
