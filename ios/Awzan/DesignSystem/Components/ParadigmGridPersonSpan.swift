// The rows one person holds in a paradigm grid layout, which one person label stands beside.

/// A run of rows in the same person, by place: the he and she rows are 0..<2.
///
///     fullChart   →   third 0..<2 · second 2..<4 · first 4..<5
///
/// Used by: ParadigmGridLayout.personSpans; ParadigmGrid's person label column, which
/// draws one label over each; and ParadigmGridLayoutTests.
struct ParadigmGridPersonSpan: Equatable, Sendable {
    let person: ParadigmGridPerson
    /// The places of its rows, top to bottom.
    let rows: Range<Int>
}
