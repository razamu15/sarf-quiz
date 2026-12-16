// The Explain card's own words: its button and heads, the line for each reason a pick makes no word, and the line for each count of right chips found.

import SarfCore
import Testing
@testable import Awzan
@testable import SarfQuiz

struct QuizCopyWhyCardTests {
    /// The Explain button on a missed row, and its card's heads and button.
    @Test func theButtonAndTheHeads() {
        #expect(QuizCopy.why == "Explain")
        #expect(QuizCopy.whyYouPicked == "You picked")
        #expect(QuizCopy.whyItWouldBe == "It would be")
        #expect(QuizCopy.whyItIs == "It is")
        #expect(QuizCopy.gotIt == "Got it")
        #expect(QuizCopy.seeTheFullTable == "See the full table")
        #expect(QuizCopy.backToTheMistake == "Back to the mistake")
    }

    /// Only a made-up word is headed It would be.
    @Test func thePickedHeadFollowsTheWord() throws {
        let pair = try #require(PickedWordPair(pickedWord: "يُدَالَى", cardWord: "يُدَلَّى"))
        func head(_ pickedWord: PickedWord) -> String {
            QuizCopy.whyPickedHead(WrongPickWords(pickedWord: pickedWord, cardWord: "يُدَلَّى", cardWordAfter: nil))
        }
        #expect(head(.asIfInUnlistedForm(pair, .iii)) == "It would be")
        #expect(head(.word(pair, after: nil)) == "You picked")
        #expect(head(.noWord(.formNotListed(.i))) == "You picked")
        #expect(QuizCopy.whyPickedHead(nil) == "You picked")
    }

    /// The right column's head by how many chips it holds.
    @Test func theRightHeadCountsItsChips() {
        #expect(QuizCopy.whyRightHead(rightCount: 1) == "It is")
        #expect(QuizCopy.whyRightHead(rightCount: 2) == "Right answers")
        #expect(QuizCopy.whyRightHead(rightCount: 3) == "Right answers")
    }

    /// The line under the title, for every count of right chips found that a row can have.
    @Test(arguments: [
        (1, 2, "Both are right. You found one of the two."),
        (1, 3, "All three are right. You found one."),
        (2, 3, "All three are right. You found two."),
    ])
    func theLineForTheCountFound(_ found: Int, _ right: Int, _ line: String) {
        let chips = (0..<right).map { index in
            RightChipReading(key: .irabState(IrabState.allCases[index]), isPicked: index < found, place: .noCell)
        }
        #expect(QuizCopy.whyPartlyFound(PartlyFoundRow(cardWord: "تُسَامِي", rightChips: chips)) == line)
    }

    @Test func eachAnswerSaysWhetherItWasPicked() {
        #expect(QuizCopy.whyYouPickedThis == "you picked this")
        #expect(QuizCopy.whyYouMissedThis == "you missed this")
    }

    /// One line for each reason, in the phrases it breaks between: each Arabic word stays
    /// with the English before it.
    @Test(arguments: [
        (NoPickedWordReason.formNotListed(.i), ["not a form we list for this verb"]),
        (.unlistedFormSpeltTheSame(.iv), ["Form IV would look the same, but it’s not a form we list for this verb"]),
        (.noCommandForPronoun(.p3fp), ["there is no command", "for هُنَّ"]),
        (.commandHasNoMajhul, ["a command has no majhūl"]),
        (.noMajhulInForm(.v), ["it takes no object in Form V, so it has no majhūl"]),
        (.pastHasNoIrab, ["a past has no iʿrāb"]),
        (.commandHasNoIrab, ["a command has no iʿrāb"]),
        (.sameWordInEveryMood(.p2fp), ["for أَنْتُنَّ the word is", "the same in all three"]),
        (.presentIsMurab, ["a present is mabnī", "only for هُنَّ and أَنْتُنَّ"]),
        (.severalPronouns([.p3ms, .p3fs]), ["that could be", "هُوَ or هِيَ"]),
        (.noFirstPersonDual, ["there is no 1st person dual"]),
        (.noCommandForPerson(.third), ["a command is only for “you”"]),
        (.speltTheSame, ["it looks the same as the word on the card"]),
        (.notWrittenByTheEngine, ["we can’t write this word yet"]),
    ])
    func theLineForAReason(_ reason: NoPickedWordReason, _ phrases: [String]) {
        #expect(QuizCopy.whyNoWord(reason).phrases == phrases)
    }
}
