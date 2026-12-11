// How a question's feedback is laid out on the answer sheet: the root and the verb beside the word, the pronoun's parts under it, the rest in the grid.

import SarfQuiz

extension QuizModel {
    /// The sheet's facts for a question's feedback. Each kind of fact has its place: the
    /// root, the verb, its form and a Form I verb's bāb go beside the word; the pronoun's
    /// gender, number and person go under the word; the tense, voice and iʿrāb go in the
    /// grid, each under its row's name, then the meaning under its own, then a derived
    /// noun's kind.
    ///
    ///     يُقَدِّمَانِ, facts root · form II · tense · voice · iʿrāb · doer and its parts
    ///       pronounParts   masculine · dual · 3rd person
    ///       source         root ق د م · verb قَدَّمَ يُقَدِّمُ · Form II
    ///       grid           Tense مُضَارِع · Voice مَعْرُوف · Iʿrāb مَرْفُوع
    ///     تَنْصُرُ, Form I                             verb note Form I · bāb نَصَرَ يَنْصُرُ
    ///     an answer saved before the parts were kept   no parts; Pronoun هِيَ in the grid
    ///
    /// Used by: answerSheet; HistoryQuestionModel, for a saved answer's sheet.
    static func answerSheetFacts(of feedback: Feedback, doerRowName: DoerRowName) -> AnswerSheetFacts {
        var rootLetters: [String]?
        var formName: String?
        var babVerb: String?
        var tense: AnswerSheetFact?
        var voice: AnswerSheetFact?
        var irabState: AnswerSheetFact?
        var doer: AnswerSheetFact?
        var doerGender: String?
        var doerNumber: String?
        var doerPerson: String?
        // The meaning, then a derived noun's kind: no parse row asks either.
        var afterTheRows: [AnswerSheetFact] = []
        for fact in feedback.facts {
            switch fact.kind {
            case .root:
                guard let letters = fact.arabic else { preconditionFailure("a root fact names its letters") }
                rootLetters = letters.map(String.init)
            case .form:
                formName = fact.english
            case .bab:
                guard let verb = fact.arabic else { preconditionFailure("a bāb fact names its verb") }
                babVerb = verb
            case .tense:
                tense = AnswerSheetFact(label: ParseAxis.tense.label(doerRowName: doerRowName),
                                        arabic: fact.arabic, english: fact.english)
            case .voice:
                voice = AnswerSheetFact(label: ParseAxis.voice.label(doerRowName: doerRowName),
                                        arabic: fact.arabic, english: fact.english)
            case .irabState:
                irabState = AnswerSheetFact(label: ParseAxis.mood.label(doerRowName: doerRowName),
                                            arabic: fact.arabic, english: fact.english)
            case .doer:
                doer = AnswerSheetFact(label: ParseAxis.doer.label(doerRowName: doerRowName),
                                       arabic: fact.arabic, english: fact.english)
            case .doerGender:
                guard let gender = fact.english else { preconditionFailure("a gender fact has its English") }
                doerGender = gender
            case .doerNumber:
                guard let number = fact.english else { preconditionFailure("a number fact has its English") }
                doerNumber = number
            case .doerPerson:
                guard let person = fact.english else { preconditionFailure("a person fact has its English") }
                doerPerson = QuizCopy.person(person)
            case .meaning:
                afterTheRows.append(AnswerSheetFact(label: QuizCopy.meaningLabel,
                                                    arabic: fact.arabic, english: fact.english))
            case .derivedNounType:
                // FUTURE FIX, a name for a derived noun's kind: no card names it, so its cell has none.
                afterTheRows.append(AnswerSheetFact(label: nil, arabic: fact.arabic, english: fact.english))
            }
        }

        var pronounParts: AnswerSheetPronounParts?
        if let doerNumber, let doerPerson {
            pronounParts = AnswerSheetPronounParts(gender: doerGender, number: doerNumber, person: doerPerson)
        }
        // An answer saved before the pronoun's parts were kept names its pronoun in the grid.
        let pronounInTheGrid = pronounParts == nil ? doer : nil
        return AnswerSheetFacts(
            word: feedback.word,
            pronounParts: pronounParts,
            source: AnswerSheetWordSource(
                rootName: QuizCopy.rootLabel,
                // An answer saved before the root was shown has none.
                rootLetters: rootLetters,
                verbName: QuizCopy.verbLabel,
                verb: feedback.citation,
                verbNote: QuizCopy.verbNote(formName: formName, babVerb: babVerb)),
            grid: [tense, voice, irabState, pronounInTheGrid].compactMap { $0 } + afterTheRows,
            notes: feedback.notes)
    }
}
