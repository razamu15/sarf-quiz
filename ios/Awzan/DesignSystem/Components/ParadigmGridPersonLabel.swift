// The words for one person's label on the paradigm grid: Arabic and English.

/// The label beside a person's rows: `غَائِب`, with `3rd` under it.
///
/// CHOICE: the label comes in as text, so its wording is the caller's, as the column
/// heads' is.
///
/// Used by: ParadigmGridRowHeads, which holds one per person; ParadigmGrid's person label
/// column, for the lines to draw; QuizCopy.peekRowHeads.
public struct ParadigmGridPersonLabel: Equatable, Sendable {
    public let arabic: String
    public let english: String

    public init(arabic: String, english: String) {
        self.arabic = arabic
        self.english = english
    }

    /// The lines to draw, top to bottom, in the language the student chose.
    ///
    ///     .arabicOverEnglish   →   [غَائِب, 3rd]
    ///     .english             →   [3rd]
    ///
    /// Used by: ParadigmGrid's person label column, and ParadigmGridPersonLabelTests.
    func lines(in language: ParadigmGridLabelling.Language) -> [Line] {
        switch language {
        case .arabicOverEnglish: [.arabic(arabic), .english(english)]
        case .english: [.english(english)]
        case .arabic: [.arabic(arabic)]
        }
    }

    /// One line of a label, with the language it is written in, which sets its style.
    enum Line: Equatable, Sendable {
        case arabic(String)
        case english(String)
    }
}
