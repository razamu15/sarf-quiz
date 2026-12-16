// The words of the setup pop-up and its ? button: heading, button label, row labels, and what a kind not asked always is.

import SarfCore
import SarfQuiz

/// The pop-up's own words. The names of grammar ideas (marfūʿ, Form I, māḍī) are the
/// glossary's.
///
/// Used by: PracticeSetupAsksSheet and PracticeStartRowSection (the ?'s spoken label); PracticeSetupAsksSheetTests.
enum PracticeSetupAsksWording {
    static let heading = "This setup asks"
    /// What a screen reader calls the ? button.
    static let buttonLabel = "What this setup asks"
    /// Closes the pop-up.
    static let done = "Done"
    static let askedLabel = "Asked"
    static let notAskedLabel = "Not asked"

    /// A row by its name, as a sentence names it.
    ///
    ///     .verbType   verb type
    ///     .mood       iʿrāb
    ///
    /// Used by: aRow(_:), cannotStart(_:draft:).
    static func rowName(_ row: PracticeEmptyRow) -> String {
        switch row {
        case .verbType:        return "verb type"
        case .form:            return "form"
        case .tense:           return "tense"
        case .voice:           return "voice"
        case .mood:            return "iʿrāb"
        case .derivedNounType: return "derived noun"
        }
    }

    /// A row by its name with its article, as a sentence asks for one.
    ///
    ///     .verbType   a verb type
    ///     .mood       an iʿrāb
    ///
    /// Used by: PracticeWording.select(_:).
    static func aRow(_ row: PracticeEmptyRow) -> String {
        switch row {
        case .mood:                                                     return "an \(rowName(row))"
        case .verbType, .form, .tense, .voice, .derivedNounType:       return "a \(rowName(row))"
        }
    }

    /// Why the setup gives no question, in full, with where to fix it; for a setup
    /// with every row ticked but no word fitting them all, nil names no row.
    ///
    ///     .tense   You can't start this quiz yet: no tense is selected. Open Which charts and tick at least one.
    ///     nil      You can't start this quiz yet: no word fits every choice on the cards. Tick more to widen the selection.
    ///
    /// Used by: PracticeSetupAsksSheet.cannotStartRows(draft:playableTypes:); PracticeSetupAsksSheetTests.
    static func cannotStart(_ row: PracticeEmptyRow?, draft: PlanDraft) -> String {
        guard let row else {
            return "You can't start this quiz yet: no word fits every choice on the cards. Tick more to widen the selection."
        }
        return "You can't start this quiz yet: no \(rowName(row)) is selected. "
            + "Open \(PracticeWording.title(of: row.card, for: draft)) and tick at least one."
    }

    /// A card's short name, for its row of picks in the pop-up's label column.
    ///
    ///     .verbs                     Verbs
    ///     .charts, derived nouns     Nouns
    ///
    /// Used by: PracticeSetupAsksSheet.cannotStartRows(draft:playableTypes:).
    static func picksLabel(of card: PracticeCard, for draft: PlanDraft) -> String {
        switch card {
        case .quizType: return "Question"
        case .verbs:    return "Verbs"
        case .charts:   return draft.chartAxesApply ? "Charts" : "Nouns"
        }
    }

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
