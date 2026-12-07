// Every root as the Tables search reads it, worked out once.

import SarfCore

/// Every root's search row, in Arabic alphabet order, with the lower-cased meanings typed English is matched
/// against. Made once and kept: each row's citation costs two conjugations, too many to redo for thousands of
/// roots on every redraw of the list.
///
///     قول   row قَالَ يَقُولُ "to say" · 7 forms · Hollow   meanings "to say", "to tell", …
///
/// Used by: TablesModel (makes one on the first search), its `results(matching:)`.
struct TablesSearchIndex {
    /// One root: its row, and every meaning of every form in lower case.
    struct Entry {
        let result: TablesModel.SearchResult
        let lowercasedMeanings: [String]
    }

    /// Every root, in alphabet order, which is the order the search lists.
    let entries: [Entry]

    init(lexicon: LexiconService, conjugation: ConjugationService) {
        // Arabic letters sit in Unicode in alphabet order (ء ب ت ... ي), so comparing
        // letter by letter sorts the roots.
        let alphabetical = lexicon.roots.sorted {
            $0.key.unicodeScalars.lexicographicallyPrecedes($1.key.unicodeScalars) { $0.value < $1.value }
        }
        entries = alphabetical.map { root in
            Entry(result: Self.result(for: root, conjugation: conjugation),
                  lowercasedMeanings: root.forms.values.flatMap { $0.meanings.map { $0.lowercased() } })
        }
    }

    /// The row a root opens in: Form I, or its first form when it has none.
    private static func result(for root: Root, conjugation: ConjugationService) -> TablesModel.SearchResult {
        // recordedForms starts at Form I, so a root without one opens in its first.
        guard let form = root.recordedForms.first, let details = root.forms[form] else {
            preconditionFailure("root \(root.key) has no forms")
        }
        return TablesModel.SearchResult(
            root: root,
            form: form,
            citation: conjugation.citation(root, form: form),
            meanings: details.meanings,
            formCount: root.forms.count,
            group: root.verbType.group)
    }
}
