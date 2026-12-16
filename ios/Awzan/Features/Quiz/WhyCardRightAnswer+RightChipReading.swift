// One right answer of an Explain card's list, from what SarfQuiz says of a right chip.

import SarfQuiz

extension WhyCardRightAnswer {
    /// The chip by its name, whether it was picked, and the card's word behind its pronoun
    /// and particle. A chip with no cell keeps the word alone, which is true of it whatever
    /// its place.
    ///
    ///     manṣūb of يُدَلَّى, picked       manṣūb · you picked this · لَنْ يُدَلَّى
    ///     2nd of تَنْصُرُ, picked          2nd person · you picked this · أَنْتَ تَنْصُرُ
    ///     you (f) of تُسَامِي, left out    you (f) · you missed this · أَنْتِ لَنْ تُسَامِي
    ///
    /// Used by: QuizModel.rowExplanations(of:doerRowName:lexicon:conjugation:), for each right chip of a
    /// row with nothing picked wrong.
    @MainActor init(_ reading: RightChipReading, cardWord: String) {
        let pronoun: String?
        let particle: String?
        let meaning: String?
        switch reading.place {
        case .cell(_, pronoun: let slot, particle: let governing, meaning: let english):
            pronoun = slot?.term.arabic
            particle = governing?.arabic
            meaning = english
        case .noCell:
            pronoun = nil
            particle = nil
            meaning = nil
        }
        self.init(name: Self.name(of: reading.key), isPicked: reading.isPicked,
                  status: reading.isPicked ? QuizCopy.whyYouPickedThis : QuizCopy.whyYouMissedThis,
                  pronoun: pronoun, particle: particle, word: cardWord, meaning: meaning)
    }

    // CHOICE: a Person answer says "person" after its ordinal, since a bare "2nd" in a
    // list reads as a place in the list; the chip on the card keeps the bare ordinal.
    /// A right answer's name in the list, said in full: its chip's English, a Person
    /// chip's with "person" after it, and mabnī's with its note.
    ///
    ///     grammaticalPerson(.second)   2nd person
    ///     irabState(.mabni)            mabnī — no iʿrāb
    ///     pronounSlot(.p2ms)           you (m)
    ///
    /// Used by: init(_:cardWord:).
    @MainActor private static func name(of key: OptionKey) -> String {
        switch key {
        case .grammaticalPerson(let person):
            return QuizCopy.person(person.term.english)
        case .irabState(let state):
            return state.term.englishWithNote
        case .form, .tense, .voice, .pronounSlot, .grammaticalGender, .grammaticalNumber, .derivedNounType, .word:
            guard let english = QuizModel.chipLabel(key).english else {
                preconditionFailure("a chip of a row that takes several picks has an English name, \(key) has none")
            }
            return english
        }
    }
}
