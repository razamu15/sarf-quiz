// The few verbs the Tables search lists before anything is typed.

/// The roots the search opens with, written out in the order they are listed. Plain
/// textbook verbs, one or more for each kind of verb a student meets first.
///
///     نصر  كتب  علم  مدد  وعد  قول  بيع  رمي
///
/// Used by: TablesModel.searchListing(matching:); TablesStarterVerbsTests.
enum TablesStarterVerbs {
    /// Root keys as the lexicon writes them: letters, no spaces.
    static let rootKeys = ["نصر", "كتب", "علم", "مدد", "وعد", "قول", "بيع", "رمي"]
}
