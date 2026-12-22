// The coverage questions step by step: a level picked, the list it fills in, I've covered more, a different starting point and Back, and what Start and Done save.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
final class StartingPointModelTests {
    private var started: [(coverage: Coverage, level: StudentLevel)] = []
    private var done: [Coverage] = []
    private let playable: [VerbType] = [.salim, .mudaaf, .mithalWaw, .mithalYa]

    private func model(_ visit: CoverageVisit, covered: Coverage? = nil) throws -> StartingPointModel {
        let app = try AppModel.load(guidesSeenStore: GuidesSeenStoreInMemory())
        return StartingPointModel(
            visit: visit, covered: covered,
            words: .make(tables: app.coverageExamples, lexicon: app.lexicon, conjugation: app.conjugation),
            playableTypes: playable, start: { self.started.append(($0, $1)) }, done: { self.done.append($0) })
    }

    private func list(_ model: StartingPointModel) throws -> CoverageList {
        guard case .list(let list) = model.step else {
            throw NoList()
        }
        return list
    }

    private struct NoList: Error {}

    @Test func nothingIsPickedAtFirstAndContinueWaits() throws {
        let model = try model(.firstLaunch)
        #expect(model.step == .levelQuestion)
        #expect(model.pickedLevel == nil)
        #expect(!model.canGoBack)
        model.continueToList()
        #expect(model.step == .levelQuestion)
    }

    /// Back from the list on a first launch is the question, the level still picked, and no further.
    @Test func aFirstLaunchCanGoBackToTheQuestion() throws {
        let model = try model(.firstLaunch)
        model.pick(.advanced)
        model.continueToList()
        #expect(model.canGoBack)
        model.goBack()
        #expect(model.step == .levelQuestion)
        #expect(model.pickedLevel == .advanced)
        #expect(!model.canGoBack)
        model.goBack()
        #expect(model.step == .levelQuestion)
        #expect(started.isEmpty)
    }

    @Test(arguments: StudentLevel.allCases)
    func startSavesTheStartingPointUntouched(level: StudentLevel) throws {
        let model = try model(.firstLaunch)
        model.pick(level)
        model.continueToList()
        #expect(started.isEmpty)
        model.finish()
        #expect(started.map(\.coverage) == [.startingPoint(for: level)])
        #expect(started.map(\.level) == [level])
        #expect(done.isEmpty)
    }

    /// I've covered more swaps in the intermediate starting point, whatever was ticked.
    @Test func coveringMoreIsTheIntermediateList() throws {
        let model = try model(.firstLaunch)
        model.pick(.beginner)
        model.continueToList()
        model.change { $0.toggle(CoveredTable.past) }
        model.coverMore()
        #expect(try list(model) == CoverageList(startingAt: .intermediate, playableTypes: playable))
        model.finish()
        #expect(started.map(\.level) == [.intermediate])
    }

    @Test func startWaitsWhileNothingWouldBeAsked() throws {
        let model = try model(.firstLaunch)
        model.pick(.beginner)
        model.continueToList()
        model.change { $0.toggle(CoveredTable.past) }
        model.finish()
        #expect(started.isEmpty)
        model.change { $0.toggle(CoveredTable.present) }
        model.finish()
        #expect(started.map(\.coverage.tables) == [[.present]])
    }

    @Test func fromTheAppItOpensOnWhatIsSaved() throws {
        let saved = Coverage(tables: [.past, .derivedNouns], verbs: .commonVerbs, forms: [.i])
        let model = try model(.fromApp, covered: saved)
        #expect(try list(model).purpose == .savedCoverage)
        #expect(!model.canGoBack)
        model.change { $0.toggle(CoverageListChart.command) }
        model.finish()
        #expect(done == [Coverage(tables: [.past, .command, .derivedNouns], verbs: .commonVerbs, forms: [.i])])
        #expect(started.isEmpty)
    }

    /// Back from the new list, then from the question, is the saved list with its ticks.
    @Test func aDifferentStartingPointCanBeLeft() throws {
        let model = try model(.fromApp, covered: .startingPoint(for: .beginner))
        model.change { $0.toggle(CoverageListChart.command) }
        let before = try list(model)
        model.chooseDifferentStartingPoint()
        #expect(model.step == .levelQuestion)
        #expect(model.pickedLevel == nil)
        #expect(model.canGoBack)
        model.pick(.advanced)
        model.continueToList()
        #expect(model.canGoBack)
        model.goBack()
        #expect(model.step == .levelQuestion)
        model.goBack()
        #expect(try list(model) == before)
        #expect(!model.canGoBack)
    }

    @Test func aDifferentStartingPointReplacesWhatWasSaved() throws {
        let model = try model(.fromApp, covered: .startingPoint(for: .beginner))
        model.chooseDifferentStartingPoint()
        model.pick(.advanced)
        model.continueToList()
        model.finish()
        #expect(started.map(\.coverage) == [.startingPoint(for: .advanced)])
        #expect(done.isEmpty)
    }

    /// With nothing saved there is no list to open on.
    @Test func fromTheAppWithNoCoverageItAsksTheLevel() throws {
        #expect(try model(.fromApp).step == .levelQuestion)
    }
}
