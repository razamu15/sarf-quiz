// The welcome screen's own words, More's How it works row, and the app's tagline both it and Home read.

import Testing
@testable import Awzan

@Suite("The welcome screen's words")
struct WelcomeWordingTests {
    @Test func theTaglineAndTheName() {
        #expect(AppWording.name == "Abwab")
        #expect(AppWording.tagline == "The easiest way to learn ṣarf")
    }

    @Test func theStepsAndTheButton() {
        #expect([WelcomeWording.readAVerb, WelcomeWording.breakItDown, WelcomeWording.learnFromEveryMistake]
                == ["Read an Arabic verb", "Break it down", "Learn from every mistake"])
        #expect(WelcomeWording.breakItDownLine == "Pick its tense, iʿrāb and pronoun.")
        #expect(WelcomeWording.learnFromEveryMistakeLine == "Compare words side by side to see exactly what’s wrong.")
        #expect(WelcomeWording.stepNumber(2) == "Step 2")
        #expect(WelcomeWording.start == "Start")
    }

    @Test func moresRow() {
        #expect(WelcomeWording.howItWorksRow == "How it works")
        #expect(WelcomeWording.howItWorksSubtitle == "What a drill asks, in three steps")
    }
}
