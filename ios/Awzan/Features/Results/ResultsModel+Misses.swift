// How Results reads one wrong answer: the word it was about, what was said beside what was right, and its tip.

import SarfQuiz

extension ResultsModel {
    // Off the main actor, since a Miss, which isn't on it, reads it too.
    /// The word a question was about, as Results writes it. A question has no
    /// word field: the word is on the card when the card shows it, and is the
    /// answer when the card describes it.
    ///
    ///     parse         تَنْصُرُ          the word on the card
    ///     derivedKind   مُسْتَخْرَج       the noun on the card
    ///     derivedPick   مُسْتَخْرِج       the right option
    ///     fromMeaning   لَمْ يُعَلِّمَا     the right option, behind its particle
    ///     produce       يَنْصُرَ          the accepted spelling
    ///
    /// Used by: Miss (the card's word), vocabulary(of:), ResultsModelTests (the
    /// words an endless run's vocabulary lists).
    nonisolated static func word(of question: Question) -> String {
        switch (question.prompt, question.response) {
        // The card shows the word.
        case (.word(let text, _), _), (.derivedWord(let text, _), _):
            return text
        // The card describes the word, so the word is the answer.
        case (.spec, .typed(let acceptedWord)):
            return acceptedWord
        case (.meaning, .choice(_, let options)), (.derivedRequest, .choice(_, let options)):
            return rightWord(among: options)
        case (.spec, _), (.meaning, _), (.derivedRequest, _):
            preconditionFailure("a \(question.category) question's prompt and response don't go together")
        }
    }

    // CHOICE: anything but one right word option stops the app.
    /// The one right option of a choice question whose options are words, as
    /// Results writes it.
    ///
    ///     لَمْ · يُعَلِّمَا   →   لَمْ يُعَلِّمَا
    ///     مُسْتَخْرِج         →   مُسْتَخْرِج
    ///
    /// Used by: word(of:).
    private nonisolated static func rightWord(among options: [AnswerOption]) -> String {
        let right = options.filter(\.isCorrect)
        guard right.count == 1, let option = right.first, case .word(let word) = option.key else {
            preconditionFailure("a question that describes its word has one right word option, not \(right.map(\.key))")
        }
        return writtenWord(word, behind: option.governingParticle)
    }

    // CHOICE: a particle is joined to its word by one space, as a meaning option
    // prints it.
    /// A word option's word as Results writes it, behind the particle that
    /// governs it, if one does.
    ///
    ///     يُعَلِّمَا, لَمْ   →   لَمْ يُعَلِّمَا
    ///     مُسْتَخْرِج, nil   →   مُسْتَخْرِج
    ///
    /// Used by: rightWord(among:), the miss sentences (a word picked or right).
    nonisolated static func writtenWord(_ word: String, behind particle: String?) -> String {
        guard let particle else { return word }
        return "\(particle) \(word)"
    }
}

extension ResultsModel.Miss {
    /// A wrong answer, as its miss card shows it.
    ///
    /// Used by: ResultsModel.init(finished:), for each wrong answer.
    init(_ answer: Answer) {
        word = ResultsModel.word(of: answer.question)
        readings = answer.question.feedback.readings
        whatWasSaid = Self.whatWasSaid(in: answer)
        // CHOICE: the first of the tips the answer sheet showed, so Results
        // teaches the same rule the quiz did.
        tip = Tip.shown(for: answer).first
        wordSpec = answer.question.wordSpec
        chart = QuizModel.fullTableChart(of: answer.question)
    }

    /// What was given beside what was right, as options. A parse card keeps
    /// only its rows answered wrong.
    ///
    ///     the parse card for تَنْصُرُ, the doer row wrong   →   parse: doer, picked [she], right [she, you (m)]
    ///
    /// Used by: init(_:).
    private static func whatWasSaid(in answer: Answer) -> ResultsModel.WhatWasSaid {
        switch (answer.question.response, answer.given) {
        case (.choice(_, let options), .choice(let picked)):
            return .choice(picked: options.filter { picked.contains($0.key) }, right: options.filter(\.isCorrect))
        case (.typed, .typed(let text, let divergeAt)):
            // grade() gives no letter only when the two words are the same, which is no miss.
            guard let divergeAt else {
                preconditionFailure("a typed miss differs from the accepted word at some letter")
            }
            return .typed(text: text, divergeAt: divergeAt)
        case (.parse(let rows), .parse(let judgements)):
            return .parse(rowsMissed: judgements.filter { !$0.isCorrect }.map { judgement in
                guard let row = rows.first(where: { $0.axis == judgement.axis }) else {
                    preconditionFailure("the \(judgement.axis) row was judged, and the card doesn't ask it")
                }
                return ResultsModel.MissedRow(axis: judgement.axis,
                                              picked: row.options.filter { judgement.picked.contains($0.key) },
                                              right: row.options.filter(\.isCorrect))
            })
        case (.choice, _), (.typed, _), (.parse, _):
            preconditionFailure("a \(answer.question.category) answer was given in another mode than its question's")
        }
    }
}
