// The Full table settings, made into the labelling the paradigm grid takes.

extension Settings {
    /// The three Full table settings as the one value the grid takes. Each case is
    /// written out, so a new choice is a compile error here.
    ///
    ///     person labels Right, language Both, gender m / f
    ///       →   ParadigmGridLabelling(personLabels: .right, language: .arabicOverEnglish, genderMark: .text)
    ///
    /// Used by: the Quiz and Results screens' Full table.
    var fullTableLabelling: ParadigmGridLabelling {
        let personLabels: ParadigmGridLabelling.PersonLabels
        switch self[.fullTablePersonLabels] {
        case .right: personLabels = .right
        case .left:  personLabels = .left
        case .off:   personLabels = .off
        }
        let language: ParadigmGridLabelling.Language
        switch self[.fullTableLabelLanguage] {
        case .arabicOverEnglish: language = .arabicOverEnglish
        case .english:           language = .english
        case .arabic:            language = .arabic
        }
        let genderMark: ParadigmGridLabelling.GenderMark
        switch self[.fullTableGenderMark] {
        case .text:   genderMark = .text
        case .colour: genderMark = .colour
        case .stripe: genderMark = .stripe
        case .none:   genderMark = .none
        }
        return ParadigmGridLabelling(personLabels: personLabels, language: language, genderMark: genderMark)
    }
}
