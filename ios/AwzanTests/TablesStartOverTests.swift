// Starting Tables over, as a second tap on its tab does: the tab as it was first opened.

import SarfCore
import Testing
@testable import Awzan

@MainActor
struct TablesStartOverTests {
    let rig: TablesRig
    var model: TablesModel { rig.model }

    init() throws {
        rig = try TablesRig()
    }

    /// Everything the first open shows, read off a model nobody has touched.
    private struct Look: Equatable {
        let stage: TablesModel.Stage
        let tense: Tense
        let voice: Voice
        let mood: Mood
        let isTableOpen: Bool
        let isComparing: Bool
        let resultCount: Int

        @MainActor init(_ model: TablesModel) {
            stage = model.stage
            tense = model.tense
            voice = model.voice
            mood = model.mood
            isTableOpen = model.isTableOpen
            isComparing = model.comparison != nil
            resultCount = model.results.count
        }
    }

    @Test func fromAnOpenTableItIsTheFirstOpenAgain() throws {
        let firstOpen = Look(model)
        try rig.show("كتب", form: .ii)
        model.select(tense: .mudari)
        model.select(voice: .majhul)
        model.select(mood: .nasb)
        model.viewTable()
        model.startComparing()
        #expect(Look(model) != firstOpen)
        model.startOver()
        #expect(Look(model) == firstOpen)
    }

    @Test func fromATypedSearchTheTermIsGone() {
        model.search("نص")
        model.startOver()
        #expect(model.stage == .searching(query: "", returningTo: nil))
        #expect(model.results.count == 136)
    }

    /// The search opened from a verb would go back to it; after starting over there is nothing to go back to.
    @Test func fromASearchOverAVerbThereIsNoVerbToGoBackTo() throws {
        try rig.show("نصر")
        model.startSearching()
        model.search("كتب")
        model.startOver()
        #expect(model.stage == .searching(query: "", returningTo: nil))
        model.cancelSearch()
        #expect(model.chosen == nil)
    }

    @Test func onTheFirstOpenItChangesNothing() {
        let firstOpen = Look(model)
        model.startOver()
        #expect(Look(model) == firstOpen)
    }
}
