// How a question's feedback is laid out on the answer sheet: the form in the headline, the bāb as a note, the rest in the line.

import SarfQuiz

extension QuizModel {
    /// The sheet's facts for a question's feedback. Each kind of fact has its place: the
    /// form goes beside the word's verb, the bāb becomes a note, and every other fact
    /// goes in the line, in the order it was made.
    ///
    ///     تَكْتُبُ, facts form I · tense · voice · iʿrāb · doer · bāb
    ///       word   تَكْتُبُ     source   from كَتَبَ يَكْتُبُ · Form I
    ///       line   مُضَارِع · مَعْرُوف · مَرْفُوع · هِيَ
    ///       notes  It follows نَصَرَ يَنْصُرُ, fatḥa / ḍamma. · the feedback's own notes
    ///
    /// Used by: answerSheet; HistoryQuestionModel, for a saved answer's sheet.
    static func answerSheetFacts(of feedback: Feedback) -> AnswerSheetFacts {
        var formName: String?
        var line: [AnswerSheetFact] = []
        var babNotes: [String] = []
        for fact in feedback.facts {
            switch fact.kind {
            case .form:
                formName = fact.english
            case .bab:
                guard let babVerb = fact.arabic, let vowels = fact.english else {
                    preconditionFailure("a bāb fact names its verb and its vowels")
                }
                babNotes.append(QuizCopy.itFollows(babVerb: babVerb, vowels: vowels))
            case .tense, .voice, .irabState, .doer, .meaning, .derivedNounType:
                line.append(AnswerSheetFact(arabic: fact.arabic, english: fact.english))
            // The sheet has no place for the root or the Form I verb yet.
            case .root, .formIVerb:
                break
            }
        }
        return AnswerSheetFacts(
            word: feedback.word,
            source: QuizCopy.sourceLine(citation: feedback.citation, formName: formName),
            line: line,
            notes: babNotes + feedback.notes)
    }
}
