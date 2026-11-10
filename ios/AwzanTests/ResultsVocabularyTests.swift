// Results' vocabulary, from answers built by hand: one entry per root and slot, the later word in the earlier's place, derived nouns sharing one, and no entry without a reading.

import SarfCore
@testable import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Results' vocabulary")
struct ResultsVocabularyTests {
    /// The vocabulary of a run made of `answers`, each entry as `word “reading” · …`.
    private func entries(of answers: [Answer], quizType: QuizType) throws -> [String] {
        let model = ResultsModel(finished: try ResultsAnswers.finishedRun(of: answers, quizType: quizType))
        return model.vocabulary.map { entry in
            ([entry.word] + entry.readings.map { "“\($0)”" }).joined(separator: " ")
        }
    }

    /// Right and wrong answers alike give their word, beside every reading.
    @Test func everyAnswerGivesItsWordAndEveryReading() throws {
        let answers = [
            ResultsAnswers.parse(try ResultsAnswers.taNsuruCard()),
            ResultsAnswers.parse(try ResultsAnswers.taNsuruCard(), wrong: [.doer]),
        ]
        #expect(try entries(of: answers, quizType: .identify)
                == ["تَنْصُرُ “she helps / will help” “you (m) help / will help”"])
    }

    /// تَنْصُرُ (she), then يَنْصُرُ (he), then نَصَرَتْ (she): نَصَرَتْ shares تَنْصُرُ's
    /// root and slot, so it takes its place.
    @Test func aLaterWordOfTheSameRootAndSlotTakesTheEarliersPlace() throws {
        let yansuru = try ResultsAnswers.parseCard("يَنْصُرُ", shape: .mudariMalumRaf, slot: .p3ms,
                                                    readings: ["he helps / will help"],
                                                    rightTense: .mudari, rightSlots: [.p3ms])
        let nasarat = try ResultsAnswers.parseCard("نَصَرَتْ", shape: .madiMalum, slot: .p3fs,
                                                    readings: ["she helped"], rightTense: .madi, rightSlots: [.p3fs])
        let answers = [ResultsAnswers.parse(try ResultsAnswers.taNsuruCard()),
                       ResultsAnswers.parse(yansuru), ResultsAnswers.parse(nasarat)]
        #expect(try entries(of: answers, quizType: .identify)
                == ["نَصَرَتْ “she helped”", "يَنْصُرُ “he helps / will help”"])
    }

    /// The form is not part of the key: تَنْصُرُ (Form I, she) and اِنْتَصَرَتْ (Form
    /// VIII, she) are one entry.
    @Test func anotherFormOfTheSameRootAndSlotIsTheSameEntry() throws {
        let intasarat = try ResultsAnswers.parseCard("اِنْتَصَرَتْ", form: .viii, shape: .madiMalum, slot: .p3fs,
                                                      readings: ["she triumphed"], rightTense: .madi,
                                                      rightSlots: [.p3fs])
        let answers = [ResultsAnswers.parse(try ResultsAnswers.taNsuruCard()), ResultsAnswers.parse(intasarat)]
        #expect(try entries(of: answers, quizType: .identify) == ["اِنْتَصَرَتْ “she triumphed”"])
    }

    /// A derived noun has no slot, so a root's derived nouns are one entry: the
    /// last asked.
    @Test func aRootsDerivedNounsAreOneEntry() throws {
        let answers = [
            try ResultsAnswers.choice(try ResultsAnswers.whichNounCard(), right: true),
            try ResultsAnswers.choice(try ResultsAnswers.pickTheDoerNounCard(), right: false),
        ]
        #expect(try entries(of: answers, quizType: .derived) == ["مُسْتَخْرِج “one who extracts”"])
    }

    /// A meaning question's word keeps its particle.
    @Test func aMeaningsWordKeepsItsParticle() throws {
        let answers = [try ResultsAnswers.choice(try ResultsAnswers.meaningCard(), right: true)]
        #expect(try entries(of: answers, quizType: .fromMeaning) == ["لَمْ يَنْصُرْ “he did not help”"])
    }

    /// A word with no reading has no entry, and takes no place: a word of the
    /// same root and slot asked later, with a reading, comes where it was asked.
    @Test func aWordWithNoReadingHasNoEntry() throws {
        let unread = try ResultsAnswers.parseCard("تَنْصُرُ", shape: .mudariMalumRaf, slot: .p3fs, readings: [],
                                                   rightTense: .mudari, rightSlots: [.p3fs, .p2ms])
        let yansuru = try ResultsAnswers.parseCard("يَنْصُرُ", shape: .mudariMalumRaf, slot: .p3ms,
                                                    readings: ["he helps / will help"],
                                                    rightTense: .mudari, rightSlots: [.p3ms])
        let answers = [ResultsAnswers.parse(unread), ResultsAnswers.parse(yansuru),
                       ResultsAnswers.parse(try ResultsAnswers.taNsuruCard())]
        #expect(try entries(of: answers, quizType: .identify)
                == ["يَنْصُرُ “he helps / will help”", "تَنْصُرُ “she helps / will help” “you (m) help / will help”"])
    }
}
