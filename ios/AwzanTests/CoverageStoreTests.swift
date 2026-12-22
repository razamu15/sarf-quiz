// The student's coverage: nil on a fresh install, kept under its pinned names, read back after a relaunch, forgotten, and asked for again when it can't be read; and how the app model and Practice read it.

import Foundation
import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Coverage store")
struct CoverageStoreTests {
    @Test func aFreshInstallWasNeverAsked() {
        let store = CoverageStore(storage: CoverageStorageInMemory())
        #expect(store.coverage == nil)
        #expect(store.startingLevel == nil)
    }

    /// The names it is kept under, and what is kept, are stored: they never change.
    @Test func theStoredNamesArePinned() {
        let storage = CoverageStorageInMemory()
        let store = CoverageStore(storage: storage)
        store.set(.startingPoint(for: .beginner), startingLevel: .beginner)
        #expect(storage.texts == [
            "coverage": #"{"forms":["I"],"tables":["past"],"verbs":"commonVerbs"}"#,
            "coverage.startingLevel": "beginner",
        ])
    }

    /// A new owner of the same storage reads what an earlier one saved, as after a relaunch.
    @Test(arguments: StudentLevel.allCases)
    func whatIsSetIsReadBack(level: StudentLevel) {
        let storage = CoverageStorageInMemory()
        CoverageStore(storage: storage).set(.startingPoint(for: level), startingLevel: level)
        let after = CoverageStore(storage: storage)
        #expect(after.coverage == .startingPoint(for: level))
        #expect(after.startingLevel == level)
    }

    /// The device's own storage, written to disk and opened again.
    @Test func theDevicesStorageKeepsItAcrossARelaunch() throws {
        let storageName = "CoverageStoreTests-\(UUID().uuidString)"
        defer { UserDefaults.standard.removePersistentDomain(forName: storageName) }
        let store = CoverageStore(storage: try #require(UserDefaults(suiteName: storageName)))
        store.set(.startingPoint(for: .beginner), startingLevel: .beginner)
        store.update { $0.cover(.present) }
        let after = CoverageStore(storage: try #require(UserDefaults(suiteName: storageName)))
        #expect(after.coverage?.tables == [.past, .present])
        #expect(after.coverage?.verbs == .commonVerbs)
        #expect(after.startingLevel == .beginner)
        after.forget()
        #expect(CoverageStore(storage: try #require(UserDefaults(suiteName: storageName))).coverage == nil)
    }

    /// Adding a table saves it, and the level the student started from stays.
    @Test func anUpdateIsSavedAndKeepsTheLevel() {
        let storage = CoverageStorageInMemory()
        let store = CoverageStore(storage: storage)
        store.set(.startingPoint(for: .beginner), startingLevel: .beginner)
        store.update { $0.cover(.present) }
        #expect(store.coverage?.tables == [.past, .present])
        let after = CoverageStore(storage: storage)
        #expect(after.coverage?.tables == [.past, .present])
        #expect(after.startingLevel == .beginner)
    }

    @Test func forgettingLeavesNothingStored() {
        let storage = CoverageStorageInMemory()
        let store = CoverageStore(storage: storage)
        store.set(.startingPoint(for: .advanced), startingLevel: .advanced)
        store.forget()
        #expect(store.coverage == nil)
        #expect(store.startingLevel == nil)
        #expect(storage.texts.isEmpty)
    }

    /// Nothing stands in for a coverage that can't be read, not even the part that can.
    @Test(arguments: [
        "", "not json", "{}",
        #"{"forms":["I"],"tables":["past","future"],"verbs":"commonVerbs"}"#,
        #"{"forms":["I"],"tables":["past"],"verbs":"everyVerb"}"#,
        #"{"forms":["I"],"tables":["past"],"verbs":["ajwaf"]}"#,
    ])
    func aCoverageThatCannotBeReadIsNil(text: String) {
        let storage = CoverageStorageInMemory()
        storage.setStoredText(text, forKey: "coverage")
        storage.setStoredText("expert", forKey: "coverage.startingLevel")
        let store = CoverageStore(storage: storage)
        #expect(store.coverage == nil)
        #expect(store.startingLevel == nil)
    }

    /// A test or a preview never reads what the simulator's student covered.
    @Test func anAppModelLoadsWithNoCoverage() throws {
        let app = try AppModel.load(guidesSeenStore: GuidesSeenStoreInMemory())
        #expect(app.coverage.coverage == nil)
        #expect(app.coverageVisit == nil)
        #expect(app.coverageExamples.words(for: .past) == ["كَتَبَ", "كَتَبَا", "كَتَبُوا"])
        app.openCoverageList()
        #expect(app.coverageVisit == .fromApp)
    }

    /// Practice's plan is narrowed to the coverage, read afresh each time it is made.
    @Test func practiceCountsOnlyWhatIsCovered() async throws {
        let rig = try PracticeRig()
        let store = CoverageStore(storage: CoverageStorageInMemory())
        let model = rig.model(coverage: { store.coverage }, recount: rig.counter.recount)
        #expect(model.counted?.plan.tenses == [.madi, .mudari])

        store.set(Coverage(tables: [.past], verbs: .verbTypes([.salim]), forms: [.i]), startingLevel: .beginner)
        model.recountIfOutOfDate()
        #expect(await HeldRecount.ended(model.runningRecount))
        #expect(model.counted?.plan.tenses == [.madi])
        #expect(model.counted?.plan.forms == [.i])
    }
}
