// Which letters of two words differ: every letter, with its ḥarakāt, outside the longest run the two share in order.

import Testing
@testable import SarfQuiz

@Suite("Picked word pair")
struct PickedWordPairTests {
    /// The two vowels that make the voice, both words marked at the same letters.
    @Test func theVoiceMarksTheTwoVowels() throws {
        let pair = try #require(PickedWordPair(pickedWord: "يَكْتُبُ", cardWord: "يُكْتَبُ"))
        #expect(pair.pickedWordDiffering == [0, 2])
        #expect(pair.cardWordDiffering == [0, 2])
    }

    /// Every differing letter is marked, not only the first: يَكْتُبَ against يَكْتُبُ is the last alone.
    @Test func oneEndingMarksTheLastLetter() throws {
        let pair = try #require(PickedWordPair(pickedWord: "يَكْتُبَ", cardWord: "يَكْتُبُ"))
        #expect(pair.pickedWordDiffering == [3])
        #expect(pair.cardWordDiffering == [3])
    }

    /// Letters added at the end are marked in the longer word alone.
    @Test func lettersAddedAtTheEndAreMarkedInTheLongerWord() throws {
        let pair = try #require(PickedWordPair(pickedWord: "يَكْتُبُ", cardWord: "يَكْتُبُونَ"))
        #expect(pair.pickedWordDiffering == [])
        #expect(pair.cardWordDiffering == [4, 5])
    }

    /// A letter added in front does not mark the letters after it.
    @Test func aLetterAddedInFrontKeepsTheRestUnmarked() throws {
        let pair = try #require(PickedWordPair(pickedWord: "كَتَبَ", cardWord: "أَكْتَبَ"))
        #expect(pair.pickedWordDiffering == [0])
        #expect(pair.cardWordDiffering == [0, 1])
    }

    /// Two words with no letter in common are marked whole.
    @Test func wordsWithNothingInCommonAreMarkedWhole() throws {
        let pair = try #require(PickedWordPair(pickedWord: "كَتَبَ", cardWord: "يَكْتُبُ"))
        #expect(pair.pickedWordDiffering == [0, 1, 2])
        #expect(pair.cardWordDiffering == [0, 1, 2, 3])
    }

    @Test func theSameSpellingIsNoPair() {
        #expect(PickedWordPair(pickedWord: "يَكْتُبْنَ", cardWord: "يَكْتُبْنَ") == nil)
    }
}
