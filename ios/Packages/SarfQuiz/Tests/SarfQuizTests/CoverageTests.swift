// What a student has covered: where each level starts, how it changes, what is left to cover, and how it is saved.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

/// What the app plays while mahmūz and lafīf are held back.
private let playable: [VerbType] = [.salim, .mudaaf, .mithalWaw, .mithalYa, .ajwafWaw, .ajwafYa, .naqisWaw, .naqisYa]

@Suite("Coverage")
struct CoverageTests {
    @Test func whereEachLevelStarts() {
        #expect(Coverage.startingPoint(for: .beginner)
                == Coverage(tables: [.past], verbs: .commonVerbs, forms: [.i]))
        #expect(Coverage.startingPoint(for: .intermediate)
                == Coverage(tables: [.past, .present, .mansubAndMajzum], verbs: .verbTypes([.salim, .mudaaf]), forms: [.i]))
        #expect(Coverage.startingPoint(for: .advanced) == Coverage(
            tables: [.past, .present, .mansubAndMajzum, .command, .passivePast, .passivePresent, .derivedNouns],
            verbs: .verbTypes(Set(VerbType.allCases)), forms: [.i, .ii, .iii, .iv, .v, .vi, .vii, .viii, .x]))
    }

    @Test func onlyTheAdvancedStartCoversEverything() {
        for types in [playable, VerbType.allCases] {
            #expect(!Coverage.startingPoint(for: .beginner).coversEverything(playableTypes: types))
            #expect(!Coverage.startingPoint(for: .intermediate).coversEverything(playableTypes: types))
            #expect(Coverage.startingPoint(for: .advanced).coversEverything(playableTypes: types))
        }
    }

    /// One table, one kind of verb or one form missing is enough not to cover everything.
    @Test func oneThingMissingIsNotEverything() {
        let everything = Coverage.startingPoint(for: .advanced)
        for table in CoveredTable.allCases {
            var coverage = everything
            coverage.uncover(table)
            #expect(!coverage.coversEverything(playableTypes: playable), "\(table)")
        }
        for form in VerbForm.offeredForms {
            var coverage = everything
            coverage.uncover(form)
            #expect(!coverage.coversEverything(playableTypes: playable), "\(form)")
        }
        var noHollow = everything
        noHollow.uncover(.ajwaf)
        #expect(!noHollow.coversEverything(playableTypes: playable))
        var noLafif = everything
        noLafif.uncover(.lafif)
        #expect(noLafif.coversEverything(playableTypes: playable), "lafīf is held back, so it is not missed")
        #expect(!noLafif.coversEverything(playableTypes: VerbType.allCases))
    }

    @Test func aTableIsCoveredAndUncovered() {
        var coverage = Coverage.startingPoint(for: .beginner)
        coverage.cover(.command)
        #expect(coverage.tablesInOrder == [.past, .command])
        coverage.uncover(.past)
        #expect(coverage.tablesInOrder == [.command])
    }

    /// A group is stored as its engine types.
    @Test func aGroupIsStoredAsItsEngineTypes() {
        var coverage = Coverage(tables: [.past], verbs: .verbTypes([.salim]), forms: [.i])
        coverage.cover(.ajwaf)
        #expect(coverage.verbs == .verbTypes([.salim, .ajwafWaw, .ajwafYa]))
        #expect(coverage.covers(.ajwaf))
        coverage.uncover(.ajwaf)
        #expect(coverage.verbs == .verbTypes([.salim]))
    }

    @Test func aFamilyIsAllItsGroups() {
        var coverage = Coverage(tables: [.past], verbs: .verbTypes([.salim]), forms: [.i])
        #expect(!coverage.covers(.weak, playableTypes: playable))
        coverage.cover(.weak)
        #expect(coverage.verbs == .verbTypes([.salim, .mithalWaw, .mithalYa, .ajwafWaw, .ajwafYa, .naqisWaw, .naqisYa,
                                              .lafifMafruq, .lafifMaqrun]))
        #expect(coverage.covers(.weak, playableTypes: playable))
        coverage.uncover(.weak)
        #expect(coverage.verbs == .verbTypes([.salim]))
    }

    /// A family with nothing playable is not covered: there is nothing to say about it.
    @Test func aFamilyHeldBackIsNotCovered() {
        #expect(!Coverage.startingPoint(for: .advanced).covers(.hamzated, playableTypes: playable))
    }

    /// Any kind of verb, sound included, or a new form moves a student off the common verbs.
    @Test func addingToTheCommonVerbsLeavesThem() {
        let beginner = Coverage.startingPoint(for: .beginner)
        var doubled = beginner
        doubled.cover(.mudaaf)
        #expect(doubled.verbs == .verbTypes([.salim, .mudaaf]))
        var sound = beginner
        sound.cover(.salim)
        #expect(sound.verbs == .verbTypes([.salim]))
        var formII = beginner
        formII.cover(.ii)
        #expect(formII == Coverage(tables: [.past], verbs: .verbTypes([.salim]), forms: [.i, .ii]))
    }

    /// Form I is already theirs, a table is no verb, and there is no group to take out.
    @Test func whatStaysOnTheCommonVerbs() {
        var coverage = Coverage.startingPoint(for: .beginner)
        coverage.cover(.i)
        coverage.cover(.present)
        coverage.uncover(.salim)
        #expect(coverage.verbs == .commonVerbs)
        #expect(coverage.forms == [.i])
    }

    @Test func whatIsNotCoveredYet() {
        let beginner = Coverage.startingPoint(for: .beginner)
        #expect(beginner.tablesNotCovered
                == [.present, .mansubAndMajzum, .command, .passivePast, .passivePresent, .derivedNouns])
        #expect(beginner.groupsNotCovered(playableTypes: playable) == [.salim, .mudaaf, .mithal, .ajwaf, .naqis])
        #expect(beginner.formsNotCovered == [.ii, .iii, .iv, .v, .vi, .vii, .viii, .x])

        let intermediate = Coverage.startingPoint(for: .intermediate)
        #expect(intermediate.tablesNotCovered == [.command, .passivePast, .passivePresent, .derivedNouns])
        #expect(intermediate.groupsNotCovered(playableTypes: playable) == [.mithal, .ajwaf, .naqis])
        #expect(intermediate.formsNotCovered.count == 8)

        let advanced = Coverage.startingPoint(for: .advanced)
        #expect(advanced.tablesNotCovered.isEmpty && advanced.formsNotCovered.isEmpty)
        #expect(advanced.groupsNotCovered(playableTypes: VerbType.allCases).isEmpty)
    }

    /// Nothing ticked in any one of the three lists leaves nothing to ask.
    @Test func anEmptyListAsksNothing() {
        for level in StudentLevel.allCases {
            #expect(!Coverage.startingPoint(for: level).asksNothing(playableTypes: playable), "\(level)")
        }
        #expect(Coverage(tables: [], verbs: .commonVerbs, forms: [.i]).asksNothing(playableTypes: playable))
        #expect(Coverage(tables: [.past], verbs: .commonVerbs, forms: []).asksNothing(playableTypes: playable))
        #expect(Coverage(tables: [.past], verbs: .verbTypes([]), forms: [.i]).asksNothing(playableTypes: playable))
        #expect(Coverage(tables: [.past], verbs: .verbTypes([.mahmuz]), forms: [.i]).asksNothing(playableTypes: playable))
    }

    // MARK: Saved

    /// The bytes are stored on every student's phone: these names never change.
    @Test func howACoverageIsSaved() throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        func saved(_ coverage: Coverage) throws -> String {
            String(decoding: try encoder.encode(coverage), as: UTF8.self)
        }
        #expect(try saved(.startingPoint(for: .beginner)) == #"{"forms":["I"],"tables":["past"],"verbs":"commonVerbs"}"#)
        #expect(try saved(Coverage(tables: [.command, .past], verbs: .verbTypes([.ajwafYa, .salim]), forms: [.x, .i]))
                == #"{"forms":["I","X"],"tables":["past","command"],"verbs":["salim","ajwaf_ya"]}"#)
        #expect(CoveredTable.allCases.map(\.rawValue) == ["past", "present", "mansubAndMajzum", "command", "passivePast",
                                                          "passivePresent", "derivedNouns"])
        #expect(StudentLevel.allCases.map(\.rawValue) == ["beginner", "intermediate", "advanced"])
        #expect(VerbRange.allCases.map(\.rawValue) == ["everyVerb", "commonVerbs"])
    }

    @Test func aSavedCoverageComesBackEqual() throws {
        for level in StudentLevel.allCases {
            let coverage = Coverage.startingPoint(for: level)
            #expect(try JSONDecoder().decode(Coverage.self, from: JSONEncoder().encode(coverage)) == coverage)
        }
    }
}
