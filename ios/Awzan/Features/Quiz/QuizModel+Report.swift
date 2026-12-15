// The question on screen as a report carries it: its quiz, what its card showed, and its graded answer once checked.

import SarfQuiz

extension QuizModel {
    /// The question on screen, written out for a report. Before Check it has no answer;
    /// after, the run's graded answer, each option named as Results names it.
    ///
    ///     parse, before Check   quiz "Break down the word" · card word تَنْصُرُ · answer nil
    ///     parse, checked        … · answer parse(isCorrect: false, rows: Form ✓ … Pronoun ✕)
    ///
    /// Used by: the Quiz screen, for the report form opened from the bar or the open sheet.
    var reportedQuestion: ReportedQuestion {
        let question = run.currentQuestion
        return ReportedQuestion(quizName: question.quizType.term.english,
                                card: Self.reportedCard(of: question, doerRowName: doerRowName),
                                answer: run.currentAnswer.map { Self.reportedAnswer($0, doerRowName: doerRowName) })
    }

    /// What the card showed, on one line. A card that describes its word is written as
    /// the card has it, never with the word, which is the answer.
    ///
    ///     word             تَنْصُرُ
    ///     meaning          “she will not be helped” · root ن ص ر
    ///     derivedRequest   اِسْتَمَدَّ “to seek help” · Form X · doer noun
    ///     spec             ظ ه ر “to appear” · Form I · present · maʿrūf · marfūʿ · he
    ///
    /// Used by: reportedQuestion.
    static func reportedCard(of question: Question, doerRowName: DoerRowName) -> ReportedCard {
        let root = question.wordSpec.rootLetters.joined(separator: " ")
        switch question.prompt {
        case .word(let text, _), .derivedWord(let text, _):
            return .word(text)
        case .meaning(let reading):
            return .described("\(reading.quotedAsMeaning) · root \(root)")
        case .derivedRequest(let verb, let gloss):
            guard case .derivedRequest(_, _, let pills) = QuizDerivedRequestPrompt.content(
                verb: verb, gloss: gloss, wordSpec: question.wordSpec) else {
                preconditionFailure("a derived request's card is a derived request")
            }
            return .described(([verb + " " + gloss.quotedAsMeaning] + pills.map(\.english)).joined(separator: " · "))
        case .spec(let gloss):
            guard case .spec(_, _, _, let facts) = QuizSpecPrompt.content(
                gloss: gloss, wordSpec: question.wordSpec, doerRowName: doerRowName) else {
                preconditionFailure("a write-the-word card is a spec")
            }
            return .described(([root + " " + gloss.quotedAsMeaning] + facts.map(\.english)).joined(separator: " · "))
        }
    }

    /// A graded answer as a report writes it: the grader's verdicts, and each option
    /// named as Results' miss sentences name it.
    ///
    ///     choice   picked [ism fāʿil], right [ism mafʿūl], wrong
    ///     typed    يَنْصُ beside يَنْصُرُ, wrong
    ///     parse    every row the card asked, each with its own verdict
    ///
    /// Used by: reportedQuestion.
    static func reportedAnswer(_ answer: Answer, doerRowName: DoerRowName) -> ReportedAnswer {
        switch (answer.question.response, answer.given) {
        case (.choice(_, let options), .choice(let picked)):
            return .choice(isCorrect: answer.isCorrect,
                           picked: names(of: options.filter { picked.contains($0.key) }),
                           right: names(of: options.filter(\.isCorrect)))
        case (.typed(let acceptedWord), .typed(let text, _)):
            return .typed(isCorrect: answer.isCorrect, text: text, accepted: acceptedWord)
        case (.parse(let rows), .parse(let judgements)):
            return .parse(isCorrect: answer.isCorrect, rows: judgements.map { judgement in
                guard let row = rows.first(where: { $0.axis == judgement.axis }) else {
                    preconditionFailure("the \(judgement.axis) row was judged, and the card doesn't ask it")
                }
                return ReportedParseRow(name: judgement.axis.label(doerRowName: doerRowName),
                                        isCorrect: judgement.isCorrect,
                                        picked: names(of: row.options.filter { judgement.picked.contains($0.key) }),
                                        right: names(of: row.options.filter(\.isCorrect)))
            })
        case (.choice, _), (.typed, _), (.parse, _):
            preconditionFailure("a \(answer.question.category) answer was given in another mode than its question's")
        }
    }

    /// Each option as plain text, named as a miss sentence names it: `past (māḍī)`, `لَمْ يَنْصُرْ`.
    ///
    /// Used by: reportedAnswer(_:doerRowName:).
    private static func names(of options: [AnswerOption]) -> [String] {
        options.map { option in
            switch WhatWasSaid.phrase(naming: option.key, behind: option.governingParticle) {
            case .plain(let text), .term(let text), .word(let text): text
            }
        }
    }
}
