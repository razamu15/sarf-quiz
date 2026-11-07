// What makes two questions the same for the stream: the same kind about the same cell.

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

@Suite("Recent questions")
struct RecentQuestionTests {
    /// A recent question keeps its question's kind and word, by name.
    @Test func itKeepsTheKindAndTheWord() throws {
        let card = try QuestionSamples.parseCard()
        let recent = RecentQuestion(card)
        #expect(recent.category == .parse)
        #expect(recent.wordSpec == card.wordSpec)
    }

    /// The same kind about the same cell is the same question, however its options were shuffled.
    @Test func theSameKindAboutTheSameCellIsTheSameQuestion() throws {
        let card = try QuestionSamples.parseCard()
        let shuffled = Question(category: card.category, wordSpec: card.wordSpec, prompt: card.prompt,
                                response: .parse(rows: []), feedback: card.feedback)
        #expect(RecentQuestion(card) == RecentQuestion(shuffled))
    }

    /// Which derivative نَاصِر is, and which form it is from, are two questions on one noun.
    @Test func anotherKindOnTheSameNounIsAnotherQuestion() throws {
        let kind = try QuestionSamples.derivedKind()
        #expect(RecentQuestion(kind) != RecentQuestion(whichForm(of: kind)))
    }

    /// تَنْصُرُ drawn as she and as you (m) are two cells, so two questions, though the card reads the same.
    @Test func aWordSpeltAlikeInAnotherCellIsAnotherQuestion() throws {
        let she = try QuestionSamples.parseCard()
        let nasara = try #require(try LexiconService.load().root(forKey: "نصر"), "نصر is not in the lexicon")
        let you = Question(
            category: .parse,
            wordSpec: WordSpec(root: nasara, form: .i, position: .chartCell(shape: .mudariMalumRaf, slot: .p2ms)),
            prompt: she.prompt, response: she.response, feedback: she.feedback)
        #expect(RecentQuestion(she) != RecentQuestion(you))
    }

    /// A recent question can go wherever its stream goes.
    @Test func aRecentQuestionIsSendable() {
        let _: any Sendable.Type = RecentQuestion.self
    }
}
