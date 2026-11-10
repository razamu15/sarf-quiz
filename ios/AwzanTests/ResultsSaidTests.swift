// A miss card's sentences, from answers built by hand: what was given beside what was right, each answer a phrase of its own, and the tip's line.

import SarfCore
@testable import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("A miss card's sentences")
struct ResultsSaidTests {
    /// The one miss of a run made of `answer`.
    private func miss(of answer: Answer, quizType: QuizType) throws -> ResultsModel.Miss {
        let model = ResultsModel(finished: try ResultsAnswers.finishedRun(of: [answer], quizType: quizType),
                                 readDayStreak: { 0 })
        return try #require(model.misses.first)
    }

    /// Each sentence written out, a term in asterisks and an Arabic word in brackets.
    private func written(_ sentences: [[ResultsModel.SaidPhrase]]) -> [String] {
        sentences.map { phrases in
            phrases.map { phrase in
                switch phrase {
                case .plain(let text): return text
                case .term(let text):  return "*\(text)*"
                case .word(let text):  return "[\(text)]"
                }
            }.joined()
        }
    }

    /// A choice miss is one sentence: what was picked, then what is right.
    @Test func aChoiceMissSaysWhatWasPickedThenWhatIsRight() throws {
        let answer = ResultsAnswers.choice(try ResultsAnswers.whichNounCard(), picked: .derivedNounType(.masdar))
        #expect(written(try miss(of: answer, quizType: .derived).saidSentences)
                == ["You said *verbal noun (maṣdar)* — it is *receiver noun (ism mafʿūl)*."])
        let form = ResultsAnswers.choice(try ResultsAnswers.whichFormCard(), picked: .form(.iv))
        #expect(written(try miss(of: form, quizType: .derived).saidSentences)
                == ["You said *Form IV* — it is *Form X*."])
    }

    /// A word option is an Arabic word, behind its particle.
    @Test func aWordOptionIsNamedAsItsWord() throws {
        let answer = ResultsAnswers.choice(try ResultsAnswers.meaningCard(), picked: .word("يَنْصُرَ"))
        #expect(written(try miss(of: answer, quizType: .fromMeaning).saidSentences)
                == ["You said [لَنْ يَنْصُرَ] — it is [لَمْ يَنْصُرْ]."])
    }

    /// A parse miss says each row missed, in card order, and no row answered
    /// right; several right chips are joined with "and".
    @Test func aParseMissSaysEachRowMissed() throws {
        let doerOnly = ResultsAnswers.parse(try ResultsAnswers.taNsuruCard(), wrong: [.doer])
        #expect(written(try miss(of: doerOnly, quizType: .identify).saidSentences)
                == ["Who the doer can be — you said *she*; it is *she* and *you (m)*."])
        let both = ResultsAnswers.parse(try ResultsAnswers.taNsuruCard(), wrong: [.tense, .doer])
        #expect(written(try miss(of: both, quizType: .identify).saidSentences)
                == ["Tense — you said *past (māḍī)*; it is *present (muḍāriʿ)*.",
                    "Who the doer can be — you said *she*; it is *she* and *you (m)*."])
    }

    /// A typed miss has no sentence: its card shows the word as written.
    @Test func aTypedMissHasNoSentence() throws {
        #expect(try miss(of: try ResultsAnswers.written(right: false), quizType: .produce).saidSentences.isEmpty)
    }

    /// The tip's line is the sheet's: its rule, then its Arabic example.
    @Test func theTipLineIsTheSheets() throws {
        let answer = ResultsAnswers.parse(try ResultsAnswers.taNsuruCard(), wrong: [.doer])
        let shownTip = try #require(Tip.shown(for: answer).first, "a doer miss on تَنْصُرُ has a tip")
        #expect(try miss(of: answer, quizType: .identify).tipLine == QuizCopy.tipLine(shownTip))
    }
}
