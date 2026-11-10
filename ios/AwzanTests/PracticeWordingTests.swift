// Practice's own words: the title, the section and bar labels, the sentence naming the verb types that come later, the setup bar's count, the chart count, the line for a start that draws nothing, and the Arabic keyboard sheet.
//
// The expected sentences are the spec's (product-spec/screens/03-practice.md) and the design's mock.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

struct PracticeWordingTests {
    /// The sections' and the setup bar's labels, as the spec and the design word them.
    @Test func theSectionsAndTheBarAreLabelled() {
        #expect(PracticeWording.screenTitle == "Practice")
        #expect(PracticeWording.quizTypeLabel == "What kind of question")
        #expect(PracticeWording.verbTypeLabel == "Verb type")
        #expect(PracticeWording.formLabel == "Form")
        #expect(PracticeWording.setupBarHeading == "This setup asks")
        #expect(PracticeWording.lengthLabel == "How many")
        #expect(PracticeWording.startLabel == "Start")
    }

    @Test func theTwoHeldBackGroupsAreNamedInOneSentence() {
        #expect(PracticeWording.arriveLater([.mahmuz, .lafif])
            == "Hamzated and lafīf verbs arrive in a later version.")
    }

    @Test func oneHeldBackGroupIsNamedAlone() {
        #expect(PracticeWording.arriveLater([.lafif]) == "Lafīf verbs arrive in a later version.")
        #expect(PracticeWording.arriveLater([.mahmuz]) == "Hamzated verbs arrive in a later version.")
    }

    @Test func threeHeldBackGroupsAreListedWithCommas() {
        #expect(PracticeWording.arriveLater([.mahmuz, .mudaaf, .lafif])
            == "Hamzated, doubled and lafīf verbs arrive in a later version.")
    }

    @Test func everyGroupPlayableSaysNothing() {
        #expect(PracticeWording.arriveLater([]) == nil)
    }

    /// A parse session counts words, the others questions, grouped as English writes them.
    @Test func aCountSaysAboutHowManyAndOfWhat() {
        #expect(PracticeWording.count(.words(1400)) == ("≈ 1,400", "words"))
        #expect(PracticeWording.count(.words(10192)) == ("≈ 10,192", "words"))
        #expect(PracticeWording.count(.questions(423)) == ("≈ 423", "questions"))
        #expect(PracticeWording.count(.questions(4200)) == ("≈ 4,200", "questions"))
    }

    @Test func aCountOfOneIsSingular() {
        #expect(PracticeWording.count(.words(1)) == ("≈ 1", "word"))
        #expect(PracticeWording.count(.questions(1)) == ("≈ 1", "question"))
    }

    @Test func aSetupThatGivesNothingSaysSo() {
        #expect(PracticeWording.nothingInScope.figure == "Nothing")
        #expect(PracticeWording.nothingInScope.unit == "in scope")
        #expect(PracticeWording.widenTheSelection == "Nothing — widen the selection")
    }

    @Test func theChartCountIsOutOfTheNineCharts() {
        #expect(PracticeWording.chartCount(2) == "2 of 9")
        #expect(PracticeWording.chartCount(1) == "1 of 9")
        #expect(PracticeWording.chartCount(0) == "0 of 9")
        #expect(PracticeWording.chartCountLabel == "charts in scope")
    }

    /// The iʿrāb row's two notes and the amr's hint, as the spec words them.
    @Test func theChartScopesNotesAndHint() {
        #expect(PracticeWording.moodOfTheMudari == "of the muḍāriʿ")
        #expect(PracticeWording.moodNeedsTheMudari == "needs the muḍāriʿ")
        #expect(PracticeWording.amrIsOneChart == "The amr has neither voice nor iʿrāb — it is one chart on its own.")
    }

    @Test func aStartThatDrawsNothingSaysToWiden() {
        #expect(PracticeWording.noQuestionDrawn == "No question could be drawn — widen the selection")
    }

    /// The sheet's title, path and buttons, as product-spec/screens/02-quiz.md words them,
    /// and the one line on why.
    @Test func theArabicKeyboardSheetsWords() {
        #expect(PracticeWording.keyboardSheetTitle == "Add the Arabic keyboard")
        #expect(PracticeWording.keyboardSheetReason
            == "Write the word is answered in Arabic, and this phone has no Arabic keyboard yet.")
        #expect(PracticeWording.keyboardSheetPath
            == "Settings → General → Keyboard → Keyboards → Add New Keyboard → Arabic")
        #expect(PracticeWording.openSettings == "Open Settings")
        #expect(PracticeWording.notNow == "Not now")
    }
}
