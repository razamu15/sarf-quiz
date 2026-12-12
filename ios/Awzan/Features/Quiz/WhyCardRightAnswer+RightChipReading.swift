// One right answer of a Why? card's list, from what SarfQuiz says of a right chip.

import SarfQuiz

extension WhyCardRightAnswer {
    /// The chip by its name, whether it was picked, and the card's word behind its pronoun
    /// and particle. A chip with no cell keeps the word alone, which is true of it whatever
    /// its place.
    ///
    ///     manṣūb of يُدَلَّى, picked       manṣūb · you picked this · لَنْ يُدَلَّى
    ///     you (f) of تُسَامِي, left out    you (f) · you missed this · أَنْتِ لَنْ تُسَامِي
    ///
    /// Used by: QuizModel.rowExplanations(lexicon:conjugation:), for each right chip of a
    /// row with nothing picked wrong.
    @MainActor init(_ reading: RightChipReading, cardWord: String) {
        let lead: String?
        let meaning: String?
        switch reading.place {
        case .cell(_, pronoun: let pronoun, particle: let particle, meaning: let english):
            let before = [pronoun?.term.arabic, particle?.arabic].compactMap { $0 }
            lead = before.isEmpty ? nil : before.joined(separator: " ")
            meaning = english
        case .noCell:
            lead = nil
            meaning = nil
        }
        guard let name = QuizModel.chipLabel(reading.key).english else {
            preconditionFailure("a chip of a row that takes several picks has an English name, \(reading.key) has none")
        }
        self.init(name: name, isPicked: reading.isPicked,
                  status: reading.isPicked ? QuizCopy.whyYouPickedThis : QuizCopy.whyYouMissedThis,
                  lead: lead, word: cardWord, meaning: meaning)
    }
}
