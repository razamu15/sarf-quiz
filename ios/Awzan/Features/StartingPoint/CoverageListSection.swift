// The three sections of the coverage list: the charts, the kinds of verb and the forms.

/// One section of the coverage list.
///
/// Used by: CoverageList (which are open, which are all ticked), the list's sections;
/// CoverageListTests.
enum CoverageListSection: CaseIterable, Hashable, Sendable {
    case charts, kindsOfVerb, forms
}
