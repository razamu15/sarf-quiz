// What an answer option stands for: the typed value that is graded and saved.

import SarfCore

// CHOICE: a key is a typed value of ten kinds, not a string. An option saves no
// label: the glossary names each key, so a relabel shows in old answers too.
/// What one option means. Grading compares these, never positions, and an
/// answer saves them.
///
///     a Form chip             form(.iii)
///     a Tense chip            tense(.mudari)
///     an Iʿrāb chip           irabState(.mabni)
///     a Voice chip            voice(.majhul)
///     a doer chip             pronounSlot(.p3fs)
///     a Gender chip           grammaticalGender(.feminine)
///     a Person chip           grammaticalPerson(.third)
///     a Number chip           grammaticalNumber(.dual)
///     a which-derivative      derivedNounType(.ismFail)
///     a derived-noun option   word("مُسْتَخْرَج")
///     a meaning option        word("تُنْصَرَ")   the bare verb; its لَنْ is on the option
///
/// A key is not shown as it is. The glossary names a typed key, and a word is
/// its own label.
///
/// Used by: AnswerOption, Submission, GivenAnswer, AxisJudgement, the tips, the
/// glossary.
public enum OptionKey: Hashable, Sendable {
    case form(VerbForm)
    case tense(Tense)
    case irabState(IrabState)
    case voice(Voice)
    case pronounSlot(PronounSlot)
    case grammaticalGender(GrammaticalGender)
    case grammaticalPerson(GrammaticalPerson)
    case grammaticalNumber(GrammaticalNumber)
    case derivedNounType(DerivedNounType)
    /// An Arabic word exactly as the engine wrote it: one word, never empty,
    /// never with its particle joined on.
    case word(String)
}

// CHOICE: a key is saved as one field named after its case, {"tense":"madi"},
// written by hand because Swift's own coding would save {"tense":{"_0":"madi"}}.
extension OptionKey: Codable {
    private enum CodingKeys: String, CodingKey {
        case form, tense, irabState, voice, pronounSlot, grammaticalGender, grammaticalPerson, grammaticalNumber
        case derivedNounType, word
    }

    /// Any field name at all, so a saved key's unknown fields are counted, not
    /// skipped.
    ///
    /// Used by: init(from:) below.
    private struct SavedFieldName: CodingKey {
        let stringValue: String
        init(stringValue: String) { self.stringValue = stringValue }
        var intValue: Int? { nil }
        init?(intValue: Int) { nil }
    }

    public init(from decoder: Decoder) throws {
        let savedFields = try decoder.container(keyedBy: SavedFieldName.self).allKeys.map(\.stringValue)
        let container = try decoder.container(keyedBy: CodingKeys.self)
        guard savedFields.count == 1, let field = container.allKeys.first else {
            throw DecodingError.dataCorrupted(DecodingError.Context(
                codingPath: container.codingPath,
                debugDescription: "an option key has exactly one known field, found \(savedFields.sorted())"))
        }
        switch field {
        case .form:            self = .form(try container.decode(VerbForm.self, forKey: field))
        case .tense:           self = .tense(try container.decode(Tense.self, forKey: field))
        case .irabState:       self = .irabState(try container.decode(IrabState.self, forKey: field))
        case .voice:           self = .voice(try container.decode(Voice.self, forKey: field))
        case .pronounSlot:     self = .pronounSlot(try container.decode(PronounSlot.self, forKey: field))
        case .grammaticalGender: self = .grammaticalGender(try container.decode(GrammaticalGender.self, forKey: field))
        case .grammaticalPerson: self = .grammaticalPerson(try container.decode(GrammaticalPerson.self, forKey: field))
        case .grammaticalNumber: self = .grammaticalNumber(try container.decode(GrammaticalNumber.self, forKey: field))
        case .derivedNounType: self = .derivedNounType(try container.decode(DerivedNounType.self, forKey: field))
        case .word:
            let word = try container.decode(String.self, forKey: field)
            // CHOICE: a saved word that is empty or holds a space is refused, never
            // trimmed: a key is one bare word, with any particle kept apart.
            guard !word.isEmpty, !word.contains(where: \.isWhitespace) else {
                throw DecodingError.dataCorruptedError(
                    forKey: field, in: container, debugDescription: "a word key is one word, found \"\(word)\"")
            }
            self = .word(word)
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .form(let form):           try container.encode(form, forKey: .form)
        case .tense(let tense):         try container.encode(tense, forKey: .tense)
        case .irabState(let state):     try container.encode(state, forKey: .irabState)
        case .voice(let voice):         try container.encode(voice, forKey: .voice)
        case .pronounSlot(let slot):    try container.encode(slot, forKey: .pronounSlot)
        case .grammaticalGender(let gender): try container.encode(gender, forKey: .grammaticalGender)
        case .grammaticalPerson(let person): try container.encode(person, forKey: .grammaticalPerson)
        case .grammaticalNumber(let number): try container.encode(number, forKey: .grammaticalNumber)
        case .derivedNounType(let type): try container.encode(type, forKey: .derivedNounType)
        case .word(let word):           try container.encode(word, forKey: .word)
        }
    }
}
