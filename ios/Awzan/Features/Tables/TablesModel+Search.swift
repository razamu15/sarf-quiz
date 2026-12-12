// The verbs the search matches, and the short list it shows of them.

import Foundation
import SarfCore

extension TablesModel {
    /// Every playable verb that matches what was typed, in alphabet order, with no
    /// cap. Empty unless searching. The screen shows `searchListing(matching:)`.
    ///
    /// A verb matches when its letters (with or without spaces) or the meaning of
    /// any of its forms contains the text. Conjugated words are not searched.
    ///
    ///     "نصر"  "ن ص ر"  "triumph"   all find نصر
    ///     "يَنْصُرُونَ"                 finds nothing
    ///
    /// Used by: the previews and the Tables tests, which read the whole match.
    var results: [SearchResult] {
        guard case .searching(let query, _) = stage else { return [] }
        return results(matching: query)
    }

    /// The playable verbs that match a search's text, as `results` describes.
    ///
    /// Used by: `results`, searchListing(matching:).
    func results(matching query: String) -> [SearchResult] {
        let playable = Set(playableTypes())
        let wanted = query.trimmingCharacters(in: .whitespaces).lowercased()
        return searchIndex.entries
            .filter { playable.contains($0.result.root.verbType) && matches($0, wanted) }
            .map(\.result)
    }

    // CHOICE: a letter or two still matches thousands of verbs, so the list stops at 50
    // and says how many more there are.
    /// The most rows a typed search lists.
    static let searchListingLimit = 50

    /// The rows to draw for a search's text, and what to say about the rest. Nothing
    /// typed lists the starter verbs, left out when their type is held back;
    /// anything typed lists the first `searchListingLimit` matches.
    ///
    ///     ""        8 starter rows, a line to search for the rest
    ///     "a"       50 of 812 matches, a line to type more
    ///
    /// Used by: the Tables screen, while searching; `searchListing`, for the comparison's search.
    func searchListing(matching query: String) -> TablesSearchListing {
        let matched = results(matching: query)
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else {
            // With no verb playable there is nothing to search for either.
            guard !matched.isEmpty else { return TablesSearchListing(rows: [], remainder: .complete) }
            let starters = TablesStarterVerbs.rootKeys.compactMap { key in matched.first { $0.root.key == key } }
            return TablesSearchListing(rows: starters, remainder: .starters(searchableCount: matched.count))
        }
        guard matched.count > Self.searchListingLimit else {
            return TablesSearchListing(rows: matched, remainder: .complete)
        }
        return TablesSearchListing(rows: Array(matched.prefix(Self.searchListingLimit)),
                                   remainder: .cut(shown: Self.searchListingLimit, matched: matched.count))
    }

    private func matches(_ entry: TablesSearchIndex.Entry, _ wanted: String) -> Bool {
        if wanted.isEmpty { return true }
        let root = entry.result.root
        return root.key.contains(wanted)
            || root.spacedLetters.contains(wanted)
            || entry.lowercasedMeanings.contains { $0.contains(wanted) }
    }
}
