// What a cell of the tip book can be split by, and the box a word goes in.

import SarfCore
import SarfQuiz

/// One thing about a word that a cell can be split by. The raw value is what the
/// JSON writes after `splitBy`.
///
///     يَكْتُبُ   naqis "ordinary" · verbType "salim" · form "I" · mood "raf" · pronoun "3ms"
///
/// Used by: TipCell.split; the book's check, for the boxes a split must have.
enum TipCellAxis: String, Decodable, Sendable {
    case naqis, verbType, form, voice, tense, mood, pronoun

    /// Every box a split by this must have. Inside a `naqis` box, a split by verb
    /// type has only the types of that box.
    ///
    /// Used by: TipBook.check(_:in:settled:at:).
    func boxNames(settled: [TipCellAxis: String]) -> [String] {
        switch self {
        case .naqis:    return ["ordinary", "naqis"]
        case .verbType:
            guard let naqis = settled[.naqis] else { return VerbType.allCases.map(\.rawValue) }
            return VerbType.allCases.filter { Self.naqisBox(of: $0) == naqis }.map(\.rawValue)
        case .form:     return VerbForm.allCases.map(\.rawValue)
        case .voice:    return Voice.allCases.map(\.rawValue)
        case .tense:    return Tense.allCases.map(\.rawValue)
        case .mood:     return Mood.allCases.map(\.rawValue)
        case .pronoun:  return PronounSlot.allCases.map(\.rawValue)
        }
    }

    /// The box this word goes in. Nil when the word has no such value: a past has
    /// no mood, and a derived noun has no pronoun.
    ///
    /// Used by: TipCell.box(for:).
    func value(of word: WordSpec) -> String? {
        switch self {
        case .naqis:    return Self.naqisBox(of: word.verbType)
        case .verbType: return word.verbType.rawValue
        case .form:     return word.form.rawValue
        case .voice:    return word.voice?.rawValue
        case .tense:    return word.tense?.rawValue
        case .mood:     return word.mood?.rawValue
        case .pronoun:  return word.slot?.rawValue
        }
    }

    /// Which `naqis` box a verb type is in. The lafīf types are in neither.
    private static func naqisBox(of verbType: VerbType) -> String? {
        switch verbType.group {
        case .naqis:                                   return "naqis"
        case .salim, .mahmuz, .mudaaf, .mithal, .ajwaf: return "ordinary"
        case .lafif:                                   return nil
        }
    }
}
