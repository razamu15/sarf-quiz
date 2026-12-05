// How the paradigm grid labels its rows: the person down one side, and each row's gender.

/// How ParadigmGrid labels its rows: where the person labels stand and in which
/// language, and how a row's gender is shown.
///
///     ParadigmGridLabelling(personLabels: .right, language: .arabicOverEnglish, genderMark: .text)
///       غَائِب / 3rd down the right of the he and she rows, m and f beside them
///
/// Used by: ParadigmGrid and FullTablePeek, which take it; ParadigmGridLabelColumns,
/// which works out the columns from it; the Quiz, Results and History screens, which
/// make it from the Full table settings.
public struct ParadigmGridLabelling: Equatable, Sendable {
    /// Where the person labels stand, beside the grid's rows.
    public enum PersonLabels: Equatable, Sendable {
        /// On the right, where an Arabic row starts, beside the singular column.
        case right
        /// On the left, beside the plural column.
        case left
        /// No person labels. The m / f column and the stripe, if shown, go on the right.
        case off
    }

    /// Which language the person labels are written in.
    public enum Language: Equatable, Sendable {
        /// `غَائِب` with `3rd` under it, as the column heads are.
        case arabicOverEnglish
        /// `3rd` alone.
        case english
        /// `غَائِب` alone.
        case arabic
    }

    /// How a row's gender is shown. The I / we row has none.
    public enum GenderMark: Equatable, Sendable {
        /// `m` or `f` in a narrow column beside the row, always in English.
        case text
        /// The row's cells tinted with the gender's soft colour.
        case colour
        /// A stripe of the gender's line colour along the row's outer edge.
        case stripe
        /// Nothing shows the gender.
        case none
    }

    public let personLabels: PersonLabels
    public let language: Language
    public let genderMark: GenderMark

    public init(personLabels: PersonLabels, language: Language, genderMark: GenderMark) {
        self.personLabels = personLabels
        self.language = language
        self.genderMark = genderMark
    }
}
