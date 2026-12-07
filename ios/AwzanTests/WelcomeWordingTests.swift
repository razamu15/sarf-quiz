// The welcome screen's own words, More's How it works row, and the app's tagline both it and Home read.

import Testing
@testable import Awzan

@Suite("The welcome screen's words")
struct WelcomeWordingTests {
    @Test func theTaglineAndTheName() {
        #expect(AppWording.name == "Abwab")
        #expect(AppWording.tagline == "The easiest way to learn ṣarf")
    }

    @Test func theStepsAndTheButtons() {
        #expect([WelcomeWording.seeAWord, WelcomeWording.sayWhatItIs, WelcomeWording.seeWhy]
                == ["You see a word", "You say what it is", "You see why"])
        #expect(WelcomeWording.stepNumber(2) == "Step 2")
        #expect(WelcomeWording.startFirstDrill == "Start my first drill")
        #expect(WelcomeWording.lookAroundFirst == "Look around first")
    }

    @Test func moresRow() {
        #expect(WelcomeWording.howItWorksRow == "How it works")
        #expect(WelcomeWording.howItWorksSubtitle == "What a drill asks, in three steps")
    }
}
