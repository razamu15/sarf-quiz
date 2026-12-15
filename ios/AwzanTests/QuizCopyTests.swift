// The Quiz screen's own words: the bar's count, the rows-missed line, the diff's note, a tip's line, and the button and alert words.

import SarfCore
import Testing
@testable import Awzan
@testable import SarfQuiz
@testable import SarfTips

struct QuizCopyTests {
    // MARK: The bar

    /// The count reads from 1: the first of five is 1 of 5, the last 5 of 5.
    @Test func theCountReadsFromOne() {
        #expect(QuizCopy.count(now: 0, total: 5) == "1 of 5")
        #expect(QuizCopy.count(now: 2, total: 10) == "3 of 10")
        #expect(QuizCopy.count(now: 4, total: 5) == "5 of 5")
    }

    @Test func aDroppedRowsReason() {
        #expect(QuizCopy.droppedRowReason == "no word fits every row")
    }

    // MARK: The wrong rows

    /// The short sheet counts the wrong rows, one in the singular.
    @Test func theMistakeCount() {
        #expect(QuizCopy.mistakeCount(1) == "1 mistake")
        #expect(QuizCopy.mistakeCount(2) == "2 mistakes")
        #expect(QuizCopy.mistakeCount(7) == "7 mistakes")
    }

    // MARK: The diff

    /// The note counts letters from 1, where divergeAt counts from 0.
    @Test func theDiffNoteCountsFromOne() {
        #expect(QuizCopy.divergesAt(0) == "It diverges at letter 1.")
        #expect(QuizCopy.divergesAt(3) == "It diverges at letter 4.")
        #expect(QuizCopy.lettersDiffer(3) == "3 letters differ.")
    }

    // MARK: The sheet's text

    /// A tip's line is its rule, then its example's words, the first first.
    @Test func aTipsLine() {
        #expect(QuizCopy.tipLine(.named("voice-prefix-damma")) == TipLine(
            rule: "A ḍamma on the prefix means majhūl. A fatḥa means maʿrūf.",
            arabicExample: ["يُفْعَلُ", "يَفْعُلُ"]))
    }

    /// A particle and its verb are one entry of the example, so they are drawn together.
    @Test func aParticleStaysWithItsVerb() {
        #expect(QuizCopy.tipLine(.named("doer-mudari-huma")).arabicExample == ["يَفْعُلَانِ", "لَنْ يَفْعُلَا"])
        #expect(QuizCopy.tipLine(.named("irab-doubled-jazm")).arabicExample == ["لَنْ يُحِبَّ", "لَمْ يُحِبَّ"])
    }

    /// An example of one word is a list of one.
    @Test func anExampleOfOneWord() {
        #expect(QuizCopy.tipLine(.named("doer-same-hiya-anta")).arabicExample == ["تَفْعُلُ"])
    }

    /// A tip with no example has none on its line.
    @Test func aTipWithNoExample() {
        // No tip in the tables lacks an example today, so this one is made here.
        let withoutExample = Tip(id: "no-example", english: "The rule alone.", arabicExample: nil)
        #expect(QuizCopy.tipLine(withoutExample) == TipLine(rule: "The rule alone.", arabicExample: nil))
    }

    // MARK: The words on the buttons

    /// Each word as the design writes it.
    @Test func theButtonWords() {
        #expect(QuizCopy.endQuiz == "End quiz")
        #expect(QuizCopy.quit == "Quit")
        #expect(QuizCopy.quitAlertTitle == "Quit this quiz?")
        #expect(QuizCopy.cancel == "Cancel")
        #expect(QuizCopy.backToTheQuestion == "Back to the question")
        #expect(QuizCopy.check == "Check")
        #expect(QuizCopy.correct == "Correct")
        #expect(QuizCopy.notQuite == "Not quite")
        #expect(QuizCopy.typedLabel == "You wrote")
        #expect(QuizCopy.expectedLabel == "Correct")
        #expect(QuizCopy.fullTable == "Full table")
        #expect(QuizCopy.continueToNextQuestion == "Continue")
        #expect(QuizCopy.seeResults == "See results")
    }

    // MARK: The write-the-word question

    @Test func theWriteTheWordCardsWords() {
        #expect(QuizCopy.specFactsLabel == "Write the word that is all of these")
        #expect(DoerRowName.allCases.map(QuizCopy.specDoerLabel) == ["Pronoun", "Subject"])
    }

    @Test func theTypedFieldsPlaceholder() {
        #expect(QuizCopy.typedFieldPlaceholder == "Type it with its ḥarakāt")
    }

    /// Beside the sheet's word: the root's and the verb's names for VoiceOver, the small
    /// line under the verb, and a pronoun's person. The meaning's cell in the grid has a name.
    @Test func besideTheSheetsWord() {
        #expect(QuizCopy.rootLabel == "Root")
        #expect(QuizCopy.verbLabel == "Verb")
        #expect(QuizCopy.meaningLabel == "Meaning")
        #expect(QuizCopy.verbNote(formName: "Form II", babVerb: nil) == "Form II")
        #expect(QuizCopy.verbNote(formName: "Form I", babVerb: "نَصَرَ يَنْصُرُ") == "Form I · bāb نَصَرَ يَنْصُرُ")
        #expect(QuizCopy.verbNote(formName: nil, babVerb: nil) == nil)
        #expect(QuizCopy.person("3rd") == "3rd person")
    }

    /// The tall sheet's pull bar is a button VoiceOver names for what it does.
    @Test func theTallPullBarsName() {
        #expect(QuizCopy.hideTheExplanation == "Hide the explanation")
    }

    /// What the short sheet's pull bar says, after a miss and after a right answer.
    @Test func whatThePullBarSays() {
        #expect(QuizCopy.seeWhy == "See why")
        #expect(QuizCopy.seeTheWord == "See the word")
    }

    /// The sheet's title, path and buttons, as product-spec/screens/02-quiz.md words them,
    /// and the one line on why.
    @Test func theArabicKeyboardSheetsWords() {
        #expect(QuizCopy.keyboardSheetTitle == "Add the Arabic keyboard")
        #expect(QuizCopy.keyboardSheetReason
            == "Write the word is answered in Arabic, and this phone has no Arabic keyboard yet.")
        #expect(QuizCopy.keyboardSheetPath
            == "Settings → General → Keyboard → Keyboards → Add New Keyboard → Arabic")
        #expect(QuizCopy.openSettings == "Open Settings")
        #expect(QuizCopy.notNow == "Not now")
    }
}
