// Reading what a wrong answer gave out of the answer itself, and saying it: one sentence for a choice, one per row missed on a parse card.

import SarfCore
import SarfQuiz

extension WhatWasSaid {
    /// What a wrong answer gave beside what was right, as options. A parse card
    /// keeps only its rows answered wrong. Stops on a right answer's typed word,
    /// which differs nowhere.
    ///
    ///     the parse card for تَنْصُرُ, the doer row wrong   →   parse: doer, picked [she], right [she, you (m)]
    ///
    /// Used by: ResultsModel.Miss, for each wrong answer; the History session's
    /// question rows, for each miss.
    init(missed answer: Answer) {
        switch (answer.question.response, answer.given) {
        case (.choice(_, let options), .choice(let picked)):
            self = .choice(picked: options.filter { picked.contains($0.key) }, right: options.filter(\.isCorrect))
        case (.typed(let acceptedWord), .typed(let text, _)):
            // The two words differ nowhere only when they are the same, which is no miss.
            guard let difference = SpellingDifference.between(text, acceptedWord) else {
                preconditionFailure("a typed miss differs from the accepted word at some letter")
            }
            self = .typed(text: text, differingClusters: difference.clustersKnownToDiffer)
        case (.parse(let rows), .parse(let judgements)):
            self = .parse(rowsMissed: judgements.filter { !$0.isCorrect }.map { judgement in
                guard let row = rows.first(where: { $0.axis == judgement.axis }) else {
                    preconditionFailure("the \(judgement.axis) row was judged, and the card doesn't ask it")
                }
                return MissedRow(axis: judgement.axis, picked: row.options.filter { judgement.picked.contains($0.key) },
                                 right: row.options.filter(\.isCorrect))
            })
        case (.choice, _), (.typed, _), (.parse, _):
            preconditionFailure("a \(answer.question.category) answer was given in another mode than its question's")
        }
    }

    /// The sentences saying what was given beside what was right, each answer
    /// named as a phrase of its own: one for a choice question, one per row
    /// missed on a parse card. None for a typed answer: its card shows the word
    /// as written.
    ///
    ///     choice   You said ism fāʿil — it is ism mafʿūl.
    ///     parse    Pronoun — you said she; it is she and you (m).
    ///     typed    (none)
    ///
    /// Used by: ResultsModel.Miss.saidSentences (the miss cards); the History
    /// session's question rows.
    func sentences(doerRowName: DoerRowName) -> [[SaidPhrase]] {
        switch self {
        case .choice(let picked, let right):
            return [[.plain("You said ")] + Self.phrases(naming: picked) + [.plain(" — it is ")]
                    + Self.phrases(naming: right) + [.plain(".")]]
        case .parse(let rowsMissed):
            return rowsMissed.map { row in
                [.plain("\(row.axis.label(doerRowName: doerRowName)) — you said ")]
                    + Self.phrases(naming: row.picked) + [.plain("; it is ")]
                    + Self.phrases(naming: row.right) + [.plain(".")]
            }
        case .typed:
            return []
        }
    }

    /// The options, each named, joined as a sentence lists them.
    ///
    ///     [she]                    she
    ///     [she, you (m)]           she and you (m)
    ///     [he, she, you (m)]       he, she and you (m)
    ///
    /// Used by: sentences.
    private static func phrases(naming options: [AnswerOption]) -> [SaidPhrase] {
        var phrases: [SaidPhrase] = []
        for (index, option) in options.enumerated() {
            if index > 0 {
                phrases.append(.plain(index == options.count - 1 ? " and " : ", "))
            }
            phrases.append(phrase(naming: option.key, behind: option.governingParticle))
        }
        return phrases
    }

    // CHOICE: a sentence names an option in English alone, as the spec's "command
    // (amr)" does, where a chip shows its English and Arabic halves. A tense and a
    // noun type add their name to the English, as the quiz's ask does.
    /// One answer, as a miss sentence names it: its key, and for a word the
    /// particle it was shown behind. A saved mistake keeps only the key, so it
    /// has no particle.
    ///
    ///     tense(.madi)                past (māḍī)
    ///     derivedNounType(.ismFail)   doer noun (ism fāʿil)
    ///     form(.ii)                   Form II
    ///     pronounSlot(.p2ms)          you (m)
    ///     irabState(.mabni)           mabnī — no iʿrāb
    ///     grammaticalPerson(.third)   3rd
    ///     word, behind لَمْ             لَمْ يَنْصُرْ
    ///     word, no particle           يَنْصُرْ
    ///
    /// Used by: phrases(naming:); the Stats mistakes' sentences.
    static func phrase(naming key: OptionKey, behind particle: String?) -> SaidPhrase {
        switch key {
        case .word(let word):            return .word(AnswerOption.written(word, behind: particle))
        case .derivedNounType(let type): return .term("\(type.translation) (\(type.term.english))")
        case .form(let form):            return .term(form.name)
        case .tense(let tense):          return .term("\(tense.translation) (\(tense.term.english))")
        case .irabState(let state):      return .term(state.term.englishWithNote)
        case .voice(let voice):          return .term(voice.term.english)
        case .pronounSlot(let slot):     return .term(slot.term.english)
        case .grammaticalGender(let gender): return .term(gender.term.english)
        case .grammaticalPerson(let person): return .term(person.term.english)
        case .grammaticalNumber(let number): return .term(number.term.english)
        }
    }
}
