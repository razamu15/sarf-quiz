// The verbs the search lists.

import Foundation
import SarfCore

extension TablesModel {
    /// The playable verbs that match what was typed, in alphabet order. Empty
    /// unless searching.
    ///
    /// A verb matches when its letters (with or without spaces) or the meaning of
    /// any of its forms contains the text. Conjugated words are not searched.
    ///
    ///     "نصر"  "ن ص ر"  "triumph"   all find نصر
    ///     "يَنْصُرُونَ"                 finds nothing
    ///
    /// Used by: the search results list.
    var results: [SearchResult] {
        guard case .searching(let query, _) = stage else { return [] }
        return results(matching: query)
    }

    /// The playable verbs that match a search's text, as `results` describes.
    ///
    /// Used by: `results`, and the comparison's search for its right verb.
    func results(matching query: String) -> [SearchResult] {
        let playable = Set(playableTypes())
        let wanted = query.trimmingCharacters(in: .whitespaces).lowercased()
        return searchIndex.entries
            .filter { playable.contains($0.result.root.verbType) && matches($0, wanted) }
            .map(\.result)
    }

    private func matches(_ entry: TablesSearchIndex.Entry, _ wanted: String) -> Bool {
        if wanted.isEmpty { return true }
        let root = entry.result.root
        return root.key.contains(wanted)
            || root.spacedLetters.contains(wanted)
            || entry.lowercasedMeanings.contains { $0.contains(wanted) }
    }
}
