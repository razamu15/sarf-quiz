// The words beside the paradigm grid's rows: a label per person and a mark per gender.

/// Every text the grid writes beside its rows, the way the column heads are the texts
/// over its columns: one label for each person and one mark for each gender.
///
///     heads.personLabel(for: .second)   →   مُخَاطَب / 2nd
///     heads.genderLabel(for: .feminine)   →   f, read as feminine
///
/// Used by: ParadigmGrid and FullTablePeek, which take it; QuizCopy.peekRowHeads, which
/// words it.
public struct ParadigmGridRowHeads: Equatable, Sendable {
    public let third: ParadigmGridPersonLabel
    public let second: ParadigmGridPersonLabel
    public let first: ParadigmGridPersonLabel
    public let masculine: ParadigmGridGenderLabel
    public let feminine: ParadigmGridGenderLabel

    public init(
        third: ParadigmGridPersonLabel, second: ParadigmGridPersonLabel, first: ParadigmGridPersonLabel,
        masculine: ParadigmGridGenderLabel, feminine: ParadigmGridGenderLabel
    ) {
        self.third = third
        self.second = second
        self.first = first
        self.masculine = masculine
        self.feminine = feminine
    }

    /// The label for a person.
    ///
    /// Used by: ParadigmGrid's person label column, and ParadigmGridPersonLabelTests.
    func personLabel(for person: ParadigmGridPerson) -> ParadigmGridPersonLabel {
        switch person {
        case .third: third
        case .second: second
        case .first: first
        }
    }

    /// The mark for a gender.
    ///
    /// Used by: ParadigmGrid's gender mark column, and ParadigmGridPersonLabelTests.
    func genderLabel(for gender: ParadigmGridGender) -> ParadigmGridGenderLabel {
        switch gender {
        case .masculine: masculine
        case .feminine: feminine
        }
    }
}
