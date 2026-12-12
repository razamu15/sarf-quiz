// What the Tables search shows: which verb rows, and what to say about the verbs not shown.

/// The rows the search draws and what it says about the rest. Made by the model, so
/// the view only draws it.
///
///     nothing typed     8 starter rows,  .starters(searchableCount: 2,719)
///     "a"               first 50 rows,   .cut(shown: 50, matched: 812)
///     "triumph"         3 rows,          .complete
///
/// Used by: the Tables screen, while searching; the comparison's editor, for the
/// right verb.
struct TablesSearchListing: Equatable {
    /// What the list leaves out.
    enum Remainder: Equatable {
        /// Nothing was typed: these are a few starters, and any verb is found by searching.
        case starters(searchableCount: Int)
        /// More verbs matched than the list holds.
        case cut(shown: Int, matched: Int)
        /// Every match is in the list, or none matched.
        case complete
    }

    let rows: [TablesModel.SearchResult]
    let remainder: Remainder
}
