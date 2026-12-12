// The Why? card's own words: its button and heads, and the line for each reason a pick makes no word.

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

    /// One line for each reason.
    @Test(arguments: [
        (NoPickedWordReason.formNotListed(.i), "not a form we list for this verb"),
        (.unlistedFormSpeltTheSame(.iv), "Form IV would look the same, but it’s not a form we list for this verb"),
        (.noCommandForPronoun(.p3fp), "there is no command for هُنَّ"),
        (.commandHasNoMajhul, "a command has no majhūl"),
        (.noMajhulInForm(.v), "it takes no object in Form V, so it has no majhūl"),
        (.pastHasNoIrab, "a past has no iʿrāb"),
        (.commandHasNoIrab, "a command has no iʿrāb"),
        (.sameWordInEveryMood(.p2fp), "for أَنْتُنَّ the word is the same in all three"),
        (.presentIsMurab, "a present is mabnī only for هُنَّ and أَنْتُنَّ"),
        (.severalPronouns([.p3ms, .p3fs]), "that could be هُوَ or هِيَ"),
        (.noFirstPersonDual, "there is no 1st person dual"),
        (.noCommandForPerson(.third), "a command is only for “you”"),
        (.speltTheSame, "it looks the same as the word on the card"),
        (.notWrittenByTheEngine, "we can’t write this word yet"),
    ])
    func theLineForAReason(_ reason: NoPickedWordReason, _ line: String) {
        #expect(QuizCopy.whyNoWord(reason) == line)
    }
}
