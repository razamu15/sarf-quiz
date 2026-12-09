// Results' vocabulary, from answers built by hand: one entry per root and written word, another form or derived noun its own entry, and no entry without a reading.

import SarfCore
@testable import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Results' vocabulary")
struct ResultsVocabularyTests {
    /// The vocabulary of a run made of `answers`, each entry as `word “reading” · …`.
    private func entries(of answers: [Answer], quizType: QuizType) throws -> [String] {
        let model = ResultsModel(finished: try ResultsAnswers.finishedRun(of: answers, quizType: quizType), doerRowName: .pronoun, readDayStreak: { 0 })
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

    /// Each written word is its own entry: تَنْصُرُ (she), يَنْصُرُ (he) and نَصَرَتْ
    /// (she) are three, though نَصَرَتْ shares تَنْصُرُ's root and slot.
    @Test func eachWrittenWordIsItsOwnEntry() throws {
        let yansuru = try ResultsAnswers.parseCard("يَنْصُرُ", shape: .mudariMalumRaf, slot: .p3ms,
                                                    readings: ["he helps / will help"],
                                                    rightTense: .mudari, rightSlots: [.p3ms])
        let nasarat = try ResultsAnswers.parseCard("نَصَرَتْ", shape: .madiMalum, slot: .p3fs,
                                                    readings: ["she helped"], rightTense: .madi, rightSlots: [.p3fs])
        let answers = [ResultsAnswers.parse(try ResultsAnswers.taNsuruCard()),
                       ResultsAnswers.parse(yansuru), ResultsAnswers.parse(nasarat)]
        #expect(try entries(of: answers, quizType: .identify)
                == ["تَنْصُرُ “she helps / will help” “you (m) help / will help”",
                    "يَنْصُرُ “he helps / will help”", "نَصَرَتْ “she helped”"])
    }

    /// The same word asked again is one entry, in the place it was first asked,
    /// with the later question's readings: تَنْصُرُ as she, then يَنْصُرُ, then
    /// تَنْصُرُ as you (m).
    @Test func theSameWordAskedAgainIsOneEntry() throws {
        let tansuruShe = try ResultsAnswers.parseCard("تَنْصُرُ", shape: .mudariMalumRaf, slot: .p3fs,
                                                       readings: ["she helps / will help"],
                                                       rightTense: .mudari, rightSlots: [.p3fs])
        let yansuru = try ResultsAnswers.parseCard("يَنْصُرُ", shape: .mudariMalumRaf, slot: .p3ms,
                                                    readings: ["he helps / will help"],
                                                    rightTense: .mudari, rightSlots: [.p3ms])
        let tansuruYou = try ResultsAnswers.parseCard("تَنْصُرُ", shape: .mudariMalumRaf, slot: .p2ms,
                                                       readings: ["you (m) help / will help"],
                                                       rightTense: .mudari, rightSlots: [.p2ms])
        let answers = [ResultsAnswers.parse(tansuruShe), ResultsAnswers.parse(yansuru), ResultsAnswers.parse(tansuruYou)]
        #expect(try entries(of: answers, quizType: .identify)
                == ["تَنْصُرُ “you (m) help / will help”", "يَنْصُرُ “he helps / will help”"])
    }

    /// Another form of the same root and slot is another entry: تَنْصُرُونَ (Form
    /// I) and تَسْتَنْصِرُونَ (Form X), both you (m pl).
    @Test func anotherFormIsAnotherEntry() throws {
        let tansuruna = try ResultsAnswers.parseCard("تَنْصُرُونَ", shape: .mudariMalumRaf, slot: .p2mp,
                                                      readings: ["you (m, 3+) help / will help"],
                                                      rightTense: .mudari, rightSlots: [.p2mp])
        let tastansiruna = try ResultsAnswers.parseCard("تَسْتَنْصِرُونَ", form: .x, shape: .mudariMalumRaf,
                                                         slot: .p2mp, readings: ["you (m, 3+) seek help"],
                                                         rightTense: .mudari, rightSlots: [.p2mp])
        let answers = [ResultsAnswers.parse(tansuruna), ResultsAnswers.parse(tastansiruna)]
        #expect(try entries(of: answers, quizType: .identify)
                == ["تَنْصُرُونَ “you (m, 3+) help / will help”", "تَسْتَنْصِرُونَ “you (m, 3+) seek help”"])
    }

    /// A root's derived nouns are an entry each: مُسْتَخْرَج on its card, then
    /// مُسْتَخْرِج picked from three.
    @Test func aRootsDerivedNounsAreAnEntryEach() throws {
        let answers = [
            try ResultsAnswers.choice(try ResultsAnswers.whichNounCard(), right: true),
            try ResultsAnswers.choice(try ResultsAnswers.pickTheDoerNounCard(), right: false),
        ]
        #expect(try entries(of: answers, quizType: .derived)
                == ["مُسْتَخْرَج “extracted”", "مُسْتَخْرِج “one who extracts”"])
    }

    /// A meaning question's word keeps its particle.
    @Test func aMeaningsWordKeepsItsParticle() throws {
        let answers = [try ResultsAnswers.choice(try ResultsAnswers.meaningCard(), right: true)]
        #expect(try entries(of: answers, quizType: .fromMeaning) == ["لَمْ يَنْصُرْ “he did not help”"])
    }

    /// A word with no reading has no entry, and takes no place: the same word
    /// asked later, with a reading, comes where it was asked.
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
