// The starter verbs the Tables search lists with nothing typed: written out, in order, each in both lexicons and playable by default.

import Foundation
import SarfCore
import Testing
@testable import Awzan

@MainActor
struct TablesStarterVerbsTests {
    @Test func theStartersAreTheseRootsInThisOrder() {
        #expect(TablesStarterVerbs.rootKeys == ["نصر", "كتب", "علم", "مدد", "وعد", "قول", "بيع", "رمي"])
    }

    /// Both lexicons: the imported one the app ships, and the reference set the engines are checked
    /// against. A starter missing from either, or of a type not playable by default, fails here.
    @Test(arguments: [BundledLexicon.importedLexicon, BundledLexicon.engineReferenceSet])
    func everyStarterIsInTheLexiconAndPlayableByDefault(_ bundled: BundledLexicon) throws {
        let lexicon = try LexiconService.load(bundled)
        let conjugation = try ConjugationService.load(for: bundled)
        let suiteName = "TablesStarterVerbsTests-\(UUID().uuidString)"
        defer { UserDefaults.standard.removePersistentDomain(forName: suiteName) }
        let gate = ContentGate(from: Settings(defaults: try #require(UserDefaults(suiteName: suiteName))))
        let playable = Set(lexicon.availableTypes(gate: gate, conjugation: conjugation))
        for key in TablesStarterVerbs.rootKeys {
            let root = try #require(lexicon.root(forKey: key), "\(key) is not in \(bundled)")
            #expect(playable.contains(root.verbType), "\(key) is a \(root.verbType), not playable by default")
        }
    }

    /// On the lexicon the app ships, the empty search lists the eight and counts every playable verb.
    @Test func theImportedLexiconsEmptySearchListsTheStarters() throws {
        let lexicon = try LexiconService.load(.importedLexicon)
        let conjugation = try ConjugationService.load(for: .importedLexicon)
        let playable = lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false), conjugation: conjugation)
        let model = TablesModel(lexicon: lexicon, conjugation: conjugation, comparesCharts: { true }) { playable }
        let listing = model.searchListing(matching: "")
        #expect(listing.rows.map(\.root.key) == TablesStarterVerbs.rootKeys)
        let held: Set<VerbTypeGroup> = [.mahmuz, .lafif]
        let count = lexicon.roots.filter { !held.contains($0.verbType.group) }.count
        #expect(listing.remainder == .starters(searchableCount: count))
    }
}
