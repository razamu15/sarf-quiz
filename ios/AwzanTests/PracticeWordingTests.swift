// Practice's own words: the title, the cards' titles and lines, the answers' words and the forms' runs, the row labels and the lines that bring a row back, the sentence naming the verb types that come later, the setup bar's count, and the line for a start that draws nothing.
//
// The expected sentences are the spec's (product-spec/screens/03-practice.md) and the design's mock.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

struct PracticeWordingTests {
    /// The rows' and the setup bar's labels, as the spec and the design word them.
    @Test func theRowsAndTheBarAreLabelled() {
        #expect(PracticeWording.screenTitle == "Practice")
        #expect(PracticeWording.verbTypeLabel == "Verb type")
        #expect(PracticeWording.formLabel == "Form")
        #expect(PracticeWording.tenseLabel == "Tense")
        #expect(PracticeWording.moodLabel == "Iʿrāb")
        #expect(PracticeWording.voiceLabel == "Voice")
        #expect(PracticeWording.setupBarHeading == "This setup asks")
        #expect(PracticeWording.lengthLabel == "How many")
        #expect(PracticeWording.startLabel == "Start")
    }

    /// The three cards' titles, as the design words them.
    @Test func eachCardHasItsTitle() {
        #expect(PracticeCard.allCases.map(PracticeWording.title(of:))
            == ["What kind of question", "Which verbs", "Which charts"])
    }

    /// Each card's line says what to do on it, and no two open with the same word.
    @Test func eachCardsLineSaysWhatToDoAndOpensDifferently() {
        let lines = PracticeCard.allCases.map(PracticeWording.line(of:))
        #expect(lines == [
            "Pick how each word is asked.",
            "Tick one or more verb types and forms.",
            "Choose which tenses, voices and iʿrāb to include.",
        ])
        let openings = lines.compactMap { $0.split(separator: " ").first }
        #expect(Set(openings).count == lines.count, "\(openings)")
    }

    /// The lines that bring a missing or disabled row back say what to tick.
    @Test func theLinesThatBringARowBack() {
        #expect(PracticeWording.tickMudariForMood == "Tick muḍāriʿ to choose iʿrāb.")
        #expect(PracticeWording.tickMadiOrMudariForVoice == "Tick māḍī or muḍāriʿ to choose a voice.")
    }

    /// A row with nothing ticked says so in words.
    @Test func aRowWithNothingTickedSaysSo() {
        #expect(PracticeWording.noVerbTypeTicked == "No verb type ticked")
        #expect(PracticeWording.noFormTicked == "No form ticked")
        #expect(PracticeWording.noTenseTicked == "No tense ticked")
        #expect(PracticeWording.noVoiceTicked == "No voice ticked")
        #expect(PracticeWording.noMoodTicked == "No iʿrāb ticked")
    }

    @Test func everyOfferedVerbTypeIsSpelledOut() {
        #expect(PracticeWording.allVerbTypes(5) == "All five verb types")
        #expect(PracticeWording.allVerbTypes(7) == "All seven verb types")
        #expect(PracticeWording.allForms == "All forms")
    }

    /// Runs of three or more forms are shortened; two side by side are listed; IX has
    /// no chip, so VIII and X are not a run.
    @Test func theFormsAreListedWithRunsShortened() {
        #expect(PracticeWording.forms([.i, .ii, .x]) == "Forms I, II, X")
        #expect(PracticeWording.forms([.i, .ii, .iii, .iv]) == "Forms I–IV")
        #expect(PracticeWording.forms([.vii]) == "Form VII")
        #expect(PracticeWording.forms([.i, .ii, .iii, .v, .vi, .vii]) == "Forms I–III, V–VII")
        #expect(PracticeWording.forms([.vii, .viii, .x]) == "Forms VII, VIII, X")
        #expect(PracticeWording.forms([.ii, .iv]) == "Forms II, IV")
        #expect(PracticeWording.forms([.i, .ii, .iii, .iv, .v, .vi, .vii, .viii]) == "Forms I–VIII")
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

    @Test func aStartThatDrawsNothingSaysToWiden() {
        #expect(PracticeWording.noQuestionDrawn == "No question could be drawn — widen the selection")
    }
}
