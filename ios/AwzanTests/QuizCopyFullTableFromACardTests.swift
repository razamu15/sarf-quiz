// The words of the full table opened from an Explain card: the line that says the answer, and the cells' captions.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@Suite("The full table from an Explain card: its words") @MainActor
struct QuizCopyFullTableFromACardTests {
    /// تَصْخَبَانِ, هُمَا (f) and هُوَ picked: a pronoun said of both genders carries them,
    /// and the two أَنْتُمَا are one name.
    @Test func severalRightPronounsAndAWrongPick() {
        let line = QuizCopy.tableAnswerLine(
            right: [.pronounSlot(.p3fd), .pronounSlot(.p2md), .pronounSlot(.p2fd)],
            pickedRight: [.pronounSlot(.p3fd)], pickedWrong: [.pronounSlot(.p3ms)])
        #expect(line == "It is هُمَا (f) or أَنْتُمَا (m, f). You picked هُمَا (f) ✓ and هُوَ ✕.")
    }

    /// One right pronoun and one wrong one: no list words at all.
    @Test func oneRightAndOneWrong() {
        let line = QuizCopy.tableAnswerLine(right: [.pronounSlot(.p3fs)], pickedRight: [],
                                            pickedWrong: [.pronounSlot(.p3ms)])
        #expect(line == "It is هِيَ. You picked هُوَ ✕.")
    }

    /// Three right answers join with commas and or.
    @Test func threeNamesJoinWithCommasAndOr() {
        let line = QuizCopy.tableAnswerLine(
            right: [.pronounSlot(.p3fs), .pronounSlot(.p2ms), .pronounSlot(.p2fs)],
            pickedRight: [.pronounSlot(.p2ms)], pickedWrong: [])
        #expect(line == "It is هِيَ, أَنْتَ or أَنْتِ. You picked أَنْتَ ✓.")
    }

    /// A Gender, Person or Number row names its chips in English.
    @Test func anotherRowAboutThePronounNamesItsChipsInEnglish() {
        let line = QuizCopy.tableAnswerLine(right: [.grammaticalGender(.feminine)], pickedRight: [],
                                            pickedWrong: [.grammaticalGender(.masculine)])
        #expect(line == "It is feminine. You picked masculine ✕.")
    }

    @Test func theCellsCaptions() {
        #expect(QuizCopy.tableYouPicked == "you picked")
        #expect(QuizCopy.tableAlsoRight == "also right")
        #expect(QuizCopy.tableRight == "right")
    }
}
