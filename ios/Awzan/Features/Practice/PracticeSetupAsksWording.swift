// The words of the "This setup asks" block: its heading, its row labels, what a kind not asked always is, and what VoiceOver reads.

import SarfCore
import SarfQuiz

/// The block's own words. The names of grammar ideas (marfūʿ, Form I, māḍī) are the
/// glossary's.
///
/// Used by: PracticeSetupAsksSection; PracticeSetupAsksSectionTests.
enum PracticeSetupAsksWording {
    static let heading = "This setup asks"
    static let askedLabel = "Asked"
    static let notAskedLabel = "Not asked"

    /// What a kind not asked always is, or, with no value to name, its rule's
    /// own reason as it is.
    ///
    ///     always(.voice(.malum), everyWord)            always maʿrūf
    ///     always(.mood(.raf), onlyTense(.mudari))      muḍāriʿ always marfūʿ
    ///     noAnswerInPool, "iʿrāb needs the muḍāriʿ …"  iʿrāb needs the muḍāriʿ in more than one state
    ///
    /// Used by: PracticeSetupAsksSection, for each Not asked chip.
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

    /// What VoiceOver reads for the whole block.
    ///
    ///     This setup asks: about 1,400 words. Asked: Form, Tense, Who the doer can be.
    ///     Not asked: Iʿrāb, muḍāriʿ always marfūʿ; Voice, always maʿrūf.
    ///
    ///     This setup asks: Nothing in scope.
    ///
    /// Used by: PracticeSetupAsksSection, for the block's accessibility label.
    static func spokenSummary(count: (figure: String, unit: String), rows: SetupAsksBlock.Rows) -> String {
        // The figure is written with ≈, which VoiceOver reads badly.
        let figure = count.figure.replacingOccurrences(of: "≈ ", with: "about ")
        let header = "\(heading): \(figure) \(count.unit)."
        switch rows {
        case .nothing:
            return header
        case .asking(let asked, let notAsked):
            let askedSentence = " \(askedLabel): \(asked.joined(separator: ", "))."
            guard !notAsked.isEmpty else { return header + askedSentence }
            let notAskedSentence = " \(notAskedLabel): "
                + notAsked.map { "\($0.label), \($0.detail)" }.joined(separator: "; ") + "."
            return header + askedSentence + notAskedSentence
        }
    }
}
