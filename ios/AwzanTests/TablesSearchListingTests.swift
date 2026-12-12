// What the Tables search shows: the starters with nothing typed, the first 50 matches with a line when there are more, and the same list in the comparison's search.

import SarfCore
import Testing
@testable import Awzan

@MainActor
struct TablesSearchListingTests {
    let rig: TablesRig

    init() throws {
        rig = try TablesRig()
    }

    /// A model that lets only these verb types through.
    private func model(playing types: [VerbType]) -> TablesModel {
        TablesModel(lexicon: rig.lexicon, conjugation: rig.conjugation, comparesCharts: { true }) { types }
    }

    // MARK: Nothing typed

    @Test func nothingTypedListsTheStartersInOrderAndCountsEveryVerb() {
        let listing = rig.model.searchListing(matching: "")
        #expect(listing.rows.map(\.root.key) == TablesStarterVerbs.rootKeys)
        #expect(listing.remainder == .starters(searchableCount: 136))
    }

    @Test func spacesAloneAreNothingTyped() {
        #expect(rig.model.searchListing(matching: "   ") == rig.model.searchListing(matching: ""))
    }

    /// Held back by a setting, a starter's type leaves its row out; the others keep their order.
    @Test func aStarterWhoseTypeIsHeldBackIsLeftOut() {
        let others = VerbType.allCases.filter { $0 != .mudaaf }
        let listing = model(playing: others).searchListing(matching: "")
        #expect(listing.rows.map(\.root.key) == TablesStarterVerbs.rootKeys.filter { $0 != "مدد" })
    }

    @Test func nothingPlayableListsNothingAndSaysNothing() {
        let listing = model(playing: []).searchListing(matching: "")
        #expect(listing == TablesSearchListing(rows: [], remainder: .complete))
    }

    // MARK: Something typed

    @Test func fewMatchesAreAllListedWithNoLine() {
        let listing = rig.model.searchListing(matching: "نصر")
        #expect(listing.rows == rig.model.results(matching: "نصر"))
        #expect(listing.remainder == .complete)
    }

    @Test func nothingMatchedIsNoRowsAndNoLine() {
        #expect(rig.model.searchListing(matching: "zzzz") == TablesSearchListing(rows: [], remainder: .complete))
    }

    /// Every meaning begins with "to", so this matches nearly every verb: the first 50, in order.
    @Test func moreThanFiftyMatchesListTheFirstFiftyAndCountTheRest() {
        let all = rig.model.results(matching: "to")
        #expect(all.count > 50)
        let listing = rig.model.searchListing(matching: "to")
        #expect(listing.rows == Array(all.prefix(50)))
        #expect(listing.remainder == .cut(shown: 50, matched: all.count))
    }

    /// Salim, mithāl wāw and mithāl yāʾ are 25, 17 and 8 roots of the reference set: exactly 50.
    @Test func exactlyFiftyMatchesAreAllListedWithNoLine() {
        let fifty = model(playing: [.salim, .mithalWaw, .mithalYa])
        #expect(fifty.results(matching: "to").count == 50)
        let listing = fifty.searchListing(matching: "to")
        #expect(listing.rows.count == 50)
        #expect(listing.remainder == .complete)
    }

    @Test func fiftyOneMatchesCutOne() {
        let more = model(playing: [.salim, .mithalWaw, .mithalYa, .ajwafYa])
        let matched = more.results(matching: "to").count
        #expect(matched > 50)
        #expect(more.searchListing(matching: "to").remainder == .cut(shown: 50, matched: matched))
    }

    @Test func theLimitIsFifty() {
        #expect(TablesModel.searchListingLimit == 50)
    }

    // MARK: The comparison's search

    @Test func theComparisonsSearchShowsTheSameList() throws {
        try rig.show("كتب")
        rig.model.startComparing()
        let comparison = try #require(rig.model.comparison)
        #expect(rig.model.rightVerbListing == nil)
        comparison.startSearchingRightVerb()
        #expect(rig.model.rightVerbListing == rig.model.searchListing(matching: ""))
        #expect(rig.model.rightVerbListing?.rows.map(\.root.key) == TablesStarterVerbs.rootKeys)
        comparison.searchRightVerb("to")
        #expect(rig.model.rightVerbListing == rig.model.searchListing(matching: "to"))
        #expect(rig.model.rightVerbListing?.rows.count == 50)
    }

    // MARK: The words

    @Test func theLinesAreWorded() {
        #expect(TablesCopy.searchInstruction(verbCount: 3_012) == "Search by root letters or meaning to find any of 3,012 verbs.")
        #expect(TablesCopy.showingFirstMatches(shown: 50, of: 812) == "Showing 50 of 812 matches. Type more to narrow it.")
        #expect(TablesCopy.showingFirstMatches(shown: 50, of: 1_204) == "Showing 50 of 1,204 matches. Type more to narrow it.")
    }
}
