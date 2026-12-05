// The name over one column of the paradigm grid: Arabic, with its English under it.

/// The name over one column: `مُفْرَد`, with `one` under it.
///
/// CHOICE: the heads come in as text, so their wording is the caller's, as every other
/// text on the grid is.
///
/// CHOICE: it lives beside ParadigmGrid, the one view that draws it.
///
/// Used by: ParadigmGrid, and FullTablePeek, which passes them through;
/// QuizCopy.peekColumnHeads.
public struct ParadigmGridColumnHead: Equatable, Sendable {
    public let arabic: String
    public let english: String

    public init(arabic: String, english: String) {
        self.arabic = arabic
        self.english = english
    }
}
