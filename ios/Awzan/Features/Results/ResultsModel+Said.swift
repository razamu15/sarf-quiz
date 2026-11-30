// How a miss card says what was given beside what was right: one sentence for a choice, one per row for a parse card, and its tip's line.

import SarfQuiz

extension ResultsModel.Miss {
    /// The sentences saying what was given beside what was right, each answer
    /// named as a phrase of its own: one for a choice question, one per row
    /// missed on a parse card. None for a typed answer: its card shows the word
    /// as written.
    ///
    ///     choice   You said ism fāʿil — it is ism mafʿūl.
    ///     parse    Who the doer can be — you said she; it is she and you (m).
    ///     typed    (none)
    ///
    /// Used by: ResultsMissCard.
    var saidSentences: [[ResultsModel.SaidPhrase]] {
        switch whatWasSaid {
        case .choice(let picked, let right):
            return [[.plain("You said ")] + Self.phrases(naming: picked) + [.plain(" — it is ")]
                    + Self.phrases(naming: right) + [.plain(".")]]
        case .parse(let rowsMissed):
            return rowsMissed.map { row in
                [.plain("\(row.axis.label) — you said ")] + Self.phrases(naming: row.picked) + [.plain("; it is ")]
                    + Self.phrases(naming: row.right) + [.plain(".")]
            }
        case .typed:
            return []
        }
    }

    /// The tip's line, as the answer sheet printed it. Nil when no tip fits.
    ///
    ///     taa-serves-hiya-and-anta   The تـ prefix serves both هِيَ and أَنْتَ — …
    ///
    /// Used by: ResultsMissCard, under the sentences.
    var tipLine: String? { tip.map(QuizCopy.tipLine) }

    /// The options, each named, joined as a sentence lists them.
    ///
    ///     [she]                    she
    ///     [she, you (m)]           she and you (m)
    ///     [he, she, you (m)]       he, she and you (m)
    ///
    /// Used by: saidSentences.
    private static func phrases(naming options: [AnswerOption]) -> [ResultsModel.SaidPhrase] {
        var phrases: [ResultsModel.SaidPhrase] = []
        for (index, option) in options.enumerated() {
            if index > 0 {
                phrases.append(.plain(index == options.count - 1 ? " and " : ", "))
            }
            phrases.append(phrase(naming: option))
        }
        return phrases
    }

    // CHOICE: a sentence names an option in English alone, as the spec's "command
    // (amr)" does, where a chip shows its English and Arabic halves. A tense and a
    // noun type add their name to the English, as the quiz's ask does.
    /// One option, as a miss sentence names it.
    ///
    ///     tense(.madi)                past (māḍī)
    ///     derivedNounType(.ismFail)   doer noun (ism fāʿil)
    ///     form(.ii)                   Form II
    ///     pronounSlot(.p2ms)          you (m)
    ///     grammaticalPerson(.third)   3rd
    ///     word, behind لَمْ             لَمْ يَنْصُرْ
    ///
    /// Used by: phrases(naming:).
    private static func phrase(naming option: AnswerOption) -> ResultsModel.SaidPhrase {
        switch option.key {
        case .word(let word):            return .word(ResultsModel.writtenWord(word, behind: option.governingParticle))
        case .derivedNounType(let type): return .term("\(type.translation) (\(type.term.english))")
        case .form(let form):            return .term(form.name)
        case .tense(let tense):          return .term("\(tense.translation) (\(tense.term.english))")
        case .irabState(let state):      return .term(state.term.english)
        case .voice(let voice):          return .term(voice.term.english)
        case .pronounSlot(let slot):     return .term(slot.term.english)
        case .grammaticalGender(let gender): return .term(gender.term.english)
        case .grammaticalPerson(let person): return .term(person.term.english)
        case .grammaticalNumber(let number): return .term(number.term.english)
        }
    }
}
