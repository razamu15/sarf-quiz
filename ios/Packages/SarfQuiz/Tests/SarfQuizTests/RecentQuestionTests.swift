// What makes two questions the same for the stream: the same kind showing the same word.

import SarfCore
import Testing
@testable import SarfQuiz

/// The derived-kind sample asked as which form its noun comes from.
///
/// Used by: anotherKindOnTheSameNounIsAnotherQuestion.
private func whichForm(of kind: Question) -> Question {
    Question(category: .derivedForm, wordSpec: kind.wordSpec, prompt: kind.prompt,
             response: .choice(selectionRule: .one, options: [
                 AnswerOption(key: .form(.i), wordSpec: nil, isCorrect: true, governingParticle: nil),
                 AnswerOption(key: .form(.iii), wordSpec: nil, isCorrect: false, governingParticle: nil),
             ]),
             feedback: kind.feedback)
}

/// The same question about another cell of نصر I: the present active marfūʿ, you (m).
///
/// Used by: the tests below that move a question to a cell spelt like its own.
private func asYou(_ question: Question) throws -> Question {
    let nasara = try #require(try LexiconService.load().root(forKey: "نصر"), "نصر is not in the lexicon")
    return Question(
        category: question.category,
        wordSpec: WordSpec(root: nasara, form: .i, position: .chartCell(shape: .mudariMalumRaf, slot: .p2ms)),
        prompt: question.prompt, response: question.response, feedback: question.feedback)
}

@Suite("Recent questions")
struct RecentQuestionTests {
    /// A recent question keeps its question's kind and the word its card is about, by name.
    @Test func itKeepsTheKindAndTheWord() throws {
        let recent = RecentQuestion(try QuestionSamples.parseCard())
        #expect(recent.category == .parse)
        #expect(recent.cardWord == .shown("تَنْصُرُ"))
    }

    /// The two cards that show a word are about its spelling; the other three are about their cell.
    @Test func eachPromptKindIsKeyedOnWhatItShows() throws {
        let derivedPick = try QuestionSamples.derivedPick()
        let produce = try QuestionSamples.produce()
        let fromMeaning = try QuestionSamples.fromMeaning()
        #expect(RecentQuestion(try QuestionSamples.parseCard()).cardWord == .shown("تَنْصُرُ"))
        #expect(RecentQuestion(try QuestionSamples.derivedKind()).cardWord == .shown("نَاصِر"))
        #expect(RecentQuestion(produce).cardWord == .described(produce.wordSpec))
        #expect(RecentQuestion(fromMeaning).cardWord == .described(fromMeaning.wordSpec))
        #expect(RecentQuestion(derivedPick).cardWord == .described(derivedPick.wordSpec))
    }

    /// The same kind showing the same word is the same question, however its options were shuffled.
    @Test func theSameKindShowingTheSameWordIsTheSameQuestion() throws {
        let card = try QuestionSamples.parseCard()
        let shuffled = Question(category: card.category, wordSpec: card.wordSpec, prompt: card.prompt,
                                response: .parse(rows: []), feedback: card.feedback)
        #expect(RecentQuestion(card) == RecentQuestion(shuffled))
    }

    /// تَنْصُرُ drawn as she and as you (m) is one card read twice, so one question: a drill never shows it again.
    @Test func aWordShownFromAnotherCellIsTheSameQuestion() throws {
        let she = try QuestionSamples.parseCard()
        #expect(RecentQuestion(she) == RecentQuestion(try asYou(she)))
    }

    /// Write the word asks for its cell, so writing تَنْصُرُ as she and as you (m) are two questions.
    @Test func aWordDescribedFromAnotherCellIsAnotherQuestion() throws {
        let she = try QuestionSamples.parseCard()
        let writeShe = Question(category: .produce, wordSpec: she.wordSpec, prompt: .spec(gloss: "to help"),
                                response: .typed(acceptedWord: "تَنْصُرُ"), feedback: she.feedback)
        #expect(RecentQuestion(writeShe) != RecentQuestion(try asYou(writeShe)))
    }

    /// Which derivative نَاصِر is, and which form it is from, are two questions on one noun.
    @Test func anotherKindOnTheSameNounIsAnotherQuestion() throws {
        let kind = try QuestionSamples.derivedKind()
        #expect(RecentQuestion(kind) != RecentQuestion(whichForm(of: kind)))
    }

    /// Two cards showing different words are two questions, though both are of one root.
    @Test func anotherWordShownIsAnotherQuestion() throws {
        let card = try QuestionSamples.parseCard()
        let other = Question(category: card.category, wordSpec: card.wordSpec,
                             prompt: .word(text: "يَنْصُرُ", gloss: "to help"),
                             response: card.response, feedback: card.feedback)
        #expect(RecentQuestion(card) != RecentQuestion(other))
    }
}
