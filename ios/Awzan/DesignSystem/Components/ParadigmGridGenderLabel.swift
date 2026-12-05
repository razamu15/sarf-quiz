// The words for one gender's mark on the paradigm grid: the short mark and what VoiceOver says.

/// The mark beside a gender's rows: `m`, which VoiceOver reads as `masculine`.
///
/// CHOICE: the mark is English in every language setting, so only the person labels
/// change with the label language.
///
/// Used by: ParadigmGridRowHeads, which holds one per gender; ParadigmGrid's gender mark
/// column; QuizCopy.peekRowHeads.
public struct ParadigmGridGenderLabel: Equatable, Sendable {
    /// The narrow column's text: `m`.
    public let mark: String
    /// What VoiceOver says for it: `masculine`.
    public let spoken: String

    public init(mark: String, spoken: String) {
        self.mark = mark
        self.spoken = spoken
    }
}
