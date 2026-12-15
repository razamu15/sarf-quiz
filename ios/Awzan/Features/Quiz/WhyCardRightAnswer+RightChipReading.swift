// One right answer of an Explain card's list, from what SarfQuiz says of a right chip.

import SarfQuiz

extension WhyCardRightAnswer {
    /// The chip by its name, whether it was picked, and the card's word behind its pronoun
    /// and particle. A chip with no cell keeps the word alone, which is true of it whatever
    /// its place.
    ///
    ///     manṣūb of يُدَلَّى, picked       manṣūb · you picked this · لَنْ يُدَلَّى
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
        guard let name = QuizModel.chipLabel(reading.key).english else {
            preconditionFailure("a chip of a row that takes several picks has an English name, \(reading.key) has none")
        }
        self.init(name: name, isPicked: reading.isPicked,
                  status: reading.isPicked ? QuizCopy.whyYouPickedThis : QuizCopy.whyYouMissedThis,
                  pronoun: pronoun, particle: particle, word: cardWord, meaning: meaning)
    }
}
