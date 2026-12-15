// The words of the setup pop-up and its ⓘ button: heading, button label, row labels, and what a kind not asked always is.

import SarfCore
import SarfQuiz

/// The pop-up's own words. The names of grammar ideas (marfūʿ, Form I, māḍī) are the
/// glossary's.
///
/// Used by: PracticeSetupAsksSheet and PracticeStartRowSection (the ⓘ's spoken label); PracticeSetupAsksSheetTests.
enum PracticeSetupAsksWording {
    static let heading = "This setup asks"
    /// What a screen reader calls the ⓘ button.
    static let buttonLabel = "What this setup asks"
    /// Closes the pop-up.
    static let done = "Done"
    static let askedLabel = "Asked"
    static let notAskedLabel = "Not asked"

    /// What a kind not asked always is, or, with no value to name, its rule's
    /// own reason as it is.
    ///
    ///     always(.voice(.malum), everyWord)            always maʿrūf
    ///     always(.mood(.raf), onlyTense(.mudari))      muḍāriʿ always marfūʿ
    ///     noAnswerInPool, "iʿrāb needs the muḍāriʿ …"  iʿrāb needs the muḍāriʿ in more than one state
    ///
    /// Used by: PracticeSetupAsksSheet, for each Not asked chip.
    static func detail(of answer: NotAskedAnswer, reason: String) -> String {
        switch answer {
        case .always(let value, .everyWord):
            return "always \(name(of: value))"
        case .always(let value, .onlyTense(let tense)):
            return "\(tense.term.english) always \(name(of: value))"
        // CHOICE: the rule's reason, not a made-up value, when no word has the fact.
        case .noAnswerInPool:
            return reason
        }
    }

    // CHOICE: each value by the glossary's English, as its chip on the cards or the
    // parse card reads it.
    /// A value as the glossary names it.
    ///
    ///     .mood(.raf)                  marfūʿ
    ///     .form(.i)                    I
    ///     .pronounGender(.common)      common to both
    ///
    /// Used by: detail(of:reason:).
    static func name(of value: PoolFactValue) -> String {
        switch value {
        case .form(let form), .derivedNounForm(let form): return form.term.english
        case .tense(let tense):                           return tense.term.english
        case .mood(let mood):                             return mood.term.english
        case .voice(let voice):                           return voice.term.english
        case .pronounSlot(let slot):                      return slot.term.english
        case .pronounPerson(let person):                  return person.term.english
        case .derivedNounType(let type):                  return type.term.english
        case .pronounGender(let gender):
            switch gender {
            case .masculine: return GrammaticalGender.masculine.term.english
            case .feminine:  return GrammaticalGender.feminine.term.english
            // أَنَا and نَحْنُ are said by a man and a woman alike.
            case .common:    return commonGender
            }
        case .pronounNumber(let number):
            switch number {
            case .singular: return GrammaticalNumber.singular.term.english
            case .dual:     return GrammaticalNumber.dual.term.english
            case .plural:   return GrammaticalNumber.plural.term.english
            }
        }
    }

    /// The gender of the first person, which has none of its own.
    ///
    /// Used by: name(of:).
    static let commonGender = "common to both"
}
