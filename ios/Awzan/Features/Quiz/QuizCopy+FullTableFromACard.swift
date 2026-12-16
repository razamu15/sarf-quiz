// The words of the full table opened from an Explain card: the line over it that says the answer, and its cells' captions.

import SarfCore
import SarfQuiz

extension QuizCopy {
    /// The one line over the table that says what the row is and what was picked, each
    /// pick marked ✓ or ✕. A pronoun is its Arabic, with its genders after it where the
    /// same pronoun is said of both; any other chip is its English name.
    ///
    ///     right هُمَا (f), أَنْتُمَا (m), أَنْتُمَا (f); picked هُمَا (f), هُوَ
    ///         It is هُمَا (f) or أَنْتُمَا (m, f). You picked هُمَا (f) ✓ and هُوَ ✕.
    ///     right feminine; picked masculine
    ///         It is feminine. You picked masculine ✕.
    ///
    /// Used by: QuizModel.whyCardTable(of:row:judgement:); QuizCopyFullTableFromACardTests.
    @MainActor static func tableAnswerLine(right: [OptionKey], pickedRight: [OptionKey], pickedWrong: [OptionKey]) -> String {
        precondition(!right.isEmpty, "a row has a right chip")
        precondition(!(pickedRight + pickedWrong).isEmpty, "a checked row has a pick")
        let rightNames = chipNames(right)
        let pickNames = chipNames(pickedRight).map { "\($0) ✓" } + chipNames(pickedWrong).map { "\($0) ✕" }
        return "It is \(list(rightNames, joinedBy: "or")). You picked \(list(pickNames, joinedBy: "and"))."
    }

    /// The captions under the table's marked cells.
    ///
    ///     a right pick                         ✓ you picked
    ///     a right answer left out, beside one   ✓ also right
    ///     a right answer, with none picked      ✓ right
    ///     a wrong pick                         ✕ you picked
    ///
    /// Used by: QuizPeekModel, for a Pronoun, Gender, Person or Number card's table; QuizCopyFullTableFromACardTests.
    static let tableYouPicked = "you picked"
    static let tableAlsoRight = "also right"
    static let tableRight = "right"

    /// The chips' names in the line, in order. Pronouns said the same way are one name
    /// with their genders: أَنْتُمَا (m) and أَنْتُمَا (f) are أَنْتُمَا (m, f).
    ///
    /// Used by: tableAnswerLine(right:pickedRight:pickedWrong:).
    @MainActor private static func chipNames(_ keys: [OptionKey]) -> [String] {
        var names: [String] = []
        var gendersByPronoun: [String: [PronounGender]] = [:]
        for key in keys {
            guard case .pronounSlot(let slot) = key else {
                guard let english = QuizModel.chipLabel(key).english else {
                    preconditionFailure("a chip of a row about the pronoun has an English name, \(key) has none")
                }
                names.append(english)
                continue
            }
            let pronoun = slot.term.arabic
            if gendersByPronoun[pronoun] == nil { names.append(pronoun) }
            gendersByPronoun[pronoun, default: []].append(slot.gender)
        }
        return names.map { name in
            guard let genders = gendersByPronoun[name], saidOfBothGenders(name) else { return name }
            let marks = genders.map(genderMark)
            return "\(name) (\(marks.joined(separator: ", ")))"
        }
    }

    /// Whether one Arabic pronoun is said of a masculine and a feminine slot: هُمَا and أَنْتُمَا.
    ///
    /// Used by: chipNames(_:).
    private static func saidOfBothGenders(_ pronoun: String) -> Bool {
        PronounSlot.allCases.filter { $0.term.arabic == pronoun }.count > 1
    }

    /// The short mark of a slot's gender, as the table's rows have it: m, f.
    ///
    /// Used by: chipNames(_:).
    private static func genderMark(_ gender: PronounGender) -> String {
        switch gender {
        case .masculine: return peekRowHeads.masculine.mark
        case .feminine:  return peekRowHeads.feminine.mark
        case .common:    preconditionFailure("a pronoun said of both genders has a slot for each, not a common one")
        }
    }

    /// Names joined as a sentence says them: `A`, `A or B`, `A, B or C`.
    ///
    /// Used by: tableAnswerLine(right:pickedRight:pickedWrong:).
    private static func list(_ names: [String], joinedBy word: String) -> String {
        precondition(!names.isEmpty, "a list in the line names something")
        if names.count == 1 { return names[0] }
        return "\(names.dropLast().joined(separator: ", ")) \(word) \(names[names.count - 1])"
    }
}
