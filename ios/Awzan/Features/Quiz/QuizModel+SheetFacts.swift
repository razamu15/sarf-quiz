// How a question's feedback is laid out on the answer sheet: the root and verbs under the word, the bāb as a note, the rest in the grid.

import SarfQuiz

extension QuizModel {
    /// The sheet's facts for a question's feedback. Each kind of fact has its place: the
    /// root, the word's verb with its form, and the root's Form I verb go in the lines
    /// under the word; the bāb becomes a note; the rest go in the grid, in the parse
    /// card's row order, each under its row's name, then any fact no row asks.
    ///
    ///     يُقَدِّمَانِ, facts root · form II · Form I verb · tense · voice · iʿrāb · doer
    ///       sourceLines   Root ق د م · Verb قَدَّمَ يُقَدِّمُ · Form II · Form I قَدُمَ يَقْدُمُ · “to be old / ancient”
    ///       grid          Tense مُضَارِع · Iʿrāb مَرْفُوع · Voice مَعْرُوف · Pronoun هُمَا
    ///       notes         the feedback's own notes
    ///     تَنْصُرُ, saved before roots were shown     no Root line
    ///
    /// Used by: answerSheet; HistoryQuestionModel, for a saved answer's sheet.
    static func answerSheetFacts(of feedback: Feedback, doerRowName: DoerRowName) -> AnswerSheetFacts {
        var rootLetters: [String]?
        var formName: String?
        var formIVerb: (citation: String, meaning: String)?
        var tense: AnswerSheetFact?
        var irabState: AnswerSheetFact?
        var voice: AnswerSheetFact?
        var doer: AnswerSheetFact?
        // A meaning or a derived noun's kind: no parse row asks it, so it has no name.
        var unnamed: [AnswerSheetFact] = []
        var babNotes: [String] = []
        for fact in feedback.facts {
            switch fact.kind {
            case .root:
                guard let letters = fact.arabic else { preconditionFailure("a root fact names its letters") }
                rootLetters = letters.map(String.init)
            case .form:
                formName = fact.english
            case .formIVerb:
                guard let citation = fact.arabic, let meaning = fact.english else {
                    preconditionFailure("a Form I verb fact names its verb and its meaning")
                }
                formIVerb = (citation, meaning)
            case .bab:
                guard let babVerb = fact.arabic, let vowels = fact.english else {
                    preconditionFailure("a bāb fact names its verb and its vowels")
                }
                babNotes.append(QuizCopy.itFollows(babVerb: babVerb, vowels: vowels))
            case .tense:
                tense = AnswerSheetFact(label: ParseAxis.tense.label(doerRowName: doerRowName),
                                        arabic: fact.arabic, english: fact.english)
            case .irabState:
                irabState = AnswerSheetFact(label: ParseAxis.mood.label(doerRowName: doerRowName),
                                            arabic: fact.arabic, english: fact.english)
            case .voice:
                voice = AnswerSheetFact(label: ParseAxis.voice.label(doerRowName: doerRowName),
                                        arabic: fact.arabic, english: fact.english)
            case .doer:
                doer = AnswerSheetFact(label: ParseAxis.doer.label(doerRowName: doerRowName),
                                       arabic: fact.arabic, english: fact.english)
            case .meaning, .derivedNounType:
                unnamed.append(AnswerSheetFact(label: nil, arabic: fact.arabic, english: fact.english))
            }
        }

        var sourceLines: [AnswerSheetSourceLine] = []
        // An answer saved before the root was shown has none.
        if let rootLetters {
            sourceLines.append(AnswerSheetSourceLine(QuizCopy.rootLabel, .rootLetters(rootLetters)))
        }
        sourceLines.append(AnswerSheetSourceLine(
            QuizCopy.verbLabel, .text(QuizCopy.verbLine(citation: feedback.citation, formName: formName))))
        if let formIVerb {
            sourceLines.append(AnswerSheetSourceLine(
                QuizCopy.formIVerbLabel,
                .text(QuizCopy.formIVerbLine(citation: formIVerb.citation, meaning: formIVerb.meaning))))
        }
        return AnswerSheetFacts(
            word: feedback.word,
            sourceLines: sourceLines,
            grid: [tense, irabState, voice, doer].compactMap { $0 } + unnamed,
            notes: babNotes + feedback.notes)
    }
}
